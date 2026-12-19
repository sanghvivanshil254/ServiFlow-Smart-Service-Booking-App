---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Coding Conventions

**Analysis Date:** 2026-12-19

## General Principles

- Keep the smallest complete change: no speculative abstractions, unused wrappers, or dead aliases.
- Preserve strict layer boundaries: FastAPI routers delegate to `services/`; Flutter widgets call Riverpod providers, never `Dio` directly.
- Never bypass validation at trust boundaries, error handling, RBAC, accessibility (`>=48dp` targets, `Semantics`), or localization.

## Backend Conventions (`backend/app/`)

- **Input validation in schemas:**
  - Use reusable `Annotated` validators (`NameStr`, `PhoneStr`, `PasswordStr`, `OptionalPasswordStr` in `app/schemas/auth.py`; `StrippedStr` in `app/schemas/services.py`) so whitespace stripping runs *before* `min_length` checks.
  - Derive allowed status sets from schema literals (`VALID_BOOKING_STATUSES = set(get_args(BookingStatus))`) rather than duplicating string lists.
- **MongoDB access:**
  - Parse path/input IDs via `parse_object_id(raw_id, label)` (`app/core/deps.py`) for uniform `400 INVALID_ID`.
  - Reuse `current_user["_id"]` directly from `get_current_user` instead of re-parsing `ObjectId(current_user["id"])`.
  - Add projections on list/ranking queries when full documents aren't needed (e.g., `suggest_services` projects `{title, category, price}`; email check projects `{_id: 1}`).
  - Wrap multi-document inserts in `try/except Exception` to roll back inserted IDs before mapping `DuplicateKeyError` to `409`.
- **Error handling:**
  - Raise `AppError(status_code, detail, code)` for all domain errors.
  - Never return raw stack traces; log unexpected 500s with `logger.exception` in `app/core/errors.py`.
- **Timezones:** All date/slot comparisons use `ZoneInfo("Asia/Kolkata")`; stored timestamps use UTC (`datetime.now(timezone.utc)`).

## Frontend Conventions (`frontend/lib/`)

- **State & networking:**
  - Use `flutter_riverpod` (`AsyncNotifier`, `Notifier`, `FutureProvider`, `StateProvider`).
  - Wrap all `Dio` calls in repository methods that catch and rethrow `unwrapDioError(e)`.
  - Return `CatalogResult<T>(data, fromCache: ...)` for endpoints with offline fallback.
- **Local storage:**
  - JWTs go exclusively in `SecureStorageService` (`EncryptedSharedPreferences`).
  - Non-sensitive caches/settings go in `LocalCacheService` (Hive) via `_readJson`/`_readMapList`/`_readStringList` so corrupted JSON degrades safely to empty defaults.
- **Theming & typography:**
  - Access semantic colors through `context.jobColors` (`JobCardColors`) instead of hardcoded light/dark hexes.
  - Use `AppTheme.mono(context, ...)` for codes, timestamps, prices, and mono badges (uses cached Gujarati & grotesque fallbacks).
  - Respect `MediaQuery.maybeDisableAnimationsOf(context)` in every animation/haptic component.
- **Localization & status labels:**
  - Every user-facing string belongs in both `app_en.arb` and `app_gu.arb` (key parity enforced by test).
  - Format booking status labels exclusively via `localizedBookingStatus(status, l10n)` (`core/widgets/state_views.dart`).
- **UI states & reuse:**
  - Use `PaperSkeleton` for loading, `ToolboxEmptyState` for empty states, `ErrorStateView` for retryable failures, and `OfflineBanner` for cached offline mode directly (no thin wrapper widgets).
  - Keep custom painter repaint listeners scoped (`ValueNotifier` / `Listenable`) so gestures do not rebuild parent screens.
- **Lints:** `package:flutter_lints/flutter.yaml` via `frontend/analysis_options.yaml` (`flutter analyze` must report 0 issues).

<!-- refreshed: 2026-12-19 -->
