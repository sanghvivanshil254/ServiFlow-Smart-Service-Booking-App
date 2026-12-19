import asyncio
import os
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import httpx
import pytest
import pytest_asyncio

os.environ["DB_NAME"] = "serviflow_test"

from app.core.config import get_settings
from app.core.security import hash_password
from app.db import mongo
from app.db.indexes import ensure_indexes
from app.main import app

IST = ZoneInfo("Asia/Kolkata")


def _future_date_str(days: int = 2) -> str:
    return (datetime.now(IST).date() + timedelta(days=days)).isoformat()


def _past_date_str(days: int = 2) -> str:
    return (datetime.now(IST).date() - timedelta(days=days)).isoformat()


@pytest_asyncio.fixture
async def client():
    get_settings.cache_clear()
    await mongo.close_client()

    db = mongo.get_database()
    await db.users.drop()
    await db.services.drop()
    await db.bookings.drop()
    await ensure_indexes(db)

    now = datetime.now(IST)
    await db.users.insert_one(
        {
            "name": "Admin User",
            "email": "admin@serviflow.com",
            "phone": "9876543210",
            "password_hash": hash_password("Admin@123"),
            "role": "admin",
            "created_at": now,
        }
    )
    svc_res = await db.services.insert_many(
        [
            {
                "title": "Split AC Foam-Jet Servicing",
                "category": "AC & Appliance Repair",
                "description": "Deep AC coil and filter cleaning.",
                "price": 599.0,
                "duration_mins": 60,
                "image_url": "https://example.com/ac.jpg",
                "is_active": True,
                "created_at": now,
            },
            {
                "title": "Full Home Deep Cleaning",
                "category": "Home Cleaning",
                "description": "Complete house deep cleaning service.",
                "price": 1499.0,
                "duration_mins": 180,
                "image_url": "https://example.com/clean.jpg",
                "is_active": True,
                "created_at": now,
            },
        ]
    )

    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://testserver") as ac:
        ac.service_ids = [str(oid) for oid in svc_res.inserted_ids]  # type: ignore[attr-defined]
        yield ac

    await mongo.get_client().drop_database("serviflow_test")
    await mongo.close_client()
    get_settings.cache_clear()


async def _register_and_login(
    client: httpx.AsyncClient,
    email: str = "customer1@example.com",
    password: str = "Pass1234",
    name: str = "Customer One",
    phone: str = "9876500001",
) -> tuple[str, dict]:
    reg = await client.post(
        "/api/auth/register",
        json={"name": name, "email": email, "phone": phone, "password": password},
    )
    assert reg.status_code == 201, reg.text
    data = reg.json()
    return data["access_token"], data["user"]


async def _login_admin(client: httpx.AsyncClient) -> str:
    res = await client.post(
        "/api/auth/login",
        json={"email": "admin@serviflow.com", "password": "Admin@123"},
    )
    assert res.status_code == 200, res.text
    return res.json()["access_token"]


async def test_auth_flow_validation_profile_and_logout(client: httpx.AsyncClient):
    # Unauthenticated /me returns 401 with {detail, code}
    unauth = await client.get("/api/auth/me")
    assert unauth.status_code == 401
    assert unauth.json()["code"] == "UNAUTHORIZED"

    token, user = await _register_and_login(client)
    assert user["role"] == "customer"

    # Duplicate email returns 409
    dup = await client.post(
        "/api/auth/register",
        json={
            "name": "Duplicate",
            "email": "customer1@example.com",
            "phone": "9876500002",
            "password": "Pass1234",
        },
    )
    assert dup.status_code == 409
    assert dup.json()["code"] == "EMAIL_EXISTS"

    # Wrong password returns 401
    bad_login = await client.post(
        "/api/auth/login",
        json={"email": "customer1@example.com", "password": "WrongPassword1"},
    )
    assert bad_login.status_code == 401

    # Profile update
    upd = await client.put(
        "/api/auth/profile",
        headers={"Authorization": f"Bearer {token}"},
        json={"name": "Updated Name", "phone": "9999988888"},
    )
    assert upd.status_code == 200
    assert upd.json()["name"] == "Updated Name"
    assert upd.json()["phone"] == "9999988888"

    # Logout returns 200
    logout = await client.post("/api/auth/logout")
    assert logout.status_code == 200


async def test_services_search_categories_and_suggestions(client: httpx.AsyncClient):
    cats = await client.get("/api/services/categories")
    assert cats.status_code == 200
    assert cats.json() == ["AC & Appliance Repair", "Home Cleaning"]

    filtered = await client.get("/api/services", params={"search": "foam", "category": "AC & Appliance Repair"})
    assert filtered.status_code == 200
    assert len(filtered.json()) == 1
    assert "Split AC" in filtered.json()[0]["title"]

    sugg = await client.get("/api/services/suggestions", params={"q": "split"})
    assert sugg.status_code == 200
    assert len(sugg.json()) == 1
    assert sugg.json()[0]["title"] == "Split AC Foam-Jet Servicing"


async def test_rbac_blocks_customer_from_admin_routes(client: httpx.AsyncClient):
    token, _ = await _register_and_login(client)
    headers = {"Authorization": f"Bearer {token}"}

    r1 = await client.get("/api/admin/bookings", headers=headers)
    assert r1.status_code == 403
    assert r1.json()["code"] == "FORBIDDEN"

    r2 = await client.post(
        "/api/admin/services",
        headers=headers,
        json={
            "title": "Blocked Service",
            "category": "Plumbing",
            "description": "Should be forbidden for customers.",
            "price": 299,
            "duration_mins": 30,
            "image_url": "https://example.com/p.jpg",
        },
    )
    assert r2.status_code == 403


async def test_duplicate_booking_and_concurrent_race(client: httpx.AsyncClient):
    token1, _ = await _register_and_login(client, email="c1@example.com")
    token2, _ = await _register_and_login(client, email="c2@example.com", phone="9876500002")
    service_id = client.service_ids[0]  # type: ignore[attr-defined]
    booking_date = _future_date_str(2)

    # Past date rejected
    past = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_id": service_id,
            "booking_date": _past_date_str(1),
            "time_slot": "10:00 AM",
            "address": "12 MG Road, Ahmedabad",
        },
    )
    assert past.status_code == 400
    assert past.json()["code"] == "PAST_SLOT"

    # Concurrent double-booking race: exactly one 201, one 409
    payload = {
        "service_id": service_id,
        "booking_date": booking_date,
        "time_slot": "10:00 AM",
        "address": "12 MG Road, Ahmedabad",
        "notes": "Ring bell twice",
    }
    res1, res2 = await asyncio.gather(
        client.post("/api/bookings", headers={"Authorization": f"Bearer {token1}"}, json=payload),
        client.post("/api/bookings", headers={"Authorization": f"Bearer {token2}"}, json=payload),
    )
    statuses = sorted([res1.status_code, res2.status_code])
    assert statuses == [201, 409], f"Expected [201, 409], got {[res1.text, res2.text]}"

    # Sequential duplicate also returns 409
    dup = await client.post("/api/bookings", headers={"Authorization": f"Bearer {token2}"}, json=payload)
    assert dup.status_code == 409
    assert dup.json()["code"] == "SLOT_ALREADY_BOOKED"

    # Slots endpoint marks 10:00 AM as taken
    slots = await client.get(
        "/api/bookings/slots",
        headers={"Authorization": f"Bearer {token2}"},
        params={"service_id": service_id, "date": booking_date},
    )
    assert slots.status_code == 200
    slot_map = {s["time_slot"]: s for s in slots.json()}
    assert slot_map["10:00 AM"]["taken"] is True
    assert slot_map["11:00 AM"]["taken"] is False


async def test_cancel_rules_and_admin_status_transitions(client: httpx.AsyncClient):
    token1, _ = await _register_and_login(client, email="c1@example.com")
    token2, _ = await _register_and_login(client, email="c2@example.com", phone="9876500002")
    admin_token = await _login_admin(client)
    service_id = client.service_ids[0]  # type: ignore[attr-defined]
    booking_date = _future_date_str(3)

    # Create booking 1
    b1 = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_id": service_id,
            "booking_date": booking_date,
            "time_slot": "11:00 AM",
            "address": "24 SG Highway, Ahmedabad",
        },
    )
    assert b1.status_code == 201
    b1_id = b1.json()["id"]

    # Non-owner cannot cancel -> 403
    wrong_cancel = await client.patch(
        f"/api/bookings/{b1_id}/cancel",
        headers={"Authorization": f"Bearer {token2}"},
    )
    assert wrong_cancel.status_code == 403

    # Owner cancels pending -> 200 and frees slot
    ok_cancel = await client.patch(
        f"/api/bookings/{b1_id}/cancel",
        headers={"Authorization": f"Bearer {token1}"},
    )
    assert ok_cancel.status_code == 200
    assert ok_cancel.json()["status"] == "cancelled"

    # Re-booking freed slot succeeds for customer 2
    b2 = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token2}"},
        json={
            "service_id": service_id,
            "booking_date": booking_date,
            "time_slot": "11:00 AM",
            "address": "88 CG Road, Ahmedabad",
        },
    )
    assert b2.status_code == 201
    b2_id = b2.json()["id"]

    # Invalid direct jump pending -> completed returns 400
    bad_jump = await client.patch(
        f"/api/admin/bookings/{b2_id}/status",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"status": "completed"},
    )
    assert bad_jump.status_code == 400
    assert bad_jump.json()["code"] == "INVALID_STATUS_TRANSITION"

    # Valid pending -> approved
    approved = await client.patch(
        f"/api/admin/bookings/{b2_id}/status",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"status": "approved"},
    )
    assert approved.status_code == 200
    assert approved.json()["status"] == "approved"
    assert approved.json()["customer"]["email"] == "c2@example.com"

    # Customer cannot cancel approved booking -> 409
    cancel_approved = await client.patch(
        f"/api/bookings/{b2_id}/cancel",
        headers={"Authorization": f"Bearer {token2}"},
    )
    assert cancel_approved.status_code == 409

    # Valid approved -> completed
    completed = await client.patch(
        f"/api/admin/bookings/{b2_id}/status",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"status": "completed"},
    )
    assert completed.status_code == 200
    assert completed.json()["status"] == "completed"

    # Terminal completed -> rejected returns 400
    terminal = await client.patch(
        f"/api/admin/bookings/{b2_id}/status",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"status": "rejected"},
    )
    assert terminal.status_code == 400


async def test_admin_soft_delete_keeps_booking_history_intact(client: httpx.AsyncClient):
    token1, _ = await _register_and_login(client, email="c1@example.com")
    admin_token = await _login_admin(client)
    service_id = client.service_ids[1]  # type: ignore[attr-defined]
    booking_date = _future_date_str(4)

    booking = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_id": service_id,
            "booking_date": booking_date,
            "time_slot": "02:00 PM",
            "address": "101 Satellite Rd, Ahmedabad",
        },
    )
    assert booking.status_code == 201

    deleted = await client.delete(
        f"/api/admin/services/{service_id}",
        headers={"Authorization": f"Bearer {admin_token}"},
    )
    assert deleted.status_code == 200
    assert deleted.json()["is_active"] is False

    # Public catalog hides inactive service
    catalog = await client.get("/api/services")
    assert all(s["id"] != service_id for s in catalog.json())

    # New booking for soft-deleted service fails
    blocked = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_id": service_id,
            "booking_date": booking_date,
            "time_slot": "03:00 PM",
            "address": "101 Satellite Rd, Ahmedabad",
        },
    )
    assert blocked.status_code == 404

    # Historical booking still renders service details
    my_bookings = await client.get(
        "/api/bookings/my",
        headers={"Authorization": f"Bearer {token1}"},
    )
    assert my_bookings.status_code == 200
    assert my_bookings.json()[0]["service"]["title"] == "Full Home Deep Cleaning"


async def test_multi_service_bundle_booking_and_slot_locks(client: httpx.AsyncClient):
    token1, _ = await _register_and_login(client, email="bundle1@example.com")
    token2, _ = await _register_and_login(client, email="bundle2@example.com", phone="9876500009")
    svc_ids = client.service_ids  # type: ignore[attr-defined]
    booking_date = _future_date_str(5)

    # Batch booking across categories creates one independent ticket per service
    created = await client.post(
        "/api/bookings/batch",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_ids": svc_ids,
            "booking_date": booking_date,
            "time_slot": "01:00 PM",
            "address": "14 Sunrise Apts, Ahmedabad",
            "notes": "Bundle test",
        },
    )
    assert created.status_code == 201, created.text
    tickets = created.json()
    assert len(tickets) == 2
    assert [t["service_id"] for t in tickets] == svc_ids
    assert tickets[0]["id"] != tickets[1]["id"]

    # Combined slots check shows 01:00 PM taken for second service as well
    slots_single = await client.get(
        "/api/bookings/slots",
        headers={"Authorization": f"Bearer {token2}"},
        params={"service_id": svc_ids[1], "date": booking_date},
    )
    assert slots_single.status_code == 200
    assert {s["time_slot"]: s["taken"] for s in slots_single.json()}["01:00 PM"] is True

    slots_bundle = await client.get(
        "/api/bookings/slots",
        headers={"Authorization": f"Bearer {token2}"},
        params={"service_ids": ",".join(svc_ids), "date": booking_date},
    )
    assert slots_bundle.status_code == 200
    assert {s["time_slot"]: s["taken"] for s in slots_bundle.json()}["01:00 PM"] is True

    # Batch booking colliding on ANY slot must fail 409 without partial creation
    conflict_date = _future_date_str(6)
    pre_book = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token2}"},
        json={
            "service_id": svc_ids[1],
            "booking_date": conflict_date,
            "time_slot": "02:00 PM",
            "address": "99 Navrangpura, Ahmedabad",
        },
    )
    assert pre_book.status_code == 201

    batch_conflict = await client.post(
        "/api/bookings/batch",
        headers={"Authorization": f"Bearer {token1}"},
        json={
            "service_ids": svc_ids,
            "booking_date": conflict_date,
            "time_slot": "02:00 PM",
            "address": "14 Sunrise Apts, Ahmedabad",
        },
    )
    assert batch_conflict.status_code == 409
    # Verify rollback: service 0 on conflict_date must NOT have been booked
    slots_clean = await client.get(
        "/api/bookings/slots",
        headers={"Authorization": f"Bearer {token1}"},
        params={"service_id": svc_ids[0], "date": conflict_date},
    )
    assert {s["time_slot"]: s["taken"] for s in slots_clean.json()}["02:00 PM"] is False

    # Cancelling ONLY the second ticket frees ONLY service 1 while keeping service 0 active
    cancelled = await client.patch(
        f"/api/bookings/{tickets[1]['id']}/cancel",
        headers={"Authorization": f"Bearer {token1}"},
    )
    assert cancelled.status_code == 200

    rebooked = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token2}"},
        json={
            "service_id": svc_ids[1],
            "booking_date": booking_date,
            "time_slot": "01:00 PM",
            "address": "99 Navrangpura, Ahmedabad",
        },
    )
    assert rebooked.status_code == 201

    still_taken = await client.post(
        "/api/bookings",
        headers={"Authorization": f"Bearer {token2}"},
        json={
            "service_id": svc_ids[0],
            "booking_date": booking_date,
            "time_slot": "01:00 PM",
            "address": "99 Navrangpura, Ahmedabad",
        },
    )
    assert still_taken.status_code == 409


async def test_validation_rejects_whitespace_service_and_bad_object_id(client: httpx.AsyncClient):
    admin_token = await _login_admin(client)
    headers = {"Authorization": f"Bearer {admin_token}"}

    bad_service = await client.post(
        "/api/admin/services",
        headers=headers,
        json={
            "title": "   ",
            "category": "Plumbing",
            "description": "Valid description.",
            "price": 199,
            "duration_mins": 30,
            "image_url": "https://example.com/p.jpg",
        },
    )
    assert bad_service.status_code == 422

    bad_id = await client.get("/api/services/not-an-object-id")
    assert bad_id.status_code == 400
    assert bad_id.json()["code"] == "INVALID_ID"
