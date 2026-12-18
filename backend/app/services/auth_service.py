from datetime import datetime, timezone

from bson import ObjectId
from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import ReturnDocument
from pymongo.errors import DuplicateKeyError

from app.core.errors import AppError
from app.core.security import create_access_token, hash_password, verify_password
from app.schemas.auth import AuthResponse, LoginRequest, ProfileUpdateRequest, RegisterRequest, UserOut
from app.services.serializers import serialize_user


async def register_user(db: AsyncIOMotorDatabase, payload: RegisterRequest) -> AuthResponse:
    email = payload.email.lower().strip()
    existing = await db.users.find_one({"email": email})
    if existing:
        raise AppError(409, "An account with this email already exists", "EMAIL_EXISTS")

    doc = {
        "name": payload.name,
        "email": email,
        "phone": payload.phone,
        "password_hash": hash_password(payload.password),
        "role": "customer",
        "created_at": datetime.now(timezone.utc),
    }
    try:
        result = await db.users.insert_one(doc)
    except DuplicateKeyError as exc:
        raise AppError(409, "An account with this email already exists", "EMAIL_EXISTS") from exc

    doc["_id"] = result.inserted_id
    user_out = serialize_user(doc)
    token = create_access_token(user_out.id, user_out.role)
    return AuthResponse(access_token=token, user=user_out)


async def login_user(db: AsyncIOMotorDatabase, payload: LoginRequest) -> AuthResponse:
    email = payload.email.lower().strip()
    user = await db.users.find_one({"email": email})
    if not user or not verify_password(payload.password, user["password_hash"]):
        raise AppError(401, "Invalid email or password", "INVALID_CREDENTIALS")

    user_out = serialize_user(user)
    token = create_access_token(user_out.id, user_out.role)
    return AuthResponse(access_token=token, user=user_out)


async def update_profile(
    db: AsyncIOMotorDatabase,
    current_user: dict,
    payload: ProfileUpdateRequest,
) -> UserOut:
    updates: dict = {"name": payload.name, "phone": payload.phone}
    if payload.password:
        updates["password_hash"] = hash_password(payload.password)

    updated = await db.users.find_one_and_update(
        {"_id": ObjectId(current_user["id"])},
        {"$set": updates},
        return_document=ReturnDocument.AFTER,
    )
    if not updated:
        raise AppError(404, "User not found", "USER_NOT_FOUND")
    return serialize_user(updated)
