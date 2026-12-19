---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Codebase Structure

**Analysis Date:** 2026-12-19

## Top-Level Layout

```text
booking/
├── backend/                # FastAPI + MongoDB API server
├── frontend/               # Flutter mobile app (Android)
├── docs/                   # Hand-written guides (CODE_TOUR.md, DEMO_SCRIPT.md, RUBRIC_CHECK.md)
├── screenshots/            # Day/Night/Gujarati emulator captures
├── .planning/codebase/     # GSD codebase map (this directory)
├── DECISIONS.md            # Architecture & design decision log
└── README.md               # Primary setup, demo credentials, and feature overview
```

## Backend Structure (`backend/`)

```text
backend/
├── app/
│   ├── main.py             # FastAPI app, lifespan, CORS, routers, /api/health
│   ├── core/
│   │   ├── config.py       # Pydantic Settings (.env)
│   │   ├── deps.py         # get_db, parse_object_id, get_current_user, require_admin
│   │   ├── errors.py       # AppError + global {detail, code} exception handlers
│   │   └── security.py     # bcrypt hashing & PyJWT encode/decode
│   ├── db/
│   │   ├── mongo.py        # AsyncIOMotorClient singleton
│   │   └── indexes.py      # ensure_indexes() incl. uq_bookings_active_slot_key
│   ├── routers/            # Thin HTTP handlers: auth, services, bookings, admin
│   ├── schemas/            # Pydantic v2 models & validators: auth, services, bookings
│   └── services/           # Business logic: auth_service, service_catalog_service,
│                           # booking_service, admin_service, serializers
├── docs/                   # openapi.json, Postman collection & environment
├── tests/test_api.py       # 8 async httpx integration tests against serviflow_test
├── seed.py                 # Idempotent DB seeder (--reset / --demo)
├── pytest.ini
├── requirements.txt
└── .env.example
```

## Frontend Structure (`frontend/`)

```text
frontend/
├── assets/google_fonts/    # Bundled Bricolage Grotesque, DM Mono, Noto Sans Gujarati + OFL licenses
├── lib/
│   ├── main.dart           # Entry point, Hive/notification init, ServiFlowApp
│   ├── core/
│   │   ├── config/app_config.dart
│   │   ├── network/        # app_exception.dart, dio_client.dart
│   │   ├── notifications/notification_service.dart
│   │   ├── router/app_router.dart          # computeAuthRedirect, GoRouter, _NavShell
│   │   ├── storage/        # local_cache_service.dart (Hive), secure_storage_service.dart
│   │   ├── theme/app_theme.dart            # AppColors, JobCardColors, AppTheme
│   │   ├── utils/          # formatters.dart (IST/rupee/duration/dates), validators.dart
│   │   └── widgets/
│   │       ├── state_views.dart            # localizedBookingStatus, OfflineBanner, ErrorStateView, categoryIcon
│   │       └── jobcard/    # 16 custom Job Card UI widgets & painters
│   ├── features/
│   │   ├── auth/           # data/ (models, repo) + presentation/ (provider, login, register, splash, shell)
│   │   ├── services/       # data/ (models, repo) + presentation/ (provider, home_screen, service_detail_screen)
│   │   ├── booking/        # data/ (models, repo) + presentation/ (booking/job_bag providers, screens, widgets)
│   │   ├── admin/          # data/ (admin_repository) + presentation/ (providers, dashboard, services, bookings)
│   │   └── profile/        # presentation/ (profile_screen, settings_provider)
│   └── l10n/               # app_en.arb, app_gu.arb + generated app_localizations*.dart
└── test/                   # 12 unit/widget test files (48 passing tests)
```

## Key File Locations

| Concern | Path |
|---|---|
| Slot lock & batch rollback | `backend/app/services/booking_service.py` |
| Admin transitions & soft delete | `backend/app/services/admin_service.py` |
| Shared ObjectId validation | `backend/app/core/deps.py` (`parse_object_id`) |
| Shared auth field validators | `backend/app/schemas/auth.py` (`NameStr`, `PhoneStr`, `PasswordStr`, `OptionalPasswordStr`) |
| Service string stripping | `backend/app/schemas/services.py` (`StrippedStr`) |
| Route guards & nav shell | `frontend/lib/core/router/app_router.dart` |
| Theme tokens & cached font fallbacks | `frontend/lib/core/theme/app_theme.dart` |
| Safe JSON Hive cache | `frontend/lib/core/storage/local_cache_service.dart` |
| Shared status label & state widgets | `frontend/lib/core/widgets/state_views.dart` |
| Multi-service bundle bag | `frontend/lib/features/booking/presentation/job_bag_provider.dart` |
| Interactive room picker | `frontend/lib/core/widgets/jobcard/house_room_picker.dart` |
| Spotlight app tour | `frontend/lib/core/widgets/jobcard/app_tour_overlay.dart` |

## Naming Conventions

- **Backend:** `snake_case.py` modules, `*_service.py` business logic, `*Request` / `*Out` / `*Response` Pydantic schemas, uppercase `ERROR_CODES`, `idx_*` / `uq_*` index names.
- **Frontend:** `snake_case.dart` files, `PascalCase` widgets/models, `*Provider` / `*Notifier` / `*Repository` suffixes, feature folders split into `data/` and `presentation/`, private widgets prefixed with `_`.

<!-- refreshed: 2026-12-19 -->
