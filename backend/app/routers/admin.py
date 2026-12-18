from fastapi import APIRouter, Depends, Query, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.deps import get_db, require_admin
from app.schemas.bookings import BookingOut, BookingStatusUpdateRequest
from app.schemas.services import ServiceCreateRequest, ServiceOut, ServiceUpdateRequest
from app.services import admin_service

router = APIRouter(
    prefix="/api/admin",
    tags=["Admin"],
    dependencies=[Depends(require_admin)],
)


@router.get("/services", response_model=list[ServiceOut])
async def list_all_services(db: AsyncIOMotorDatabase = Depends(get_db)) -> list[ServiceOut]:
    return await admin_service.list_all_services(db)


@router.post("/services", response_model=ServiceOut, status_code=status.HTTP_201_CREATED)
async def create_service(
    payload: ServiceCreateRequest,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> ServiceOut:
    return await admin_service.create_service(db, payload)


@router.put("/services/{service_id}", response_model=ServiceOut)
async def update_service(
    service_id: str,
    payload: ServiceUpdateRequest,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> ServiceOut:
    return await admin_service.update_service(db, service_id, payload)


@router.delete("/services/{service_id}", response_model=ServiceOut)
async def soft_delete_service(
    service_id: str,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> ServiceOut:
    return await admin_service.soft_delete_service(db, service_id)


@router.get("/bookings", response_model=list[BookingOut])
async def list_all_bookings(
    status: str | None = Query(default=None),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[BookingOut]:
    return await admin_service.list_all_bookings(db, status=status)


@router.patch("/bookings/{booking_id}/status", response_model=BookingOut)
async def update_booking_status(
    booking_id: str,
    payload: BookingStatusUpdateRequest,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> BookingOut:
    return await admin_service.update_booking_status(db, booking_id, payload.status)
