from typing import Any

from app.schemas.auth import UserOut
from app.schemas.bookings import (
    BookingCustomerSummary,
    BookingOut,
    BookingServiceSummary,
)
from app.schemas.services import ServiceOut


def serialize_user(doc: dict[str, Any]) -> UserOut:
    return UserOut(
        id=str(doc["_id"]),
        name=doc["name"],
        email=doc["email"],
        phone=doc["phone"],
        role=doc["role"],
        created_at=doc["created_at"],
    )


def serialize_service(doc: dict[str, Any]) -> ServiceOut:
    return ServiceOut(
        id=str(doc["_id"]),
        title=doc["title"],
        category=doc["category"],
        description=doc["description"],
        price=float(doc["price"]),
        duration_mins=int(doc["duration_mins"]),
        image_url=doc["image_url"],
        is_active=bool(doc["is_active"]),
        created_at=doc["created_at"],
    )


def serialize_booking(
    doc: dict[str, Any],
    service_doc: dict[str, Any] | None = None,
    customer_doc: dict[str, Any] | None = None,
) -> BookingOut:
    service_summary = (
        BookingServiceSummary(
            id=str(service_doc["_id"]),
            title=service_doc["title"],
            category=service_doc["category"],
            price=float(service_doc["price"]),
            duration_mins=int(service_doc["duration_mins"]),
            image_url=service_doc["image_url"],
        )
        if service_doc
        else None
    )
    customer_summary = (
        BookingCustomerSummary(
            id=str(customer_doc["_id"]),
            name=customer_doc["name"],
            email=customer_doc["email"],
            phone=customer_doc["phone"],
        )
        if customer_doc
        else None
    )
    return BookingOut(
        id=str(doc["_id"]),
        user_id=str(doc["user_id"]),
        service_id=str(doc["service_id"]),
        booking_date=doc["booking_date"],
        time_slot=doc["time_slot"],
        address=doc["address"],
        notes=doc.get("notes", ""),
        status=doc["status"],
        created_at=doc["created_at"],
        updated_at=doc["updated_at"],
        service=service_summary,
        customer=customer_summary,
    )
