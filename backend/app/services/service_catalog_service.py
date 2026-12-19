import re

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.deps import parse_object_id
from app.core.errors import AppError
from app.schemas.services import ServiceOut, ServiceSuggestionOut
from app.services.serializers import serialize_service


async def list_services(
    db: AsyncIOMotorDatabase,
    search: str | None = None,
    category: str | None = None,
) -> list[ServiceOut]:
    query: dict = {"is_active": True}

    if category and category.strip() and category.strip().lower() != "all":
        pattern = f"^{re.escape(category.strip())}$"
        query["category"] = {"$regex": pattern, "$options": "i"}

    if search and search.strip():
        escaped = re.escape(search.strip())
        regex = {"$regex": escaped, "$options": "i"}
        query["$or"] = [
            {"title": regex},
            {"category": regex},
            {"description": regex},
        ]

    cursor = db.services.find(query).sort("created_at", -1)
    docs = await cursor.to_list(length=200)
    return [serialize_service(doc) for doc in docs]


async def list_categories(db: AsyncIOMotorDatabase) -> list[str]:
    categories = await db.services.distinct("category", {"is_active": True})
    return sorted(str(cat) for cat in categories if cat)


async def suggest_services(db: AsyncIOMotorDatabase, q: str) -> list[ServiceSuggestionOut]:
    term = q.strip().lower()
    if not term:
        return []

    docs = await db.services.find(
        {"is_active": True},
        {"title": 1, "category": 1, "price": 1},
    ).to_list(length=200)
    ranked: list[tuple[int, str, dict]] = []

    for doc in docs:
        title_lower = doc["title"].lower()
        cat_lower = doc["category"].lower()
        words = title_lower.split()

        if title_lower.startswith(term):
            rank = 0
        elif any(word.startswith(term) for word in words) or term in title_lower:
            rank = 1
        elif term in cat_lower:
            rank = 2
        else:
            continue

        ranked.append((rank, title_lower, doc))

    ranked.sort(key=lambda item: (item[0], item[1]))
    return [
        ServiceSuggestionOut(
            id=str(doc["_id"]),
            title=doc["title"],
            category=doc["category"],
            price=float(doc["price"]),
        )
        for _, _, doc in ranked[:6]
    ]


async def get_service_by_id(db: AsyncIOMotorDatabase, service_id: str) -> ServiceOut:
    service_oid = parse_object_id(service_id, "service ID")
    doc = await db.services.find_one({"_id": service_oid, "is_active": True})
    if not doc:
        raise AppError(404, "Service not found", "SERVICE_NOT_FOUND")
    return serialize_service(doc)
