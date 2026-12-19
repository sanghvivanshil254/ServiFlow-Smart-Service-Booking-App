# ServiFlow — Smart Service Booking App

On-demand home and lifestyle service booking application built with **Flutter**, **FastAPI**, **MongoDB**, and **JWT** RBAC, styled with a tactile **"Job Card"** design system across **Day shift** (light paper `#F5EFE4` & safety orange `#FF6B1A`) and **Night shift** (deep teal-slate `#0C1416` / `#142226`) themes.

---

## Table of Contents
1. [Complete Setup & Installation Instructions](#complete-setup--installation-instructions)
2. [Demo Credentials](#demo-credentials)
3. [Visual App Navigation Guide (Screenshots)](#visual-app-navigation-guide-screenshots)
4. [Feature Map](#feature-map)
5. [Architecture](#architecture)
6. [Running Tests](#running-tests)
7. [API Documentation & Postman](#api-documentation--postman)
8. [Project Structure](#project-structure)
9. [Known Limitations](#known-limitations)
10. [Font Licenses](#font-licenses)

---

## Complete Setup & Installation Instructions

### Prerequisites
- **Python 3.12+** (tested on `3.12.10`)
- **MongoDB Community Server** running locally on `mongodb://localhost:27017`
- **Flutter SDK 3.x** (`flutter doctor` clean with Android toolchain & emulator or physical device)

### 1. Clone the Repository

```powershell
git clone https://github.com/sanghvivanshil254/ServiFlow-Smart-Service-Booking-App.git
cd ServiFlow-Smart-Service-Booking-App
```

### 2. Backend Setup (FastAPI + MongoDB)

```powershell
cd backend

# Create and activate virtual environment
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1

# Install dependencies
pip install -r requirements.txt

# Create environment config
Copy-Item .env.example .env
```

Review `backend/.env` and set a strong `JWT_SECRET` for non-local use:

```env
MONGO_URI=mongodb://localhost:27017
DB_NAME=serviflow
JWT_SECRET=change-this-to-a-long-random-secret-key
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=1440
```

Make sure MongoDB is running, then seed sample data (1 admin, 2 customers, 12 services, and 5 demo bookings across all statuses):

> **Warning (Development Only):** `--reset` and `--demo` delete all existing bookings and non-demo customer accounts. Use plain `python seed.py` for an idempotent upsert without deleting data.

```powershell
python seed.py --demo
```

Start the FastAPI server (`0.0.0.0` allows both the Android emulator via `10.0.2.2` and LAN devices to connect):

```powershell
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Verify the backend is live:
- Health check: `http://localhost:8000/api/health` → `{"status":"ok"}`
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

### 3. Frontend Setup (Flutter)

Open a **second** terminal window:

```powershell
cd frontend
flutter pub get
```

Run on an **Android Emulator** (connects to host port `8000` via `10.0.2.2`):

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Run on a **Physical Android Phone** on the same Wi-Fi (replace `<YOUR-LAN-IP>` with your PC's IPv4 from `ipconfig`):

```powershell
flutter run --dart-define=API_BASE_URL=http://<YOUR-LAN-IP>:8000
```

Build a **Release APK**:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Output APK: `frontend/build/app/outputs/flutter-apk/app-release.apk`  
*(Assessment builds sign `release` using the debug keystore; see [`DECISIONS.md`](./DECISIONS.md).)*

---

## Demo Credentials

| Role | Email | Password | Notes |
|---|---|---|---|
| **Admin** | `admin@serviflow.com` | `Admin@123` | Full Dispatch Board, Rate card, Bookings access |
| **Customer 1** | `user@serviflow.com` | `User@123` | Has 5 seeded bookings (`pending`, `approved`, `completed`, `rejected`, `cancelled`) |
| **Customer 2** | `user2@serviflow.com` | `User2@123` | Clean account for testing taken slots / `409 Conflict` |

---

## Visual App Navigation Guide (Screenshots)

### Customer Flow

#### 1. Authentication (Login & Registration Validation)
Sign in or create a new customer account with inline validation (email format, 10-digit phone, 8+ char password with a digit).

| Login (Gujarati Night Shift) | Register Validation (Day Shift) |
|---|---|
| ![Login GU Night](./screenshots/09_login_gu_night.png) | ![Register Validation Day](./screenshots/09_register_validation_day.png) |

#### 2. Home, Search Suggestions & Room Picker
Browse by **trade chips**, type into the 400ms debounced search bar for ranked suggestions, or tap a room on the interactive **2.5D House Room Picker** (`Kitchen`, `Bathroom`, `Living room`, `Bedroom`).

| Home (Day Shift) | Search Suggestions | Room View | Home (Night Shift) |
|---|---|---|---|
| ![Home Day](./screenshots/08_home_day.png) | ![Search Suggestions](./screenshots/09_search_suggestions_day.png) | ![Room View](./screenshots/08_room_view_day.png) | ![Home Night](./screenshots/08_home_night.png) |

#### 3. Service Detail & Slot Selection
Inspect service details, pricing, and duration, then pick a date on the 14-day **Tape Measure Date Strip** and an available hourly slot (`09:00 AM`–`06:00 PM` IST). Taken slots show a hatched `BOOKED` stamp; concurrent double-booking triggers `409 Conflict` + shake + refresh.

| Service Detail (Day) | Booking Slots (Day) | Booked / Disabled Slots | 409 Conflict Handling |
|---|---|---|---|
| ![Service Detail Day](./screenshots/04_service_detail_day.png) | ![Booking Slots Day](./screenshots/04_booking_slots_day.png) | ![Slots Booked](./screenshots/09_slots_booked_day.png) | ![Slot Taken 409](./screenshots/04_slot_taken_409.png) |

#### 4. Job Card Ticket Confirmation
After confirming, the app renders a tear-off **Job Card** ticket with deterministic barcode and animated status stamp.

| Ticket (Day Shift) | Ticket (Night Shift) | Ticket (Gujarati) |
|---|---|---|
| ![Ticket Day](./screenshots/04_ticket_day.png) | ![Ticket Night](./screenshots/04_ticket_night.png) | ![Ticket GU](./screenshots/08_ticket_gu.png) |

#### 5. Booking History & Pipeline Tracker
Track bookings across **Upcoming**, **Completed**, and **Cancelled** tabs. Tap any card to open the **Pipeline Tracker** bottom sheet showing exact lifecycle progress.

| Upcoming History (Day) | Cancelled History (Night) | Tracker: Pending (Night) | Tracker: Approved (Day) |
|---|---|---|---|
| ![History Upcoming](./screenshots/05_history_upcoming_day.png) | ![History Cancelled](./screenshots/05_history_cancelled_night.png) | ![Tracker Pending](./screenshots/05_tracker_pending_night.png) | ![Tracker Approved](./screenshots/05_tracker_approved_day.png) |

#### 6. Cancel Pending Booking & Slot Freed
Only `pending` bookings can be cancelled. Cancelling unsets `slot_key` in MongoDB and immediately frees the slot for other customers.

| Cancel Dialog | Cancelled Done | Slot Freed |
|---|---|---|
| ![Cancel Dialog](./screenshots/06_cancel_dialog_day.png) | ![Cancel Done](./screenshots/09_cancel_done_day.png) | ![Slot Freed](./screenshots/06_slot_freed_day.png) |

#### 7. Profile, Theme, Language & Offline Mode
Edit your profile/password, toggle **Auto / Day shift / Night shift**, switch between **English** and **Gujarati**, or browse cached data read-only when offline.

| Profile (Day) | Profile (Night) | Profile (Gujarati) | Offline Banner (GU Night) |
|---|---|---|---|
| ![Profile Day](./screenshots/06_profile_day.png) | ![Profile Night](./screenshots/06_profile_night.png) | ![Profile GU](./screenshots/06_profile_gu.png) | ![Offline Banner](./screenshots/09_offline_banner_gu_night.png) |

---

### Admin Flow

#### 1. Dispatch Board & Booking Approval
Admins log in to a role-guarded **Dispatch Board** with tappable `FlipCounter` tiles. Tap a status tile to filter bookings, then **swipe right/left** (or use accessible fallback buttons) to Approve, Complete, or Reject.

| Dispatch Board (Day) | Dispatch Board (Night) | Swipe Mid-Drag (Night) | Admin Approved (Day) |
|---|---|---|---|
| ![Admin Board Day](./screenshots/07_admin_board_day.png) | ![Admin Board Night](./screenshots/07_admin_board_night.png) | ![Swipe Mid-Drag](./screenshots/07_swipe_mid_drag_night.png) | ![Admin Approved](./screenshots/09_admin_approved_day.png) |

#### 2. Rate Card (Service Management)
Add, edit, toggle `ON SHELF` / `OFF SHELF`, or soft-delete services without breaking historical booking records.

| Rate Card (Day) | Rate Card (Night) | Add Service Sheet | Bookings (Gujarati) |
|---|---|---|---|
| ![Rate Card Day](./screenshots/07_rate_card_day.png) | ![Rate Card Night](./screenshots/07_rate_card_night.png) | ![Add Service Sheet](./screenshots/07_add_service_sheet_day.png) | ![Admin Bookings GU](./screenshots/07_admin_bookings_gu.png) |

---

## Feature Map

### Required Modules
| Module | Key Capabilities |
|---|---|
| **Authentication** | Registration, login, stateless logout, JWT persistence (`FlutterSecureStorage`), `GET /api/auth/me` session restore, profile + password updates, inline validation, auto-logout on `401` (preserves token/caches on transient offline cold start). |
| **Customer Home** | 2.5D interactive `HouseRoomPicker`, category chips, `JobTag` cards with cached images + icon fallbacks, multi-service **Job Bag** bundle selection, 400 ms debounced search, floating suggestions overlay, pull-to-refresh, skeletons, empty & error retry states. |
| **Booking & History** | 14-day `TapeMeasureDateStrip` (IST), hourly `HatchedSlotChip` picker with `BOOKED` stamps, atomic duplicate-slot lock (`slot_key` partial unique index → `409` shake + refresh), tear-off `TicketCard` confirmation, Upcoming/Completed/Cancelled tabs, `PipelineTracker` sheet, pending-only cancel. |
| **Admin Panel** | Role-guarded `DISPATCH BOARD` with tappable `FlipCounter` tiles, swipeable `SwipeDispatchCard` (`allowedNextStatuses` guard + fallback buttons), `Rate card` service manager (`ON SHELF` / `OFF SHELF` toggle, soft delete, Add/Edit bottom sheet). |
| **Backend API** | Layered FastAPI (`routers/` → `services/` → `db/`), `motor` async MongoDB + `ObjectId` references, `bcrypt` hashing, PyJWT auth, `Depends(require_admin)`, normalized `{detail, code}` errors, Swagger `/docs`, idempotent `seed.py`. |

### Optional Bonus Features
1. **Dark Mode (`Night shift`):** Persisted `Auto` / `Day shift` / `Night shift` switcher using `JobCardColors` `ThemeExtension`.
2. **Gujarati + English (`en` / `gu`):** Full ARB translations with bundled `Noto Sans Gujarati` font fallback and localized notifications.
3. **Offline Caching (`Hive`):** Caches catalog, categories, per-id service details (`cached_service_detail_<id>`), and read-only booking history with safe JSON corruption recovery.
4. **Intelligent Search Suggestions:** 3-tier backend ranking (title prefix > word/substring > category, max 6) + top-5 saved recent searches.
5. **Local Polling Notifications:** 30-second foreground poll (`WidgetsBindingObserver` pauses in background, refreshes on resume) firing localized `flutter_local_notifications` alerts. *(Local polling, not FCM.)*

---

## Architecture

```mermaid
flowchart LR
  subgraph Flutter ["Flutter Client (lib/)"]
    UI["Screens & JobCard Painters"] --> Prov["Riverpod Providers"]
    Prov --> Repo["Repositories"]
    Repo --> Dio["Dio Client (JWT + 401 Interceptor)"]
    Repo --> Cache["Hive LocalCacheService"]
    Prov --> Sec["FlutterSecureStorage (JWT)"]
  end

  Dio -- "REST JSON ({detail, code})" --> Router["FastAPI Routers"]

  subgraph Backend ["FastAPI + MongoDB (backend/app/)"]
    Router --> Deps["Depends: get_current_user / require_admin"]
    Router --> Svc["Services Layer (slot_key lock, transitions)"]
    Svc --> Mongo[("MongoDB: users, services, bookings")]
  end
```

---

## Running Tests

### Backend (`pytest`)
Runs against a temporary `serviflow_test` MongoDB database (dropped automatically after tests):

```powershell
cd backend
.\.venv\Scripts\Activate.ps1
pytest -v
```
*(Current status: **8 passed**)*

### Frontend (`flutter analyze` & `flutter test`)

```powershell
cd frontend
flutter analyze
flutter test
```
*(Current status: **0 analyzer issues**, **48 passed**)*

---

## API Documentation & Postman

- **Interactive Swagger UI:** `http://localhost:8000/docs`
- **Exported OpenAPI Spec:** [`backend/docs/openapi.json`](./backend/docs/openapi.json)
- **Postman Collection v2.1:** [`backend/docs/ServiFlow.postman_collection.json`](./backend/docs/ServiFlow.postman_collection.json)
- **Postman Environment:** [`backend/docs/ServiFlow.postman_environment.json`](./backend/docs/ServiFlow.postman_environment.json) (`baseUrl` = `http://localhost:8000`, `token`)

---

## Project Structure

```text
ServiFlow-Smart-Service-Booking-App/
├─ backend/
│  ├─ app/
│  │  ├─ core/          # config.py, security.py (bcrypt + PyJWT), deps.py, errors.py
│  │  ├─ db/            # mongo.py, indexes.py (slot_key unique partial index)
│  │  ├─ routers/       # auth.py, services.py, bookings.py, admin.py
│  │  ├─ schemas/       # Pydantic v2 models & shared Annotated validators
│  │  └─ services/      # Business logic (atomic booking, transitions, catalog)
│  ├─ docs/             # openapi.json, ServiFlow.postman_collection.json, environment
│  ├─ tests/            # test_api.py (8 async httpx integration tests)
│  ├─ seed.py           # Idempotent seeder (--reset / --demo)
│  ├─ requirements.txt
│  └─ .env.example
├─ frontend/
│  ├─ assets/google_fonts/   # Bundled TTFs + licenses/ (SIL OFL 1.1)
│  ├─ lib/
│  │  ├─ core/          # theme/, network/, storage/, router/, notifications/, widgets/jobcard/
│  │  ├─ features/      # auth/, services/, booking/, admin/, profile/
│  │  └─ l10n/          # app_en.arb, app_gu.arb + generated localizations
│  └─ test/             # 12 unit/widget test files (48 passing tests)
├─ .planning/codebase/  # GSD codebase map (STACK, ARCHITECTURE, STRUCTURE, etc.)
├─ docs/                # CODE_TOUR.md, RUBRIC_CHECK.md, DEMO_SCRIPT.md
├─ screenshots/         # Day shift, Night shift & Gujarati captures
├─ DECISIONS.md         # Architecture & design decision log
└─ README.md
```

---

## Known Limitations

- **Notifications are local polling-based (not FCM):** Alerts run on a 30-second foreground timer plus immediate resume refresh and do not fire while the app process is terminated.
- **No refresh tokens / rate limiting:** Single 24-hour JWT access tokens without refresh rotation, server-side revocation, or endpoint throttling.
- **Fixed hourly schedule (`Asia/Kolkata`):** Slots run `09:00 AM`–`06:00 PM` per service without multi-technician concurrency or custom shop hours.
- **Catalog strings remain English:** All UI chrome, forms, dates, status chips, and notifications localize to Gujarati (`gu`), while database service titles/descriptions stay in English.
- **Offline mode is read-only:** Booking creation, cancellations, and admin edits require a live backend connection.

---

## Font Licenses

`Bricolage Grotesque`, `DM Mono`, and `Noto Sans Gujarati` font binaries are bundled offline under [`frontend/assets/google_fonts/`](./frontend/assets/google_fonts/) (`GoogleFonts.config.allowRuntimeFetching = false`) and licensed under the **SIL Open Font License 1.1** (`frontend/assets/google_fonts/licenses/`).
