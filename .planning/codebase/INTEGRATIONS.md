---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# External Integrations

**Analysis Date:** 2026-12-19

## Databases

- **MongoDB** (via `motor.motor_asyncio.AsyncIOMotorClient` in `backend/app/db/mongo.py`)
  - Singleton client lazily created per process, closed on FastAPI lifespan shutdown.
  - Collections: `users`, `services`, `bookings` (using `ObjectId` references).
  - Indexes created idempotently at startup via `ensure_indexes()` in `backend/app/db/indexes.py`:
    - `users`: `uq_users_email` (unique)
    - `services`: `idx_services_category`, `idx_services_title`, `idx_services_active`
    - `bookings`: `idx_bookings_user_created`, `idx_bookings_status`, `idx_bookings_service_date`, `uq_bookings_active_slot_key` (unique partial index on `{slot_key: {$type: "string"}}`)

## Authentication & Security Providers

- **Self-hosted JWT + bcrypt** (`backend/app/core/security.py`, `backend/app/core/deps.py`)
  - Passwords hashed/verified directly via `bcrypt`.
  - HS256 bearer tokens issued and verified via `PyJWT` (`sub`, `role`, `iat`, `exp`).
  - No external OAuth/OIDC provider (no Google/Firebase Auth).
- **On-device secure storage** (`frontend/lib/core/storage/secure_storage_service.dart`)
  - `FlutterSecureStorage` with `AndroidOptions(encryptedSharedPreferences: true)` under key `serviflow_jwt_token`.

## Network & Media

- **ServiFlow REST API** (`frontend/lib/core/network/dio_client.dart`)
  - Base URL via `AppConfig.apiBaseUrl` (`--dart-define=API_BASE_URL`, default `http://10.0.2.2:8000`).
  - Timeouts: 10s connect, 15s receive.
  - Interceptors: attaches `Authorization: Bearer <token>`, triggers `unauthorizedHandlerProvider` on non-login/register `401`, wraps failures into `AppException`.
- **Unsplash image URLs** (seeded in `backend/seed.py`)
  - Loaded via `cached_network_image` in `JobTag`, `ServiceDetailScreen`, and `BookingHistoryCard`, with local category icon fallback on error or offline.

## Notifications

- **Local Android notifications only** (`frontend/lib/core/notifications/notification_service.dart`)
  - Uses `flutter_local_notifications` channel `serviflow_booking_status`.
  - Triggered by 30-second foreground polling and app-resume refresh in `MyBookingsNotifier` (`frontend/lib/features/booking/presentation/booking_provider.dart`).
  - Localized from Hive's saved locale (`en` / `gu`).
  - **No Firebase Cloud Messaging (FCM)** or APNs push integration.

## Local Persistence

- **Hive box `serviflow_cache`** (`frontend/lib/core/storage/local_cache_service.dart`)
  - Keys: `cached_services`, `cached_categories`, `cached_service_detail_<id>`, `cached_bookings`, `theme_mode`, `locale_code`, `recent_searches`, `seen_booking_statuses`, `tour_seen_<role>`.
  - Read helpers (`_readJson`, `_readMapList`, `_readStringList`) recover safely from corrupted JSON.

## Webhooks / Third-Party APIs / CI

- None configured (no Stripe/payment gateway, email/SMS provider, Sentry/analytics, or cloud FCM).

<!-- refreshed: 2026-12-19 -->
