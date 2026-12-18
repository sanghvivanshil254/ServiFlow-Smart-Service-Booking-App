from fastapi import APIRouter, Depends, Query, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.deps import get_current_user, get_db
from app.core.errors import AppError
from app.schemas.bookings import (
    BookingBatchCreateRequest,
    BookingCreateRequest,
    BookingOut,
    SlotStatusOut,
)
from app.services import booking_service

router = APIRouter(prefix="/api/bookings", tags=["Bookings"])


@router.post("", response_model=BookingOut, status_code=status.HTTP_201_CREATED)
async def create_booking(
    payload: BookingCreateRequest,
    current_user: dict = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> BookingOut:
    return await booking_service.create_booking(db, current_user, payload)


@router.post("/batch", response_model=list[BookingOut], status_code=status.HTTP_201_CREATED)
async def create_batch_bookings(
    payload: BookingBatchCreateRequest,
    current_user: dict = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[BookingOut]:
    return await booking_service.create_batch_bookings(db, current_user, payload)


@router.get("/my", response_model=list[BookingOut])
async def my_bookings(
    current_user: dict = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[BookingOut]:
    return await booking_service.list_my_bookings(db, current_user)


@router.get("/slots", response_model=list[SlotStatusOut])
async def get_slots(
    service_id: str | None = Query(None),
    service_ids: str | None = Query(None, description="Comma-separated service IDs for bundle slot lookup"),
    date: str = Query(..., pattern=r"^\d{4}-\d{2}-\d{2}$"),
    _: dict = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[SlotStatusOut]:
    ids: list[str] = []
    if service_ids:
        ids.extend([item.strip() for item in service_ids.split(",") if item.strip()])
    elif service_id and service_id.strip():
        ids.append(service_id.strip())
    if not ids:
        raise AppError(400, "service_id or service_ids query parameter is required", "MISSING_SERVICE_ID")
    return await booking_service.get_slots_for_date(db, ids, date)


@router.patch("/{booking_id}/cancel", response_model=BookingOut)
async def cancel_booking(
    booking_id: str,
    current_user: dict = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> BookingOut:
    return await booking_service.cancel_my_booking(db, current_user, booking_id)
