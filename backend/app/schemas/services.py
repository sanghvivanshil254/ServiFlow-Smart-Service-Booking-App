from datetime import datetime

from pydantic import BaseModel, Field


class ServiceOut(BaseModel):
    id: str
    title: str
    category: str
    description: str
    price: float
    duration_mins: int
    image_url: str
    is_active: bool
    created_at: datetime


class ServiceSuggestionOut(BaseModel):
    id: str
    title: str
    category: str
    price: float


class ServiceCreateRequest(BaseModel):
    title: str = Field(..., min_length=2, max_length=120)
    category: str = Field(..., min_length=2, max_length=60)
    description: str = Field(..., min_length=5, max_length=1000)
    price: float = Field(..., gt=0)
    duration_mins: int = Field(..., gt=0, le=720)
    image_url: str = Field(..., min_length=1, max_length=500)


class ServiceUpdateRequest(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=120)
    category: str | None = Field(default=None, min_length=2, max_length=60)
    description: str | None = Field(default=None, min_length=5, max_length=1000)
    price: float | None = Field(default=None, gt=0)
    duration_mins: int | None = Field(default=None, gt=0, le=720)
    image_url: str | None = Field(default=None, min_length=1, max_length=500)
    is_active: bool | None = None
