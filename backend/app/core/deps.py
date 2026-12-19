from bson import ObjectId
from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.errors import AppError
from app.core.security import decode_access_token
from app.db.mongo import get_database

bearer_scheme = HTTPBearer(auto_error=False)


def get_db() -> AsyncIOMotorDatabase:
    return get_database()


def parse_object_id(raw_id: str, label: str = "ID") -> ObjectId:
    if not ObjectId.is_valid(raw_id):
        raise AppError(400, f"Invalid {label}", "INVALID_ID")
    return ObjectId(raw_id)


async def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> dict:
    if credentials is None or not credentials.credentials:
        raise AppError(401, "Authentication required", "UNAUTHORIZED")

    payload = decode_access_token(credentials.credentials)
    user_id = payload.get("sub")
    if not user_id or not ObjectId.is_valid(user_id):
        raise AppError(401, "Invalid authentication token", "INVALID_TOKEN")

    user = await db.users.find_one({"_id": ObjectId(user_id)})
    if not user:
        raise AppError(401, "User no longer exists", "USER_NOT_FOUND")

    user["id"] = str(user["_id"])
    return user


async def require_admin(current_user: dict = Depends(get_current_user)) -> dict:
    if current_user.get("role") != "admin":
        raise AppError(403, "Admin access required", "FORBIDDEN")
    return current_user
