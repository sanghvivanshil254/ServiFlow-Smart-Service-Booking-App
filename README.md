# ServiFlow — Smart Service Booking App

On-demand home and lifestyle service booking application built with **Flutter**, **FastAPI**, **MongoDB**, and **JWT** RBAC, styled with a tactile **"Job Card"** design system across **Day shift** (light paper `#F5EFE4` & safety orange `#FF6B1A`) and **Night shift** (deep teal-slate `#0C1416` / `#142226`) themes.

---

## Feature Map (Practical Assessment Alignment)

### Required Modules
| Module | Key Capabilities |
|---|---|
| **Authentication** | Registration, login, stateless logout, JWT persistence (`FlutterSecureStorage`), `GET /api/auth/me` session restore, profile + password updates, inline validation (email, 10-digit phone, `>=8` char password with digit), auto-logout on `401`. |
| **Customer Home** | Problem-first 2.5D interactive `HouseRoomPicker` (Kitchen, Bathroom, Living room, Bedroom), category chips, `JobTag` cards with cached images + icon fallbacks, 400 ms debounced search, floating suggestions overlay, pull-to-refresh, loading skeletons, empty & error retry states. |
| **Booking & History** | 14-day `TapeMeasureDateStrip` (IST today-aligned), hourly `HatchedSlotChip` picker (`09:00 AM`–`06:00 PM`) with taken `BOOKED` stamps, atomic duplicate-slot lock (`slot_key` partial unique index -> `409` shake + refresh), tear-off `TicketCard` confirmation with barcode, Upcoming/Completed/Cancelled tabs, `PipelineTracker` bottom sheet, pending-only cancel dialog. |
| **Admin Panel** | Role-guarded dashboard (`DISPATCH BOARD`) with tappable `FlipCounter` tiles, swipeable `SwipeDispatchCard` booking manager (`allowedNextStatuses` guard + accessible fallback buttons), `Rate card` service manager (`ON SHELF` / `OFF SHELF` toggle, soft delete confirm, Add/Edit bottom sheet). |
| **Backend API** | Layered FastAPI (`routers/` -> `services/` -> `db/`), `motor` async MongoDB + `ObjectId` references, `bcrypt` hashing, PyJWT auth, `Depends(require_admin)`, normalized `{detail, code}` errors, Swagger `/docs`, idempotent `seed.py`. |

### Optional Bonus Features
1. **Dark Mode (`Night shift`):** Persisted `Auto` / `Day shift` / `Night shift` switcher using `JobCardColors` `ThemeExtension` and Deep Teal-Slate surfaces.
2. **Gujarati + English (`en` / `gu`):** Full ARB translations (`app_en.arb`, `app_gu.arb`) with bundled `Noto Sans Gujarati` font fallback and localized notification copy.
3. **Offline Caching (`Hive`):** Caches catalog, categories, per-id service details (`cached_service_detail_<id>`), and read-only booking history from real API responses; displays an offline banner and disables mutating actions offline.
4. **Intelligent Search Suggestions:** 3-tier backend ranking (title prefix > word/substring > category, max 6) paired with top-5 saved recent searches.
5. **Notifications:** 30-second background poll (`WidgetsBindingObserver` pauses on app background and refreshes immediately on resume) firing localized `flutter_local_notifications` alerts on status changes. *(Local polling-based, not FCM.)*

---

## Screenshot Gallery

### Customer Flow (Day & Night Shift)
| Home (Day Shift) | Room View (Day Shift) | Home (Night Shift) | Booking Slots & 1.3x Scale (GU Night) |
|---|---|---|---|
| ![Home Day](./screenshots/08_home_day.png) | ![Room View](./screenshots/08_room_view_day.png) | ![Home Night](./screenshots/08_home_night.png) | ![Booking 1.3x](./screenshots/08_text_scale_booking_gu_night.png) |

| Service Detail (Day) | Booking Slots (Day) | Job Card Ticket (Day) | Job Card Ticket (Gujarati Night) |
|---|---|---|---|
| ![Service Detail](./screenshots/04_service_detail_day.png) | ![Slots Day](./screenshots/04_booking_slots_day.png) | ![Ticket Day](./screenshots/04_ticket_day.png) | ![Ticket GU](./screenshots/08_ticket_gu.png) |

| History (Day) | Tracker Sheet (Approved) | Profile Worker ID (Night) | Profile (Gujarati) |
|---|---|---|---|
| ![History](./screenshots/05_history_upcoming_day.png) | ![Tracker](./screenshots/05_tracker_approved_day.png) | ![Profile Night](./screenshots/06_profile_night.png) | ![Profile GU](./screenshots/06_profile_gu.png) |

### Admin Flow (Day & Night Shift)
| Dispatch Board (Day) | Swipe Mid-Drag (Night) | Rate Card (Night) | Dispatch Board (GU Night) |
|---|---|---|---|
| ![Admin Board](./screenshots/07_admin_board_day.png) | ![Swipe Night](./screenshots/07_swipe_mid_drag_night.png) | ![Rate Card](./screenshots/07_rate_card_night.png) | ![Admin Board GU](./screenshots/08_admin_board_gu_night.png) |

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

## Clean-Machine Setup (Windows PowerShell)

### Prerequisites
- **Python 3.12+** (tested on `3.12.10`)
- **MongoDB Community Server** running locally on `mongodb://localhost:27017`
- **Flutter SDK 3.x** (`flutter doctor` clean with Android toolchain & emulator)

### 1. Backend Setup & Seed

```powershell
git clone <your-repo-url>
cd booking\backend

py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Edit `.env` and set a strong `JWT_SECRET` for non-local use.

Seed the database (admin, 2 customers, 12 services, and 5 demo bookings across all statuses):

> **Development Warning:** `--reset` and `--demo` delete all bookings and non-demo customer accounts in the configured DB. Use plain `python seed.py` for an idempotent upsert without deleting existing bookings.

```powershell
python seed.py --demo
```

Start the FastAPI server (`0.0.0.0` exposes port `8000` to both Android emulator `10.0.2.2` and LAN devices):

```powershell
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Verify API health and interactive Swagger docs:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
- Health endpoint: http://localhost:8000/api/health

### 2. Frontend Setup & Run (Flutter)

```powershell
cd ..\frontend
flutter pub get
```

Run on an Android emulator (connects to host port `8000` via `10.0.2.2`):

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Run on a physical Android phone over Wi-Fi (replace `<YOUR-LAN-IP>` with your PC's IPv4 from `ipconfig`, e.g. `192.168.1.25`):

```powershell
flutter run --dart-define=API_BASE_URL=http://<YOUR-LAN-IP>:8000
```

Build a release APK:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

The release APK is generated at `frontend/build/app/outputs/flutter-apk/app-release.apk`. *(Assessment builds sign `release` using the debug keystore; see `DECISIONS.md`.)*

---

## Demo Credentials

| Role | Email | Password | Notes |
|---|---|---|---|
| **Admin** | `admin@serviflow.com` | `Admin@123` | Full Dispatch Board, Rate card, Bookings access |
| **Customer 1** | `user@serviflow.com` | `User@123` | Has 5 seeded bookings (`pending`, `approved`, `completed`, `rejected`, `cancelled`) |
| **Customer 2** | `user2@serviflow.com` | `User2@123` | Clean account for verifying taken/409 slots and booking flows |

---

## Running Tests

### Backend Tests (`pytest`)
Tests execute against a separate `serviflow_test` MongoDB database (dropped automatically after tests) and cover auth, RBAC (`403`), duplicate/concurrent race booking (`[201, 409]`), cancellation, status transitions, and soft delete:

```powershell
cd backend
.\.venv\Scripts\Activate.ps1
pytest -v
```

### Frontend Static Analysis & Tests (`flutter test`)

```powershell
cd frontend
flutter analyze
flutter test
```

---

## API Documentation & Postman

- **Interactive Swagger UI:** `http://localhost:8000/docs`
- **Exported OpenAPI Spec:** [`backend/docs/openapi.json`](./backend/docs/openapi.json)
- **Postman Collection v2.1:** [`backend/docs/ServiFlow.postman_collection.json`](./backend/docs/ServiFlow.postman_collection.json) (includes `Auth`, `Services`, `Bookings`, and `Admin` folders plus a post-response login script that auto-saves `token`)
- **Postman Environment:** [`backend/docs/ServiFlow.postman_environment.json`](./backend/docs/ServiFlow.postman_environment.json) (`baseUrl` = `http://localhost:8000`, `token`)

---

## Project Structure

```text
booking/
├─ backend/
│  ├─ app/
│  │  ├─ core/          # config.py, security.py (bcrypt + PyJWT), deps.py, errors.py
│  │  ├─ db/            # mongo.py, indexes.py (slot_key unique partial index)
│  │  ├─ routers/       # auth.py, services.py, bookings.py, admin.py
│  │  ├─ schemas/       # Pydantic v2 models
│  │  └─ services/      # Business logic (atomic booking, transitions, catalog)
│  ├─ docs/             # openapi.json, ServiFlow.postman_collection.json, environment
│  ├─ tests/            # pytest + httpx integration tests
│  ├─ seed.py           # Idempotent seeder (--reset / --demo)
│  ├─ requirements.txt
│  └─ .env.example
├─ frontend/
│  ├─ assets/google_fonts/   # Bundled TTFs + licenses/ (SIL OFL 1.1)
│  ├─ lib/
│  │  ├─ core/          # theme/, network/, storage/, router/, notifications/, l10n/, widgets/jobcard/
│  │  └─ features/      # auth/, services/, booking/, admin/, profile/
│  └─ test/             # Widget, router, l10n parity, swipe, and 1.3x scale tests
├─ docs/                # CODE_TOUR.md, RUBRIC_CHECK.md, DEMO_SCRIPT.md
├─ screenshots/         # Day shift & Night shift screenshots
├─ DECISIONS.md         # Architecture & design decision log
└─ README.md
```

---

## Known Limitations

- **Notifications are local polling-based (not FCM):** Status-change alerts run on a 30-second foreground timer plus immediate resume refresh and do not fire while the app process is terminated.
- **No refresh tokens / rate limiting:** Single 24-hour JWT access tokens without refresh rotation, server-side revocation, or endpoint throttling.
- **Fixed hourly schedule (`Asia/Kolkata`):** Slots run `09:00 AM`–`06:00 PM` per service without multi-technician concurrency or custom shop hours.
- **Catalog strings remain English:** All UI chrome, forms, dates, status chips, and notifications localize cleanly to Gujarati (`gu`), while database service titles/descriptions stay in English.
- **Offline mode is read-only:** Booking creation, cancellations, and admin edits require a live backend connection.

---

## Font Licenses

`Bricolage Grotesque`, `DM Mono`, and `Noto Sans Gujarati` font binaries are bundled offline under [`frontend/assets/google_fonts/`](./frontend/assets/google_fonts/) (`GoogleFonts.config.allowRuntimeFetching = false`) and licensed under the **SIL Open Font License 1.1** (`frontend/assets/google_fonts/licenses/`).
