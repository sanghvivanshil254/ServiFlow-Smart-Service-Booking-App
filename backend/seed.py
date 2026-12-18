import asyncio
from datetime import datetime, timezone

from app.core.security import hash_password
from app.db.indexes import ensure_indexes
from app.db.mongo import close_client, get_database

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
]

SEED_SERVICES = [
    {
        "title": "Full Home Deep Cleaning",
        "category": "Home Cleaning",
        "description": "Thorough deep cleaning of bedrooms, living areas, kitchen, and bathrooms using eco-friendly disinfectants.",
        "price": 1499.0,
        "duration_mins": 180,
        "image_url": "https://images.unsplash.com/photo-1581578731548-c6464f3cc3b6?auto=format&fit=crop&w=800&q=80",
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


async def seed() -> None:
    db = get_database()
    await ensure_indexes(db)
    now = datetime.now(timezone.utc)

    for user in SEED_USERS:
        await db.users.update_one(
            {"email": user["email"]},
            {
                "$setOnInsert": {
                    "name": user["name"],
                    "email": user["email"],
                    "phone": user["phone"],
                    "password_hash": hash_password(user["password"]),
                    "role": user["role"],
                    "created_at": now,
                }
            },
            upsert=True,
        )

    for svc in SEED_SERVICES:
        await db.services.update_one(
            {"title": svc["title"]},
            {
                "$setOnInsert": {
                    "title": svc["title"],
                    "category": svc["category"],
                    "description": svc["description"],
                    "price": svc["price"],
                    "duration_mins": svc["duration_mins"],
                    "image_url": svc["image_url"],
                    "is_active": True,
                    "created_at": now,
                }
            },
            upsert=True,
        )

    users_count = await db.users.count_documents({})
    services_count = await db.services.count_documents({"is_active": True})
    print(f"Seed complete: {users_count} users, {services_count} active services.")
    await close_client()


if __name__ == "__main__":
    asyncio.run(seed())
