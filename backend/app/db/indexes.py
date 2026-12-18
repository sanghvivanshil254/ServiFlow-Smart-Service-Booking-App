from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import ASCENDING, DESCENDING


async def ensure_indexes(db: AsyncIOMotorDatabase) -> None:
    await db.users.create_index([("email", ASCENDING)], unique=True, name="uq_users_email")

    await db.services.create_index([("category", ASCENDING)], name="idx_services_category")
    await db.services.create_index([("title", ASCENDING)], name="idx_services_title")
    await db.services.create_index([("is_active", ASCENDING)], name="idx_services_active")

    await db.bookings.create_index(
        [("user_id", ASCENDING), ("created_at", DESCENDING)],
        name="idx_bookings_user_created",
    )
    await db.bookings.create_index([("status", ASCENDING)], name="idx_bookings_status")
    await db.bookings.create_index(
        [("service_id", ASCENDING), ("booking_date", ASCENDING)],
        name="idx_bookings_service_date",
    )
    # Atomic lock: only active bookings (pending/approved) hold a string slot_key.
    await db.bookings.create_index(
        [("slot_key", ASCENDING)],
        unique=True,
        partialFilterExpression={"slot_key": {"$type": "string"}},
        name="uq_bookings_active_slot_key",
    )
