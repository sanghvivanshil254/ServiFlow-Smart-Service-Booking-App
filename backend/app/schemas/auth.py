import re
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, EmailStr, Field, field_validator


def _validate_phone(value: str) -> str:
    cleaned = re.sub(r"\D", "", value)
    if len(cleaned) != 10:
        raise ValueError("Phone number must be exactly 10 digits")
    return cleaned


def _validate_password(value: str) -> str:
    if len(value) < 8 or not any(ch.isdigit() for ch in value):
        raise ValueError("Password must be at least 8 characters and include a number")
    return value


class UserOut(BaseModel):
    id: str
    name: str
    email: EmailStr
    phone: str
    role: Literal["customer", "admin"]
    created_at: datetime


class RegisterRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=80)
    email: EmailStr
    phone: str
    password: str

    @field_validator("name")
    @classmethod
    def strip_name(cls, v: str) -> str:
        v = v.strip()
        if len(v) < 2:
            raise ValueError("Name must be at least 2 characters")
        return v

    @field_validator("phone")
    @classmethod
    def check_phone(cls, v: str) -> str:
        return _validate_phone(v)

    @field_validator("password")
    @classmethod
    def check_password(cls, v: str) -> str:
        return _validate_password(v)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=1)


class ProfileUpdateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=80)
    phone: str
    password: str | None = None

    @field_validator("name")
    @classmethod
    def strip_name(cls, v: str) -> str:
        v = v.strip()
        if len(v) < 2:
            raise ValueError("Name must be at least 2 characters")
        return v

    @field_validator("phone")
    @classmethod
    def check_phone(cls, v: str) -> str:
        return _validate_phone(v)

    @field_validator("password")
    @classmethod
    def check_password(cls, v: str | None) -> str | None:
        if v is None or v == "":
            return None
        return _validate_password(v)


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class MessageResponse(BaseModel):
    message: str
