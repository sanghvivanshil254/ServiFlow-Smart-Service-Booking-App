from datetime import date, datetime, timezone
from zoneinfo import ZoneInfo

from bson import ObjectId
from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import ReturnDocument
from pymongo.errors import DuplicateKeyError

from app.core.errors import AppError
from app.schemas.bookings import (
    BookingBatchCreateRequest,
    BookingCreateRequest,
    BookingOut,
    SlotStatusOut,
)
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
    services_map = {doc["_id"]: doc for doc in await services_cursor.to_list(length=max(1, len(service_ids)))}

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


async def _validate_active_services(
    db: AsyncIOMotorDatabase,
    raw_service_ids: list[str],
    *,
    not_found_code: str,
    not_found_msg: str,
) -> list[dict]:
    if not raw_service_ids:
        raise AppError(400, "At least one service ID is required", "MISSING_SERVICE_ID")

    service_oids: list[ObjectId] = []
    for sid in raw_service_ids:
        if not ObjectId.is_valid(sid):
            raise AppError(400, "Invalid service ID", "INVALID_ID")
        oid = ObjectId(sid)
        if oid not in service_oids:
            service_oids.append(oid)

    docs = await db.services.find({"_id": {"$in": service_oids}, "is_active": True}).to_list(
        length=len(service_oids)
    )
    by_id = {doc["_id"]: doc for doc in docs}
    if len(by_id) != len(service_oids):
        raise AppError(404, not_found_msg, not_found_code)
    return [by_id[oid] for oid in service_oids]


async def get_slots_for_date(
    db: AsyncIOMotorDatabase,
    service_ids: list[str],
    date_str: str,
) -> list[SlotStatusOut]:
    booking_day = _parse_booking_date(date_str)
    services = await _validate_active_services(
        db,
        service_ids,
        not_found_code="SERVICE_NOT_FOUND",
        not_found_msg="Service not found",
    )
    service_oids = [svc["_id"] for svc in services]

    taken_cursor = db.bookings.find(
        {
            "service_id": {"$in": service_oids},
            "booking_date": date_str,
            "status": {"$in": list(ACTIVE_SLOT_STATUSES)},
        },
        {"time_slot": 1},
    )
    taken_slots = {doc["time_slot"] for doc in await taken_cursor.to_list(length=len(TIME_SLOTS) * len(service_oids))}
    now_ist = datetime.now(IST)

    return [
        SlotStatusOut(
            time_slot=slot,
            taken=slot in taken_slots,
            is_past=_is_slot_in_past(booking_day, slot, now_ist),
        )
        for slot in TIME_SLOTS
    ]


async def _insert_bookings_for_services(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    *,
    raw_service_ids: list[str],
    booking_date: str,
    time_slot: str,
    address: str,
    notes: str,
) -> list[BookingOut]:
    if time_slot not in TIME_SLOTS:
        raise AppError(400, "Invalid time slot", "INVALID_TIME_SLOT")

    booking_day = _parse_booking_date(booking_date)
    now_ist = datetime.now(IST)
    if _is_slot_in_past(booking_day, time_slot, now_ist):
        raise AppError(400, "Cannot book a date or time slot in the past", "PAST_SLOT")

    services = await _validate_active_services(
        db,
        raw_service_ids,
        not_found_code="SERVICE_UNAVAILABLE",
        not_found_msg="Service is not available",
    )

    now_utc = datetime.now(timezone.utc)
    user_oid = ObjectId(current_user["id"])
    created_docs: list[tuple[dict, dict]] = []
    inserted_ids: list[ObjectId] = []

    try:
        for svc in services:
            svc_oid = svc["_id"]
            doc = {
                "user_id": user_oid,
                "service_id": svc_oid,
                "booking_date": booking_date,
                "time_slot": time_slot,
                "address": address.strip(),
                "notes": notes.strip(),
                "status": "pending",
                "slot_key": f"{svc_oid}|{booking_date}|{time_slot}",
                "created_at": now_utc,
                "updated_at": now_utc,
            }
            res = await db.bookings.insert_one(doc)
            doc["_id"] = res.inserted_id
            inserted_ids.append(res.inserted_id)
            created_docs.append((doc, svc))
    except DuplicateKeyError as exc:
        if inserted_ids:
            await db.bookings.delete_many({"_id": {"$in": inserted_ids}})
        raise AppError(
            409,
            "That slot is already booked. Please choose another.",
            "SLOT_ALREADY_BOOKED",
        ) from exc

    return [serialize_booking(doc, service_doc=svc) for doc, svc in created_docs]


async def create_booking(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    payload: BookingCreateRequest,
) -> BookingOut:
    created = await _insert_bookings_for_services(
        db,
        current_user,
        raw_service_ids=[payload.service_id],
        booking_date=payload.booking_date,
        time_slot=payload.time_slot,
        address=payload.address,
        notes=payload.notes,
    )
    return created[0]


async def create_batch_bookings(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    payload: BookingBatchCreateRequest,
) -> list[BookingOut]:
    return await _insert_bookings_for_services(
        db,
        current_user,
        raw_service_ids=payload.service_ids,
        booking_date=payload.booking_date,
        time_slot=payload.time_slot,
        address=payload.address,
        notes=payload.notes,
    )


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
