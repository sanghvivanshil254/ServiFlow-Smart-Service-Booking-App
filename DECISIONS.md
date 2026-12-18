# ServiFlow — Architecture & Design Decisions

## Backend Decisions (FastAPI + MongoDB)

- **Python 3.12+ virtual environment + `bcrypt` directly (instead of `passlib`):**  
  *Rejected:* `passlib[bcrypt]` breaks on Python 3.13/3.14 due to `crypt` removal and `bcrypt>=4.1` attribute changes.  
  *Choice:* Call `bcrypt.hashpw`/`checkpw` directly inside `backend/app/core/security.py` with clean UTF-8 encoding.

- **`PyJWT` for HS256 JWT tokens (instead of `python-jose`):**  
  *Rejected:* `python-jose` carries stale maintenance and extra cryptography dependencies on modern Python.  
  *Choice:* `PyJWT` encodes/decodes explicit `sub`, `role`, `iat`, and `exp` claims with dedicated `ExpiredSignatureError` vs `InvalidTokenError` handling (`401`).

- **`motor` async MongoDB driver + `tzdata` (instead of sync `pymongo` / local datetime):**  
  *Rejected:* Sync PyMongo blocks FastAPI's asyncio event loop; Windows often lacks IANA tzdata for `ZoneInfo("Asia/Kolkata")`.  
  *Choice:* `motor` keeps DB I/O non-blocking under concurrent requests, and `tzdata` ensures exact IST validation on Windows.

- **Atomic duplicate-slot lock via `slot_key` + partial unique index (instead of check-then-insert or Mongo transactions):**  
  *Rejected:* `find_one` + `insert_one` allows concurrent double-booking races; multi-document transactions require replica-set config unnecessary on standalone local MongoDB.  
  *Choice:* Set `slot_key = f"{service_id}|{booking_date}|{time_slot}"` only while status is `pending` or `approved`, `$unset` on terminal states, and enforce uniqueness via partial index `{slot_key: {$type: "string"}}`. `DuplicateKeyError` maps cleanly to `409 Conflict`.

- **Strict status state machine (`ALLOWED_TRANSITIONS`) + atomic precondition update:**  
  *Rejected:* Arbitrary status string assignment (`status = payload.status`), which lets bookings jump backward or skip review (`pending -> completed`).  
  *Choice:* Server transition dictionary guards `pending -> approved|rejected`, `approved -> completed|rejected`, terminal locks, plus atomic `find_one_and_update` matching current status.

- **Soft delete for services (`is_active = False` instead of `delete_one`):**  
  *Rejected:* Hard-deleting a service breaks historical customer booking views and admin receipts referencing its `service_id`.  
  *Choice:* `DELETE /api/admin/services/{id}` sets `is_active = False` and hides items from customer catalog endpoints while keeping `hydrate_bookings` working.

- **Fixed normalized `{detail, code}` JSON error shape (instead of raw FastAPI defaults):**  
  *Rejected:* Default FastAPI emits strings, nested Pydantic lists, or plain-text 500s depending on the failure.  
  *Choice:* Global exception handlers normalize every error (`AppError`, `422`, `HTTPException`, `409 DuplicateKeyError`, `500`) into `{"detail": "...", "code": "..."}`.

---

## Frontend Decisions (Flutter + Job Card Design System)

- **`flutter_riverpod` + `AsyncNotifier` (instead of `Provider` + `ChangeNotifier` or BLoC):**  
  *Rejected:* `ChangeNotifier` invites mutable widget coupling and boilerplate; BLoC adds heavy event/state class ceremony for 48-hour delivery.  
  *Choice:* Riverpod manages async loading/error/data states cleanly without `BuildContext` and makes dependency overrides trivial in widget/unit tests.

- **`go_router` with centralized pure `computeAuthRedirect` (instead of imperative `Navigator.push` auth checks):**  
  *Rejected:* Imperative route pushes scatter auth and role checks across multiple widgets.  
  *Choice:* Single pure `computeAuthRedirect` function handles `/splash` restore, unauthenticated `/login`, customer `/home`, and `/admin*` RBAC protection, plus `/booking-confirmed` safety fallback.

- **`dio` + JWT/401 interceptor + `FlutterSecureStorage` (instead of `http` + `SharedPreferences`):**  
  *Rejected:* Raw `http` lacks request/error interceptors; `SharedPreferences` stores JWT tokens in plain XML.  
  *Choice:* Single `Dio` instance attaches Bearer headers automatically, triggers session + cache cleanup on `401`, and persists tokens in Android `EncryptedSharedPreferences`.

- **Hive offline cache + per-id detail caching (instead of SQLite/Drift or caching filtered searches):**  
  *Rejected:* Relational ORM codegen adds build complexity for 3 lightweight JSON caches; caching unfiltered catalog alone misses opened items from search/history.  
  *Choice:* `LocalCacheService` stores real API JSON for catalog, categories, per-id service details (`cached_service_detail_<id>`), read-only history, recent searches, theme, and locale, disabling booking mutations offline.

- **Bundled Google Fonts (`Bricolage Grotesque`, `DM Mono`, `Noto Sans Gujarati`) + `allowRuntimeFetching = false`:**  
  *Rejected:* Runtime font fetching fails offline or behind restricted networks and causes Gujarati glyph fallback mismatches against Bricolage/DM Mono.  
  *Choice:* TTF weights (400/500/600/700) + SIL OFL licenses live in `frontend/assets/google_fonts/`, ensuring identical rendering online and in airplane mode, with explicit Gujarati `fontFamilyFallback` and `1.35x` line-height adjustments.

- **Why the "Job Card" design system (Day shift & Deep Teal-Slate Night shift):**  
  *Rejected:* Generic SaaS teal-white templates look indistinguishable from standard boilerplate CRUD apps and initially cool-navy dark mode looked flat.  
  *Choice:* Field-service ticket aesthetics—drafting paper (`#F5EFE4`), ink outlines (`#1B1F3B`), safety orange (`#FF6B1A`), perforated tickets with deterministic barcodes, yellow tape-measure date ruler, hatched `BOOKED` stamps, and split-flap admin counters—match doorstep home-repair workflows directly. Night shift uses Deep Teal-Slate (`#0C1416` / `#142226` / `#192B30`) with `ThemeExtension<JobCardColors>`, keeping high contrast (`>= 4.5:1`) and lifted hatch/status accents.

- **Local 30-second polling notifications + `WidgetsBindingObserver` (instead of Firebase FCM):**  
  *Rejected:* Setting up Firebase projects, `google-services.json`, and FCM credentials breaks self-contained clean-machine evaluation without external Google Cloud accounts.  
  *Choice:* `MyBookingsNotifier` diffs `GET /api/bookings/my` against persisted Hive statuses while foregrounded, pauses polling on app pause/detach, resumes with an immediate refresh, and localizes Android notifications from Hive's saved locale (`en`/`gu`).

- **Android release APK signed with debug key:**  
  *Rejected:* Checking a private release keystore or keystore passwords into git violates repository hygiene rules.  
  *Choice:* `buildTypes.release` in `android/app/build.gradle.kts` signs with the Android debug key for reproducible self-contained assessment builds (`app-release.apk`); production Play Store builds supply a release keystore via local CI credentials.
