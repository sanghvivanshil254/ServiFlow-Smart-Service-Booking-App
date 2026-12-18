from fastapi import APIRouter, Depends, Query
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.deps import get_db
from app.schemas.services import ServiceOut, ServiceSuggestionOut
from app.services import service_catalog_service

router = APIRouter(prefix="/api/services", tags=["Services"])


@router.get("", response_model=list[ServiceOut])
async def list_services(
    search: str | None = Query(default=None),
    category: str | None = Query(default=None),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[ServiceOut]:
    return await service_catalog_service.list_services(db, search=search, category=category)


@router.get("/categories", response_model=list[str])
async def list_categories(db: AsyncIOMotorDatabase = Depends(get_db)) -> list[str]:
    return await service_catalog_service.list_categories(db)


@router.get("/suggestions", response_model=list[ServiceSuggestionOut])
async def suggest_services(
    q: str = Query(default=""),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> list[ServiceSuggestionOut]:
    return await service_catalog_service.suggest_services(db, q)


@router.get("/{service_id}", response_model=ServiceOut)
async def get_service(
    service_id: str,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> ServiceOut:
    return await service_catalog_service.get_service_by_id(db, service_id)
