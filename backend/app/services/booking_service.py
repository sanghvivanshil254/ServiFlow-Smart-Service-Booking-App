from datetime import date, datetime, timezone
from zoneinfo import ZoneInfo

from bson import ObjectId
from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import ReturnDocument
from pymongo.errors import DuplicateKeyError

from app.core.errors import AppError
from app.schemas.bookings import BookingCreateRequest, BookingOut, SlotStatusOut
from app.services.serializers import serialize_booking

IST = ZoneInfo("Asia/Kolkata")

TIME_SLOTS: tuple[str, ...] = (
    "09:00 AM",
    "10:00 AM",
    "11:00 AM",
    "12:00 PM",
    "01:00 PM",
    "02:00 PM",
    "03:00 PM",
    "04:00 PM",
    "05:00 PM",
    "06:00 PM",
)

ACTIVE_SLOT_STATUSES = ("pending", "approved")


def _parse_booking_date(date_str: str) -> date:
    try:
        return datetime.strptime(date_str, "%Y-%m-%d").date()
    except ValueError as exc:
        raise AppError(400, "Invalid date format, expected YYYY-MM-DD", "INVALID_DATE") from exc


def _is_slot_in_past(booking_day: date, time_slot: str, now_ist: datetime) -> bool:
    if booking_day < now_ist.date():
        return True
    if booking_day > now_ist.date():
        return False
    slot_time = datetime.strptime(time_slot, "%I:%M %p").time()
    slot_dt = datetime.combine(booking_day, slot_time, tzinfo=IST)
    return slot_dt <= now_ist


async def hydrate_bookings(
    db: AsyncIOMotorDatabase,
    booking_docs: list[dict],
    include_customer: bool = False,
) -> list[BookingOut]:
    if not booking_docs:
        return []

    service_ids = list({doc["service_id"] for doc in booking_docs})
    services_cursor = db.services.find({"_id": {"$in": service_ids}})
    services_map = {doc["_id"]: doc for doc in await services_cursor.to_list(length=len(service_ids))}

    customers_map: dict = {}
    if include_customer:
        user_ids = list({doc["user_id"] for doc in booking_docs})
        users_cursor = db.users.find({"_id": {"$in": user_ids}})
        customers_map = {doc["_id"]: doc for doc in await users_cursor.to_list(length=len(user_ids))}

    return [
        serialize_booking(
            doc,
            service_doc=services_map.get(doc["service_id"]),
            customer_doc=customers_map.get(doc["user_id"]) if include_customer else None,
        )
        for doc in booking_docs
    ]


async def get_slots_for_date(
    db: AsyncIOMotorDatabase,
    service_id: str,
    date_str: str,
) -> list[SlotStatusOut]:
    if not ObjectId.is_valid(service_id):
        raise AppError(400, "Invalid service ID", "INVALID_ID")

    booking_day = _parse_booking_date(date_str)
    service_oid = ObjectId(service_id)
    service = await db.services.find_one({"_id": service_oid, "is_active": True})
    if not service:
        raise AppError(404, "Service not found", "SERVICE_NOT_FOUND")

    taken_cursor = db.bookings.find(
        {
            "service_id": service_oid,
            "booking_date": date_str,
            "status": {"$in": list(ACTIVE_SLOT_STATUSES)},
        },
        {"time_slot": 1},
    )
    taken_slots = {doc["time_slot"] for doc in await taken_cursor.to_list(length=len(TIME_SLOTS))}
    now_ist = datetime.now(IST)

    return [
        SlotStatusOut(
            time_slot=slot,
            taken=slot in taken_slots,
            is_past=_is_slot_in_past(booking_day, slot, now_ist),
        )
        for slot in TIME_SLOTS
    ]


async def create_booking(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    payload: BookingCreateRequest,
) -> BookingOut:
    if not ObjectId.is_valid(payload.service_id):
        raise AppError(400, "Invalid service ID", "INVALID_ID")

    if payload.time_slot not in TIME_SLOTS:
        raise AppError(400, "Invalid time slot", "INVALID_TIME_SLOT")

    booking_day = _parse_booking_date(payload.booking_date)
    now_ist = datetime.now(IST)
    if _is_slot_in_past(booking_day, payload.time_slot, now_ist):
        raise AppError(400, "Cannot book a date or time slot in the past", "PAST_SLOT")

    service_oid = ObjectId(payload.service_id)
    service = await db.services.find_one({"_id": service_oid, "is_active": True})
    if not service:
        raise AppError(404, "Service is not available", "SERVICE_UNAVAILABLE")

    now_utc = datetime.now(timezone.utc)
    slot_key = f"{service_oid}|{payload.booking_date}|{payload.time_slot}"
    doc = {
        "user_id": ObjectId(current_user["id"]),
        "service_id": service_oid,
        "booking_date": payload.booking_date,
        "time_slot": payload.time_slot,
        "address": payload.address.strip(),
        "notes": payload.notes.strip(),
        "status": "pending",
        "slot_key": slot_key,
        "created_at": now_utc,
        "updated_at": now_utc,
    }

    try:
        result = await db.bookings.insert_one(doc)
    except DuplicateKeyError as exc:
        raise AppError(
            409,
            "That slot is already booked. Please choose another.",
            "SLOT_ALREADY_BOOKED",
        ) from exc

    doc["_id"] = result.inserted_id
    return serialize_booking(doc, service_doc=service)


async def list_my_bookings(db: AsyncIOMotorDatabase, current_user: dict) -> list[BookingOut]:
    cursor = db.bookings.find({"user_id": ObjectId(current_user["id"])}).sort("created_at", -1)
    docs = await cursor.to_list(length=200)
    return await hydrate_bookings(db, docs, include_customer=False)


async def cancel_my_booking(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    booking_id: str,
) -> BookingOut:
    if not ObjectId.is_valid(booking_id):
        raise AppError(400, "Invalid booking ID", "INVALID_ID")

    booking_oid = ObjectId(booking_id)
    booking = await db.bookings.find_one({"_id": booking_oid})
    if not booking:
        raise AppError(404, "Booking not found", "BOOKING_NOT_FOUND")

    if str(booking["user_id"]) != current_user["id"]:
        raise AppError(403, "You can only cancel your own bookings", "FORBIDDEN")

    if booking["status"] != "pending":
        raise AppError(409, "Only pending bookings can be cancelled", "CANNOT_CANCEL_BOOKING")

    updated = await db.bookings.find_one_and_update(
        {
            "_id": booking_oid,
            "user_id": ObjectId(current_user["id"]),
            "status": "pending",
        },
        {
            "$set": {"status": "cancelled", "updated_at": datetime.now(timezone.utc)},
            "$unset": {"slot_key": ""},
        },
        return_document=ReturnDocument.AFTER,
    )
    if not updated:
        raise AppError(409, "Only pending bookings can be cancelled", "CANNOT_CANCEL_BOOKING")

    hydrated = await hydrate_bookings(db, [updated], include_customer=False)
    return hydrated[0]
