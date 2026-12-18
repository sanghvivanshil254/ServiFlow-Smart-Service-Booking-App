# ServiFlow Backend (FastAPI + MongoDB)

REST API for the **ServiFlow** Smart Service Booking Application.

## Prerequisites
- Python 3.12+ (recommended; tested with Python 3.12.10)
- MongoDB running locally on `mongodb://localhost:27017`

## Setup & Run (Windows PowerShell)

```powershell
cd backend
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Update `JWT_SECRET` in `.env` before sharing or deploying.

### Seed Sample Data
> **Warning (Development Only):** `python seed.py --reset` and `python seed.py --demo` **permanently delete all bookings and all non-demo customer accounts** in the configured database. Only run those flags in local development or demo environments — never against a production database.

Creates 1 admin, 2 demo customers, and 12 services across 6 categories:

```powershell
# Idempotent seed (safe on an already-seeded DB)
python seed.py

# Clean reset: clears bookings + non-official customer accounts and reseeds users/services
python seed.py --reset

# Clean reset + 5 demo bookings for user@serviflow.com across all 5 statuses
python seed.py --demo
```

### Start Development Server
Bind to `0.0.0.0` so an Android emulator (`http://10.0.2.2:8000`) or LAN device can connect:

```powershell
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
- Exported OpenAPI JSON: `docs/openapi.json`

## Demo Credentials
| Role | Email | Password |
|---|---|---|
| Admin | `admin@serviflow.com` | `Admin@123` |
| Customer 1 | `user@serviflow.com` | `User@123` |
| Customer 2 | `user2@serviflow.com` | `User2@123` |

## Database Schema & Indexes
- **`users`**: `_id`, `name`, `email` (unique), `phone`, `password_hash` (bcrypt), `role` (`customer` | `admin`), `created_at`
- **`services`**: `_id`, `title`, `category`, `description`, `price`, `duration_mins`, `image_url`, `is_active`, `created_at`
- **`bookings`**: `_id`, `user_id` (ObjectId ref `users`), `service_id` (ObjectId ref `services`), `booking_date` (`YYYY-MM-DD`), `time_slot`, `address`, `notes`, `status` (`pending` | `approved` | `rejected` | `cancelled` | `completed`), `slot_key` (`"<service_id>|<booking_date>|<time_slot>"` present only while `pending`/`approved`), `created_at`, `updated_at`
- **Duplicate-slot lock**: Unique partial index `uq_bookings_active_slot_key` on `slot_key` (`{slot_key: {$type: "string"}}`) guarantees atomic conflict prevention (`409 Conflict`) under concurrent requests.

## Running Tests
Tests run against a dedicated test MongoDB database (`serviflow_test`) and clean it up automatically:

```powershell
pytest -v
```
