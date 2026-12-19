---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Technology Stack

**Analysis Date:** 2026-12-19

## Languages

**Primary:**

- Python `>=3.12` (tested on `3.12.10`) — FastAPI backend (`backend/app/`, `backend/seed.py`, `backend/tests/`)
- Dart `>=3.4.0 <4.0.0` — Flutter client (`frontend/lib/`, `frontend/test/`)

## Runtime & Environment

- **Backend:** ASGI via `uvicorn[standard]>=0.32.0`, async MongoDB driver (`motor>=3.6.0`), `tzdata>=2024.2` for `ZoneInfo("Asia/Kolkata")` on Windows
- **Frontend:** Flutter SDK 3.x (Android target configured in `frontend/android/`, Material 3)
- **Database:** MongoDB Community Server (local default `mongodb://localhost:27017`, DB name `serviflow`; tests use `serviflow_test`)

## Frameworks & Core Dependencies

### Backend (`backend/requirements.txt`)

| Package | Version | Purpose |
|---|---|---|
| `fastapi` | `>=0.115.0` | Async REST framework, DI (`Depends`), OpenAPI/Swagger |
| `uvicorn[standard]` | `>=0.32.0` | ASGI server |
| `motor` / `pymongo` | `>=3.6.0` / `>=4.9.0` | Async MongoDB driver & error types (`DuplicateKeyError`) |
| `pydantic[email]` / `pydantic-settings` | `>=2.9.0` / `>=2.6.0` | Request/response schemas, validators, `.env` settings |
| `PyJWT` | `>=2.9.0` | HS256 JWT signing/verification (`backend/app/core/security.py`) |
| `bcrypt` | `>=4.2.0` | Direct password hashing (no `passlib`) |
| `tzdata` | `>=2024.2` | IANA timezone DB for `Asia/Kolkata` |
| `pytest`, `pytest-asyncio`, `httpx` | `>=8.3.0`, `>=0.24.0`, `>=0.27.0` | Async integration test suite |

### Frontend (`frontend/pubspec.yaml`)

| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | `^2.6.1` | State management (`AsyncNotifier`, `Notifier`, `FutureProvider`, `StateProvider`) |
| `go_router` | `^14.6.2` | Declarative routing, `StatefulShellRoute.indexedStack`, role redirects |
| `dio` | `^5.7.0` | HTTP client with JWT + `401` auto-logout interceptors |
| `flutter_secure_storage` | `^9.2.2` | Android `EncryptedSharedPreferences` JWT storage |
| `hive_flutter` | `^1.1.0` | Offline JSON cache (`serviflow_cache` box) and settings persistence |
| `google_fonts` | `^6.2.1` | Typography with bundled offline TTFs (`allowRuntimeFetching = false`) |
| `cached_network_image` | `^3.4.1` | Service thumbnail/hero caching with icon fallback |
| `flutter_local_notifications` | `^18.0.1` | Local Android booking status-change alerts |
| `flutter_localizations` + `intl` | SDK / `any` | English (`en`) & Gujarati (`gu`) ARB l10n and date formatting |
| `flutter_lints` | `^5.0.0` | Dev static analysis rules |

## Configuration

- **Backend `.env` (`backend/.env.example`, loaded by `backend/app/core/config.py`):**
  - `MONGO_URI` (default `mongodb://localhost:27017`)
  - `DB_NAME` (default `serviflow`)
  - `JWT_SECRET` (default dev placeholder — must be overridden outside local dev)
  - `JWT_ALGORITHM` (default `HS256`)
  - `JWT_EXPIRE_MINUTES` (default `1440`)
- **Frontend compile-time config (`frontend/lib/core/config/app_config.dart`):**
  - `--dart-define=API_BASE_URL=...` (default `http://10.0.2.2:8000` for Android emulator)
- **Localization config:** `frontend/l10n.yaml`, source ARB files `frontend/lib/l10n/app_en.arb` and `frontend/lib/l10n/app_gu.arb`
- **Bundled fonts:** `frontend/assets/google_fonts/` (`Bricolage Grotesque`, `DM Mono`, `Noto Sans Gujarati`, SIL OFL 1.1 licenses)

## Build & Run Tooling

- Backend venv: `backend/.venv/` (Python 3.12)
- Test config: `backend/pytest.ini` (`asyncio_mode = auto`)
- Flutter lints: `frontend/analysis_options.yaml`
- API artifacts: `backend/docs/openapi.json`, `backend/docs/ServiFlow.postman_collection.json`, `backend/docs/ServiFlow.postman_environment.json`

<!-- refreshed: 2026-12-19 -->
