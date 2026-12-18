from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field

BookingStatus = Literal["pending", "approved", "rejected", "cancelled", "completed"]


class BookingCreateRequest(BaseModel):
    service_id: str = Field(..., min_length=1)
    booking_date: str = Field(..., pattern=r"^\d{4}-\d{2}-\d{2}$")
    time_slot: str = Field(..., min_length=1)
    address: str = Field(..., min_length=5, max_length=300)
    notes: str = Field(default="", max_length=500)


class SlotStatusOut(BaseModel):
    time_slot: str
    taken: bool
    is_past: bool


class BookingServiceSummary(BaseModel):
    id: str
    title: str
    category: str
    price: float
    duration_mins: int
    image_url: str


class BookingCustomerSummary(BaseModel):
    id: str
    name: str
    email: str
    phone: str


class BookingOut(BaseModel):
    id: str
    user_id: str
    service_id: str
    booking_date: str
    time_slot: str
    address: str
    notes: str
    status: BookingStatus
    created_at: datetime
    updated_at: datetime
    service: BookingServiceSummary | None = None
    customer: BookingCustomerSummary | None = None


class BookingStatusUpdateRequest(BaseModel):
    status: Literal["approved", "rejected", "completed"]
