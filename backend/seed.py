import argparse
import asyncio
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

from app.core.security import hash_password
from app.db.indexes import ensure_indexes
from app.db.mongo import close_client, get_database

IST = ZoneInfo("Asia/Kolkata")

SEED_USERS = [
    {
        "name": "ServiFlow Admin",
        "email": "admin@serviflow.com",
        "phone": "9876543210",
        "password": "Admin@123",
        "role": "admin",
    },
    {
        "name": "Aarav Patel",
        "email": "user@serviflow.com",
        "phone": "9876543211",
        "password": "User@123",
        "role": "customer",
    },
    {
        "name": "Riya Shah",
        "email": "user2@serviflow.com",
        "phone": "9876543212",
        "password": "User2@123",
        "role": "customer",
    },
]

OFFICIAL_CUSTOMER_EMAILS = ["user@serviflow.com", "user2@serviflow.com"]

SEED_SERVICES = [
    {
        "title": "Full Home Deep Cleaning",
        "category": "Home Cleaning",
        "description": "Thorough deep cleaning of bedrooms, living areas, kitchen, and bathrooms using eco-friendly disinfectants.",
        "price": 1499.0,
        "duration_mins": 180,
        "image_url": "https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Bathroom & Kitchen Scrub",
        "category": "Home Cleaning",
        "description": "Intensive tile descaling, chimney degreasing, and sanitization for spotless bathrooms and kitchens.",
        "price": 699.0,
        "duration_mins": 90,
        "image_url": "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Split AC Foam-Jet Servicing",
        "category": "AC & Appliance Repair",
        "description": "Complete indoor/outdoor coil cleaning, drain flush, and cooling performance check for split ACs.",
        "price": 599.0,
        "duration_mins": 60,
        "image_url": "https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Washing Machine & Fridge Repair",
        "category": "AC & Appliance Repair",
        "description": "Diagnostic inspection and repair for cooling, spin, drainage, and electrical faults in home appliances.",
        "price": 449.0,
        "duration_mins": 60,
        "image_url": "https://images.unsplash.com/photo-1626806787461-102c1bfaaea1?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Tap, Mixer & Leak Repair",
        "category": "Plumbing",
        "description": "Fix dripping taps, wall mixers, angle valves, and pipe joint leaks with durable spares.",
        "price": 299.0,
        "duration_mins": 45,
        "image_url": "https://images.unsplash.com/photo-1585704032915-c3400ca199e7?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Drain Unclogging & Sink Setup",
        "category": "Plumbing",
        "description": "Fast pressure clearing for blocked kitchen or washbasin drains and waste-pipe replacement.",
        "price": 499.0,
        "duration_mins": 60,
        "image_url": "https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Switchboard & MCB Repair",
        "category": "Electrical",
        "description": "Safe troubleshooting and replacement of modular switches, sockets, and tripping MCB breakers.",
        "price": 349.0,
        "duration_mins": 45,
        "image_url": "https://images.unsplash.com/photo-1621905251918-48416bd8575a?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Ceiling Fan & Light Installation",
        "category": "Electrical",
        "description": "Precision mounting and wiring for ceiling fans, chandeliers, and LED fixtures.",
        "price": 399.0,
        "duration_mins": 45,
        "image_url": "https://images.unsplash.com/photo-1558002038-1055907df827?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Classic Haircut & Grooming",
        "category": "Salon at Home",
        "description": "Hygienic doorstep haircut, beard styling, and relaxing head massage by trained stylists.",
        "price": 499.0,
        "duration_mins": 60,
        "image_url": "https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Relaxing Cleanup & Facial",
        "category": "Salon at Home",
        "description": "Rejuvenating skin cleanup and hydrating facial using single-use sterile kits at home.",
        "price": 899.0,
        "duration_mins": 75,
        "image_url": "https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Door Lock & Hinge Alignment",
        "category": "Carpentry",
        "description": "Repair squeaky doors, misaligned cabinet hinges, and install smart or deadbolt locks.",
        "price": 399.0,
        "duration_mins": 60,
        "image_url": "https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&w=800&q=80",
    },
    {
        "title": "Furniture Assembly & Wall Mount",
        "category": "Carpentry",
        "description": "Sturdy assembly of beds, wardrobes, study desks, and heavy wall shelves.",
        "price": 649.0,
        "duration_mins": 90,
        "image_url": "https://images.unsplash.com/photo-1589939705384-5185137a7f0f?auto=format&fit=crop&w=800&q=80",
    },
]

DEMO_BOOKINGS = [
    {
        "service_title": "Split AC Foam-Jet Servicing",
        "days_ahead": 1,
        "time_slot": "10:00 AM",
        "address": "Flat 14, Sunrise Apts, Navrangpura, Ahmedabad",
        "notes": "Outdoor unit is near the balcony",
        "status": "pending",
    },
    {
        "service_title": "Tap, Mixer & Leak Repair",
        "days_ahead": 2,
        "time_slot": "11:00 AM",
        "address": "B-204, Shivalik Heights, Bodakdev, Ahmedabad",
        "notes": "Kitchen sink mixer dripping",
        "status": "approved",
    },
    {
        "service_title": "Full Home Deep Cleaning",
        "days_ahead": 3,
        "time_slot": "09:00 AM",
        "address": "42, Green Park Bungalows, Satellite, Ahmedabad",
        "notes": "Focus on living room windows",
        "status": "completed",
    },
    {
        "service_title": "Ceiling Fan & Light Installation",
        "days_ahead": 4,
        "time_slot": "04:00 PM",
        "address": "18, Gulmohar Terrace, Vastrapur, Ahmedabad",
        "notes": "Bring 6ft ladder",
        "status": "rejected",
    },
    {
        "service_title": "Door Lock & Hinge Alignment",
        "days_ahead": 5,
        "time_slot": "02:00 PM",
        "address": "7, Heritage Homes, Prahlad Nagar, Ahmedabad",
        "notes": "Main door mortise lock",
        "status": "cancelled",
    },
]


async def seed(*, reset: bool = False, demo: bool = False) -> None:
    db = get_database()
    await ensure_indexes(db)
    now = datetime.now(timezone.utc)
    do_reset = reset or demo

    if do_reset:
        await db.bookings.delete_many({})
        await db.users.delete_many(
            {"role": "customer", "email": {"$nin": OFFICIAL_CUSTOMER_EMAILS}}
        )

    for user in SEED_USERS:
        user_fields = {
            "name": user["name"],
            "email": user["email"],
            "phone": user["phone"],
            "password_hash": hash_password(user["password"]),
            "role": user["role"],
        }
        update = (
            {"$set": user_fields, "$setOnInsert": {"created_at": now}}
            if do_reset
            else {"$setOnInsert": {**user_fields, "created_at": now}}
        )
        await db.users.update_one({"email": user["email"]}, update, upsert=True)

    for svc in SEED_SERVICES:
        svc_fields = {
            "title": svc["title"],
            "category": svc["category"],
            "description": svc["description"],
            "price": svc["price"],
            "duration_mins": svc["duration_mins"],
            "is_active": True,
        }
        update = (
            {
                "$set": {**svc_fields, "image_url": svc["image_url"]},
                "$setOnInsert": {"created_at": now},
            }
            if do_reset
            else {
                "$set": {"image_url": svc["image_url"]},
                "$setOnInsert": {**svc_fields, "created_at": now},
            }
        )
        await db.services.update_one({"title": svc["title"]}, update, upsert=True)

    demo_count = 0
    if demo:
        demo_user = await db.users.find_one({"email": "user@serviflow.com"})
        if not demo_user:
            raise RuntimeError("Demo customer user@serviflow.com missing after seed")
        ist_today = datetime.now(IST).date()
        docs: list[dict] = []
        for idx, item in enumerate(DEMO_BOOKINGS):
            svc_doc = await db.services.find_one({"title": item["service_title"]})
            if not svc_doc:
                raise RuntimeError(f"Seed service missing: {item['service_title']}")
            booking_date = (ist_today + timedelta(days=item["days_ahead"])).strftime("%Y-%m-%d")
            created_ts = now - timedelta(hours=5 - idx)
            doc = {
                "user_id": demo_user["_id"],
                "service_id": svc_doc["_id"],
                "booking_date": booking_date,
                "time_slot": item["time_slot"],
                "address": item["address"],
                "notes": item["notes"],
                "status": item["status"],
                "created_at": created_ts,
                "updated_at": now,
            }
            if item["status"] in ("pending", "approved"):
                doc["slot_key"] = f"{svc_doc['_id']}|{booking_date}|{item['time_slot']}"
            docs.append(doc)
        if docs:
            await db.bookings.insert_many(docs)
            demo_count = len(docs)

    users_count = await db.users.count_documents({})
    services_count = await db.services.count_documents({"is_active": True})
    bookings_count = await db.bookings.count_documents({})
    print(
        f"Seed complete (reset={do_reset}, demo={demo}): "
        f"{users_count} users, {services_count} active services, "
        f"{bookings_count} bookings (inserted {demo_count} demo)."
    )
    await close_client()


def main() -> None:
    parser = argparse.ArgumentParser(description="Seed ServiFlow database.")
    parser.add_argument(
        "--reset",
        action="store_true",
        help="Delete all bookings and non-official customers, then reseed official accounts and services.",
    )
    parser.add_argument(
        "--demo",
        action="store_true",
        help="Perform --reset and insert 5 sample bookings (one per status) for user@serviflow.com.",
    )
    args = parser.parse_args()
    asyncio.run(seed(reset=args.reset, demo=args.demo))


if __name__ == "__main__":
    main()
