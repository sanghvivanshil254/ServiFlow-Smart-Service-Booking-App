import re
from datetime import datetime
from typing import Annotated, Literal

from pydantic import AfterValidator, BaseModel, BeforeValidator, EmailStr, Field


def _strip_name(value: str) -> str:
    if not isinstance(value, str):
        return value
    cleaned = value.strip()
    if len(cleaned) < 2:
        raise ValueError("Name must be at least 2 characters")
    return cleaned


def _validate_phone(value: str) -> str:
    cleaned = re.sub(r"\D", "", value)
    if len(cleaned) != 10:
        raise ValueError("Phone number must be exactly 10 digits")
    return cleaned


def _validate_password(value: str) -> str:
    if len(value) < 8 or not any(ch.isdigit() for ch in value):
        raise ValueError("Password must be at least 8 characters and include a number")
    return value


def _validate_optional_password(value: str | None) -> str | None:
    if not value:
        return None
    return _validate_password(value)


NameStr = Annotated[str, BeforeValidator(_strip_name), Field(min_length=2, max_length=80)]
PhoneStr = Annotated[str, AfterValidator(_validate_phone)]
PasswordStr = Annotated[str, AfterValidator(_validate_password)]
OptionalPasswordStr = Annotated[str | None, AfterValidator(_validate_optional_password)]


class UserOut(BaseModel):
    id: str
    name: str
    email: EmailStr
    phone: str
    role: Literal["customer", "admin"]
    created_at: datetime


class RegisterRequest(BaseModel):
    name: NameStr
    email: EmailStr
    phone: PhoneStr
    password: PasswordStr


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=1)


class ProfileUpdateRequest(BaseModel):
    name: NameStr
    phone: PhoneStr
    password: OptionalPasswordStr = None


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class MessageResponse(BaseModel):
    message: str
