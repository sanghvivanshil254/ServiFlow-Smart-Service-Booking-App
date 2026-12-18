from datetime import datetime, timezone

from bson import ObjectId
from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import ReturnDocument

from app.core.errors import AppError
from app.schemas.bookings import BookingOut
from app.schemas.services import ServiceCreateRequest, ServiceOut, ServiceUpdateRequest
from app.services.booking_service import hydrate_bookings
from app.services.serializers import serialize_service

VALID_BOOKING_STATUSES = {"pending", "approved", "rejected", "cancelled", "completed"}

ALLOWED_TRANSITIONS: dict[str, set[str]] = {
    "pending": {"approved", "rejected"},
    "approved": {"completed", "rejected"},
    "rejected": set(),
    "cancelled": set(),
    "completed": set(),
}


async def list_all_services(db: AsyncIOMotorDatabase) -> list[ServiceOut]:
    docs = await db.services.find({}).sort("created_at", -1).to_list(length=200)
    return [serialize_service(doc) for doc in docs]


async def create_service(db: AsyncIOMotorDatabase, payload: ServiceCreateRequest) -> ServiceOut:
    doc = {
        "title": payload.title.strip(),
        "category": payload.category.strip(),
        "description": payload.description.strip(),
        "price": float(payload.price),
        "duration_mins": int(payload.duration_mins),
        "image_url": payload.image_url.strip(),
        "is_active": True,
        "created_at": datetime.now(timezone.utc),
    }
    result = await db.services.insert_one(doc)
    doc["_id"] = result.inserted_id
    return serialize_service(doc)


async def update_service(
    db: AsyncIOMotorDatabase,
    service_id: str,
    payload: ServiceUpdateRequest,
) -> ServiceOut:
    if not ObjectId.is_valid(service_id):
        raise AppError(400, "Invalid service ID", "INVALID_ID")

    updates = payload.model_dump(exclude_none=True)
    if not updates:
        raise AppError(400, "No fields provided to update", "EMPTY_UPDATE")

    for str_field in ("title", "category", "description", "image_url"):
        if str_field in updates and isinstance(updates[str_field], str):
            updates[str_field] = updates[str_field].strip()

    updated = await db.services.find_one_and_update(
        {"_id": ObjectId(service_id)},
        {"$set": updates},
        return_document=ReturnDocument.AFTER,
    )
    if not updated:
        raise AppError(404, "Service not found", "SERVICE_NOT_FOUND")
    return serialize_service(updated)


async def soft_delete_service(db: AsyncIOMotorDatabase, service_id: str) -> ServiceOut:
    if not ObjectId.is_valid(service_id):
        raise AppError(400, "Invalid service ID", "INVALID_ID")

    updated = await db.services.find_one_and_update(
        {"_id": ObjectId(service_id)},
        {"$set": {"is_active": False}},
        return_document=ReturnDocument.AFTER,
    )
    if not updated:
        raise AppError(404, "Service not found", "SERVICE_NOT_FOUND")
    return serialize_service(updated)


async def list_all_bookings(
    db: AsyncIOMotorDatabase,
    status: str | None = None,
) -> list[BookingOut]:
    query: dict = {}
    if status and status.strip():
        normalized = status.strip().lower()
        if normalized not in VALID_BOOKING_STATUSES:
            raise AppError(400, "Invalid booking status filter", "INVALID_STATUS")
        query["status"] = normalized

    docs = await db.bookings.find(query).sort("created_at", -1).to_list(length=300)
    return await hydrate_bookings(db, docs, include_customer=True)


async def update_booking_status(
    db: AsyncIOMotorDatabase,
    booking_id: str,
    new_status: str,
) -> BookingOut:
    if not ObjectId.is_valid(booking_id):
        raise AppError(400, "Invalid booking ID", "INVALID_ID")

    booking_oid = ObjectId(booking_id)
    booking = await db.bookings.find_one({"_id": booking_oid})
    if not booking:
        raise AppError(404, "Booking not found", "BOOKING_NOT_FOUND")

    current_status = booking["status"]
    if new_status not in ALLOWED_TRANSITIONS.get(current_status, set()):
        raise AppError(
            400,
            f"Cannot change booking status from '{current_status}' to '{new_status}'",
            "INVALID_STATUS_TRANSITION",
        )

    update_ops: dict = {
        "$set": {"status": new_status, "updated_at": datetime.now(timezone.utc)}
    }
    if new_status in {"rejected", "completed"}:
        update_ops["$unset"] = {"slot_key": ""}

    updated = await db.bookings.find_one_and_update(
        {"_id": booking_oid, "status": current_status},
        update_ops,
        return_document=ReturnDocument.AFTER,
    )
    if not updated:
        raise AppError(
            400,
            "Booking status changed concurrently; please refresh and retry",
            "INVALID_STATUS_TRANSITION",
        )

    hydrated = await hydrate_bookings(db, [updated], include_customer=True)
    return hydrated[0]
