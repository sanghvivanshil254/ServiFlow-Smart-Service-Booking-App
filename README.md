# ServiFlow — Smart Service Booking Application

On-demand home & lifestyle service booking mobile app built with **Flutter**, **Python FastAPI**, **MongoDB**, and **JWT**.

## Repository Layout
- [`backend/`](backend/README.md) — FastAPI REST API, MongoDB indexes, `seed.py`, pytest integration tests, `docs/openapi.json`, and Postman collection
- [`frontend/`](frontend/README.md) — Flutter mobile app (Customer & Admin flows, Light/Dark themes, EN/GU localization, Hive offline cache, local polling notifications)
- [`screenshots/`](screenshots) — App screenshots (Light & Dark, Customer & Admin)
- [`DECISIONS.md`](DECISIONS.md) — Architectural decisions and interview defense notes

## Demo Credentials
| Role | Email | Password |
|---|---|---|
| Admin | `admin@serviflow.com` | `Admin@123` |
| Customer | `user@serviflow.com` | `User@123` |

## Quick Start

### 1. Backend (FastAPI + MongoDB)
```powershell
cd backend
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
python seed.py
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
- Swagger UI: http://localhost:8000/docs
- OpenAPI JSON: [`backend/docs/openapi.json`](backend/docs/openapi.json)
- Postman Collection: [`backend/docs/ServiFlow.postman_collection.json`](backend/docs/ServiFlow.postman_collection.json)
- Run tests: `pytest -v`

### 2. Frontend (Flutter)
```powershell
cd frontend
flutter create . --project-name serviflow --org com.serviflow --platforms=android
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

## Database Schema Overview
- **`users`**: `_id`, `name`, `email` (unique), `phone`, `password_hash` (bcrypt), `role` (`customer` | `admin`), `created_at`
- **`services`**: `_id`, `title`, `category`, `description`, `price`, `duration_mins`, `image_url`, `is_active`, `created_at`
- **`bookings`**: `_id`, `user_id` (ObjectId ref `users`), `service_id` (ObjectId ref `services`), `booking_date` (`YYYY-MM-DD`), `time_slot`, `address`, `notes`, `status` (`pending` | `approved` | `rejected` | `cancelled` | `completed`), `slot_key` (partial unique index while `pending`/`approved`), `created_at`, `updated_at`
