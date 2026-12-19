---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Testing Strategy

**Analysis Date:** 2026-12-19

## Test Suites & Commands

### Backend (`backend/tests/test_api.py` — 8 passing tests)

```powershell
cd backend
.\.venv\Scripts\pytest.exe -v
```

- Framework: `pytest` + `pytest-asyncio` (`asyncio_mode = auto` in `backend/pytest.ini`) + `httpx.AsyncClient` with `ASGITransport(app=app)`.
- Isolation: Forces `DB_NAME=serviflow_test`, drops/recreates collections and indexes per test via `client` fixture, drops `serviflow_test` on teardown.
- Requires a local MongoDB instance on `mongodb://localhost:27017`.
- Coverage:
  1. `test_auth_flow_validation_profile_and_logout` — `401` unauth, register, `409` dup email, bad login, profile update, logout.
  2. `test_services_search_categories_and_suggestions` — categories, combined search+category filter, ranked suggestions.
  3. `test_rbac_blocks_customer_from_admin_routes` — `403 FORBIDDEN` on admin GET/POST.
  4. `test_duplicate_booking_and_concurrent_race` — `400 PAST_SLOT`, concurrent `asyncio.gather` returning `[201, 409]`, sequential `409`, `/slots` marking taken.
  5. `test_cancel_rules_and_admin_status_transitions` — `403` non-owner cancel, pending cancel frees slot, `400 INVALID_STATUS_TRANSITION`, approved cancel `409`, terminal lock.
  6. `test_admin_soft_delete_keeps_booking_history_intact` — soft-delete hides from catalog & blocks new bookings while preserving history hydration.
  7. `test_multi_service_bundle_booking_and_slot_locks` — `/batch` multi-ticket creation, combined slot lookup, rollback on conflict, single-ticket cancel isolation.
  8. `test_validation_rejects_whitespace_service_and_bad_object_id` — `422` whitespace-only service title, `400 INVALID_ID`.

### Frontend (`frontend/test/` — 12 files, 48 passing tests)

```powershell
cd frontend
flutter analyze
flutter test
```

- Framework: `flutter_test` with Riverpod `ProviderScope` / `ProviderContainer` overrides and in-memory fake repositories/storage/cache.
- Note: Set `GoogleFonts.config.allowRuntimeFetching = false` in `setUpAll` (offline bundled font parity).
- Test files:
  - `admin_stage7_test.dart` — `SwipeDispatchCard` direction/threshold/in-flight guards, failed PATCH rollback, `FlipCounter` scaling (`0..150` EN/GU `1.3x`), `AdminServicesScreen` optimistic toggle rollback & form validation.
  - `app_tour_test.dart` — spotlight tour overlay navigation, Home & Admin tours in EN/GU at `1.3x`.
  - `auth_screens_test.dart` — `SplashScreen`, `LoginScreen`, `RegisterScreen` (GU validation), `StampedErrorStrip`.
  - `booking_flow_test.dart` — `SlotGrid` grouping, `TapeMeasureDateStrip` GU labels, date change clearing slot, `409` handling, `/booking-confirmed` guard, bundle booking (`TicketCard` x2).
  - `booking_history_test.dart` — tabs, `PipelineTracker` sheet for all 5 statuses, IST scheduled node boundary math, offline cancel disabled.
  - `home_screen_test.dart` — `filterServicesForRoom`, room switching, immediate clear icon, multi-service Job Bag across rooms/categories.
  - `jobcard_widgets_test.dart` — `HatchedSlotChip`, `InkStamp`, `TicketCard`, `PipelineTracker`, `FlipCounter`, `SwipeDispatchCard`, `HouseRoomPicker`, Night shift palette tokens.
  - `l10n_completeness_test.dart` — exact key parity between `app_en.arb` and `app_gu.arb`.
  - `profile_screen_test.dart` — Worker ID card, password validation, save, GU switch.
  - `router_and_booking_test.dart` — pure `computeAuthRedirect` role isolation, `SlotGrid`, pending-only cancel, `AdminBookingCard` transition actions.
  - `stage8_fixes_test.dart` — cross-user cache clear on logout/401, polling pause/resume lifecycle, reduced motion, profile user-switch controller re-seed, per-id detail offline cache, non-rebuilding gestures, EN/GU admin nav, `1.3x` overflow check across all 8 screens in EN/GU & Day/Night, GU ticket dates, localized notifications, corrupted-JSON cache recovery & offline token retention.
  - `validators_test.dart` — email, password, phone, positiveNumber, positiveInt.

## Coverage Gaps

- No automated tests for `backend/seed.py`, `GET /api/health`, or non-`DuplicateKeyError` batch rollback path.
- No integration test driving real Android emulator + live FastAPI end-to-end.
- No code coverage report/threshold configured in CI.

<!-- refreshed: 2026-12-19 -->
