---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Architecture

**Analysis Date:** 2026-12-19

## Pattern Overview

Two-tier monorepo:

- **Backend (`backend/app/`):** Layered FastAPI REST monolith (`routers/` → `services/` → `db/`) with Pydantic v2 schemas (`schemas/`) and shared cross-cutting concerns (`core/`).
- **Frontend (`frontend/lib/`):** Feature-first Flutter app using Riverpod (`presentation/` → providers → `data/` repositories → `Dio` / Hive `LocalCacheService`), declarative `go_router` navigation, and a shared "Job Card" design system (`core/theme/`, `core/widgets/jobcard/`).

## System Data Flow

```text
Flutter Screen / JobCard Widget
  -> Riverpod Provider / AsyncNotifier
    -> Repository (Auth / Services / Booking / Admin)
      -> Dio Client (JWT header + 401 handler -> AppException)
      -> Hive LocalCacheService (read-only offline fallback)
      -> FastAPI Router (Depends: get_db / get_current_user / require_admin)
        -> Service Layer (atomic slot_key lock, ALLOWED_TRANSITIONS, hydration)
          -> MongoDB (users, services, bookings)
```

## Entry Points

- **Backend API:** `backend/app/main.py` — lifespan creates indexes and closes Mongo client; registers CORS, normalized `{detail, code}` exception handlers, 4 routers (`auth`, `services`, `bookings`, `admin`), and `GET /api/health`.
- **Backend Seeder:** `backend/seed.py` — idempotent upsert (`--reset`, `--demo` flags).
- **Frontend App:** `frontend/lib/main.dart` — disables runtime font fetching, initializes Hive and `NotificationService`, mounts `ServiFlowApp` inside `UncontrolledProviderScope`, and activates `myBookingsProvider` polling.

## Key Architectural Mechanisms

### 1. Atomic Duplicate-Slot Lock & Bundle Booking

- Active bookings (`pending`, `approved`) set `slot_key = f"{service_id}|{booking_date}|{time_slot}"`.
- Partial unique index `uq_bookings_active_slot_key` (`{slot_key: {$type: "string"}}`) guarantees atomic double-booking prevention without multi-document transactions.
- Terminal transitions (`cancelled`, `rejected`, `completed`) `$unset` `slot_key` to free the slot.
- `POST /api/bookings/batch` inserts one independent ticket per service in `_insert_bookings_for_services` (`backend/app/services/booking_service.py`) and rolls back all inserted IDs on **any** exception (mapping `DuplicateKeyError` to `409 SLOT_ALREADY_BOOKED`).

### 2. Booking Status State Machine

- Server dictionary `ALLOWED_TRANSITIONS` (`backend/app/services/admin_service.py`): `pending -> approved|rejected`, `approved -> completed|rejected`, terminal states empty.
- Atomic precondition `find_one_and_update({"_id": oid, "status": current_status}, ...)` prevents concurrent admin races.
- Client mirror `allowedNextStatuses()` (`frontend/lib/features/admin/data/admin_repository.dart`) gates `SwipeDispatchCard` directions and fallback buttons.

### 3. Auth, RBAC & Safe Offline Restore

- Server: `get_current_user` fetches the live user doc from MongoDB; `require_admin` checks `role == "admin"` (`403 FORBIDDEN`).
- Client: `computeAuthRedirect()` (`frontend/lib/core/router/app_router.dart`) is a pure function enforcing `/splash`, `/login`, `/home`, `/admin*`, and `/booking-confirmed` safety redirects.
- Unified `_NavShell` in `app_router.dart` renders both customer (3 tabs) and admin (4 tabs) bottom navigation bars.
- `AuthNotifier.build()` (`frontend/lib/features/auth/presentation/auth_provider.dart`) clears token/session caches only on non-offline failures, preserving JWT and offline caches on transient network errors.

### 4. Normalized Error Contract

- `register_exception_handlers()` (`backend/app/core/errors.py`) maps `AppError`, `StarletteHTTPException`, `RequestValidationError`, `DuplicateKeyError`, and unhandled `Exception` (logged via `logger.exception`) into `{"detail": "...", "code": "..."}`.
- `AppException.fromDio()` (`frontend/lib/core/network/app_exception.dart`) parses `{detail, code}` and flags timeouts/connection failures with `isOffline = true`.

### 5. Offline Caching & Local Polling Notifications

- `ServicesRepository` caches unfiltered catalog, categories, and per-id service details (`cached_service_detail_<id>`). `BookingRepository` caches `GET /api/bookings/my`.
- `MyBookingsNotifier` polls every 30s while foregrounded, pauses via `WidgetsBindingObserver` on `paused`/`hidden`/`detached`, refreshes immediately on `resumed`, and diffs against Hive `seen_booking_statuses`.
- Logout and forced `401` logout clear `cached_bookings`, `seen_booking_statuses`, and `jobBagProvider`.

### 6. Job Card Design System & L10n

- `JobCardColors` `ThemeExtension` (`frontend/lib/core/theme/app_theme.dart`) defines Day shift (warm paper `#F5EFE4`, ink `#1B1F3B`, safety orange `#FF6B1A`) and Night shift (Deep Teal-Slate `#0C1416`/`#142226`/`#192B30`, lifted status colors).
- `AppTheme` caches `gujaratiFallback` and `_cachedMonoFallbacks` so `AppTheme.mono()` avoids repeated `GoogleFonts` lookups on every widget build.
- Shared `localizedBookingStatus()` (`frontend/lib/core/widgets/state_views.dart`) serves badges, history/admin cards, tracker sheet, and notifications.

## Backend API Surface

| Group | Routes |
|---|---|
| Health | `GET /api/health` |
| Auth (`routers/auth.py`) | `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`, `PUT /api/auth/profile` |
| Services (`routers/services.py`) | `GET /api/services`, `GET /api/services/categories`, `GET /api/services/suggestions`, `GET /api/services/{service_id}` |
| Bookings (`routers/bookings.py`) | `POST /api/bookings`, `POST /api/bookings/batch`, `GET /api/bookings/my`, `GET /api/bookings/slots`, `PATCH /api/bookings/{booking_id}/cancel` |
| Admin (`routers/admin.py`) | `GET/POST /api/admin/services`, `PUT/DELETE /api/admin/services/{service_id}`, `GET /api/admin/bookings`, `PATCH /api/admin/bookings/{booking_id}/status` |

<!-- refreshed: 2026-12-19 -->
