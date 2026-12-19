# ServiFlow Code Tour & Interview Defense

This guide maps every core feature and UI component to exact source files and line numbers, explains how it works in plain English, and prepares short model answers for likely interview questions.

---

## 1. Duplicate-Slot Prevention & Concurrent Race Safety

- **Files:**
  - `backend/app/db/indexes.py:21-27` (`uq_bookings_active_slot_key`)
  - `backend/app/services/booking_service.py:132-158` (`create_booking`) and `185-199` (`cancel_my_booking`)
  - `backend/app/services/admin_service.py:121-137` (`update_booking_status`)
  - `backend/tests/test_api.py:214-233` (`test_duplicate_booking_and_concurrent_race`)

Every active booking (`pending` or `approved`) stores a deterministic `slot_key` formatted as `f"{service_id}|{booking_date}|{time_slot}"`. MongoDB maintains a unique partial index (`partialFilterExpression: {"slot_key": {"$type": "string"}}`) on `bookings.slot_key`, so inactive slots cannot collide once their `slot_key` is removed. When `create_booking` inserts a document and two concurrent requests target the same slot, the database raises `DuplicateKeyError`, which is caught and mapped to HTTP `409 Conflict` (`SLOT_ALREADY_BOOKED`). Cancelling, rejecting, or completing a booking uses `$unset: {"slot_key": ""}`, atomically freeing that slot for future customers without losing historical booking records.

- **Q1: Why didn't you just query `find_one` before `insert_one`?**  
  A check-then-insert pattern has a classic TOCTOU race window where two concurrent HTTP requests can both pass the `find_one` check and both insert. The partial unique index makes MongoDB itself the single atomic arbiter; our `asyncio.gather` race test proves one gets `201` and one gets `409`.
- **Q2: Why use a partial unique index instead of a compound unique index on `(service_id, booking_date, time_slot)`?**  
  A plain compound unique index would permanently block re-booking a slot after cancellation or rejection. Filtering on `slot_key: {$type: "string"}` enforces uniqueness only while a booking is `pending` or `approved` and ignores terminal rows where `slot_key` is unset.

---

## 2. Booking Status Transition Guard

- **Files:**
  - `backend/app/services/admin_service.py:15-21` (`ALLOWED_TRANSITIONS`) and `100-140` (`update_booking_status`)
  - `backend/app/services/booking_service.py:166-201` (`cancel_my_booking`)
  - `frontend/lib/features/admin/data/admin_repository.dart:14-20` (`allowedNextStatuses`)

Valid booking lifecycle transitions are encoded in a state table: `pending` may move to `approved` or `rejected` (or `cancelled` by the customer owner via `/cancel`); `approved` may move to `completed` or `rejected`; terminal states (`rejected`, `cancelled`, `completed`) allow zero further transitions. On update, the backend checks `ALLOWED_TRANSITIONS` and rejects invalid jumps (such as `pending -> completed`) with HTTP `400` (`INVALID_STATUS_TRANSITION`). It also executes `find_one_and_update` with a precondition `{"_id": booking_oid, "status": current_status}` so two concurrent admin updates cannot race past the transition check. On the frontend, `allowedNextStatuses` hides invalid buttons and disables disallowed swipe directions to match server rules.

- **Q1: If an admin taps Approve twice in quick succession, or two admins act together, what prevents double-mutation?**  
  The atomic `find_one_and_update` matches both `_id` and the expected `current_status`. The second request finds no matching document and returns `400`, while `SwipeDispatchCard` also locks `_inFlight = true` during requests.
- **Q2: Why allow cancelling only `pending` bookings on the customer side?**  
  Once `approved`, a technician is already committed to that slot, so the customer endpoint requires `status == "pending"` (returning `409 CANNOT_CANCEL_BOOKING` otherwise) and the UI replaces the Cancel button with a dashed hint banner.

---

## 3. Password Hashing

- **Files:**
  - `backend/app/core/security.py:11-18` (`hash_password`, `verify_password`)
  - `backend/app/services/auth_service.py:24, 42, 57`

User passwords are never stored in plain text and are hashed with `bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt())` before writing to MongoDB. During login, `verify_password` calls `bcrypt.checkpw` against `user["password_hash"]`, and failed lookups/mismatches always return a generic `401` (`INVALID_CREDENTIALS`) without leaking which field failed. Updating a password via `/api/auth/profile` re-hashes the new password using the same helper. Using `bcrypt` directly avoids `passlib`'s Python 3.13/3.14 `crypt` compatibility issues.

- **Q1: Why `bcrypt` directly instead of `passlib`?**  
  `passlib` depends on stdlib `crypt` (removed in Python 3.13) and throws attribute errors with newer `bcrypt>=4.1` wheels. Calling `bcrypt` directly gives identical salted adaptive hashing with zero compatibility patches.
- **Q2: Why is `password_hash` omitted cleanly from responses?**  
  `serialize_user` copies only safe profile fields (`id`, `name`, `email`, `phone`, `role`, `created_at`) into `UserOut`, ensuring hashes never leave the backend.

---

## 4. JWT Creation, Verification & Expiry

- **Files:**
  - `backend/app/core/security.py:20-39` (`create_access_token`, `decode_access_token`)
  - `backend/app/core/config.py:5-11` (`Settings`)

`create_access_token` signs an HS256 JWT via `PyJWT` containing `sub` (stringified Mongo `_id`), `role`, `iat` (UTC), and `exp` (`now + timedelta(minutes=jwt_expire_minutes)`), defaulting to 1440 minutes (24 hours) configured in `.env`. `decode_access_token` verifies both the HMAC signature and expiration timestamp. Expired signatures explicitly raise `AppError(401, "Token has expired", "TOKEN_EXPIRED")` while tampered or malformed tokens raise `401` (`INVALID_TOKEN`).

- **Q1: What happens when a user's token expires mid-session?**  
  The backend returns `401` with `TOKEN_EXPIRED`, the Dio interceptor clears `FlutterSecureStorage`, calls `forceLogoutLocally()`, clears cached session data, and `go_router` redirects cleanly to `/login`.
- **Q2: Why HS256 symmetric signing here instead of RS256?**  
  A single FastAPI monolith both issues and verifies tokens, so HS256 with a 256-bit `.env` secret is simple and fast; split microservices or third-party verifiers would switch to RS256/JWKS.

---

## 5. Role-Based Dependency Guards

- **Files:**
  - `backend/app/core/deps.py` (`parse_object_id`, `get_current_user`, `require_admin`)
  - `backend/app/routers/admin.py` (uses `Depends(require_admin)`)
  - `backend/tests/test_api.py` (`test_rbac_blocks_customer_from_admin_routes`)

Every protected endpoint injects `get_current_user` via FastAPI `Depends()`. It parses the Bearer header (`HTTPBearer(auto_error=False)` so missing headers hit our custom `AppError` handler consistently), validates the JWT `sub` is a valid `ObjectId`, and loads the live user record from MongoDB so deleted users are rejected immediately. Admin endpoints layer `Depends(require_admin)` on top, returning `403 FORBIDDEN` if `current_user["role"] != "admin"`. Services parse path IDs via shared `parse_object_id(raw_id, label)` for uniform `400 INVALID_ID` handling.

- **Q1: Why look up the user in MongoDB inside `get_current_user` instead of trusting claims alone?**  
  Checking the database catches deleted accounts or role changes immediately instead of waiting up to 24 hours for token expiry.
- **Q2: Isn't `go_router` already blocking `/admin` for customers?**  
  Client-side route guards are strictly UX; any caller can send `curl` or Postman requests directly to `/api/admin/*`, so server-side `Depends(require_admin)` is the actual security boundary.

---

## 6. Global Exception Handlers & `{detail, code}` Error Shape

- **Files:**
  - `backend/app/core/errors.py:8-58` (`AppError`, `register_exception_handlers`)
  - `frontend/lib/core/network/app_exception.dart` (`AppException.fromDio`)

All backend errors—custom `AppError`, FastAPI `RequestValidationError` (422), Starlette HTTP errors, Mongo `DuplicateKeyError` (409), and unexpected `Exception` (500)—are normalized in one place into `{ "detail": "...", "code": "..." }`. Pydantic validation failures flatten the nested location tuple into a readable field message (`"password: ..."`), while unhandled exceptions are logged via `logger.exception` and return a safe generic 500 without leaking stack traces. On Flutter, `AppException.fromDio` reads `detail` and `code` directly so every failure renders consistently in banners or snackbars.

- **Q1: Why include a machine-readable `code` alongside `detail`?**  
  UI text can be localized or tweaked without breaking programmatic checks (`SLOT_ALREADY_BOOKED`, `TOKEN_EXPIRED`, `UNAUTHORIZED`) in tests and client handlers.
- **Q2: Why catch generic `Exception` globally?**  
  In production/demo setups, unhandled tracebacks can expose database details or return non-JSON plain text that breaks client JSON parsing.

---

## 7. Soft Delete of Services

- **Files:**
  - `backend/app/services/admin_service.py:71-82` (`soft_delete_service`)
  - `backend/app/services/service_catalog_service.py:16, 37, 46, 81`
  - `backend/tests/test_api.py` (`test_admin_soft_delete_keeps_booking_history_intact`)

`DELETE /api/admin/services/{id}` sets `is_active = False` instead of calling `delete_one`. Public catalog queries (`list_services`, `list_categories`, `suggest_services`, `get_service_by_id`) and new booking creation strictly filter on `is_active: True`. Meanwhile `hydrate_bookings` looks up `service_id` without filtering on `is_active`, and the admin `Rate card` view lists all services with an `ON SHELF` / `OFF SHELF` toggle calling `PUT /api/admin/services/{id}`.

- **Q1: What happens to existing customer bookings if an admin removes a service?**  
  Past and active bookings continue rendering their original title, price, category, and image cleanly in booking history and admin dispatch views, while new customers cannot book it anymore.
- **Q2: Can an admin restore a soft-deleted service?**  
  Yes — toggling the switch back to `ON SHELF` sends `PUT /api/admin/services/{id}` with `{"is_active": true}`.

---

## 8. Fixed Slot List & IST Past-Slot Validation

- **Files:**
  - `backend/app/services/booking_service.py:13-46, 76-125` (`IST`, `TIME_SLOTS`, `_is_slot_in_past`, `get_slots_for_date`)
  - `frontend/lib/core/utils/formatters.dart` (`istNow`, `istToday`)

The platform uses a fixed 10-hour daily schedule (`09:00 AM` through `06:00 PM`, hourly). `GET /api/bookings/slots` always returns all 10 slots annotated with `taken` (from active bookings) and `is_past` computed in `ZoneInfo("Asia/Kolkata")` (`UTC+05:30`). `create_booking` re-validates both the slot label and IST past-time check on the server (`PAST_SLOT`, 400). On Flutter, `Formatters.istToday()` uses UTC + `5h30m` so date strips and client-side slot state match the backend regardless of emulator or server OS timezone.

- **Q1: Why send both `taken` and `is_past` for every slot instead of filtering them out on the backend?**  
  Returning the full list lets the UI render hatched `BOOKED` stamps on taken slots and greyed-out past chips rather than hiding them, making availability rules transparent to the user.
- **Q2: Why compute "today" using explicit IST offset rather than `DateTime.now()`?**  
  Emulators and cloud containers frequently default to UTC, which would shift midnight cutoffs by 5.5 hours and disagree with backend IST validation (`tdelta = +05:30`).

---

## 9. Dio Interceptor & 401 Auto-Logout

- **Files:**
  - `frontend/lib/core/network/dio_client.dart:11-66` (`dioProvider`, `unwrapDioError`)
  - `frontend/lib/features/auth/presentation/auth_provider.dart:15, 71-76` (`forceLogoutLocally`)

A single Riverpod-provided `Dio` instance attaches `Authorization: Bearer <token>` on every outgoing request from `SecureStorageService`. In `onError`, any `401` response outside `/api/auth/login` or `/api/auth/register` deletes the stored JWT, triggers `unauthorizedHandlerProvider` (`forceLogoutLocally()`), clears booking/seen-status caches in Hive, sets `authProvider` to `AsyncData(null)`, and wraps the rejection in an `AppException`.

- **Q1: Why skip the 401 logout handler on `/api/auth/login`?**  
  Wrong password on login legitimately returns `401 INVALID_CREDENTIALS`, where the user is already logged out and should simply see the inline error banner on the login screen rather than triggering a redirect loop.
- **Q2: Why clear local Hive booking caches on 401 and logout?**  
  It prevents sensitive booking history or stale `seen_booking_statuses` from one user leaking into UI or triggering false status-change notifications for the next user on the same device.

---

## 10. Router Redirect Rules

- **Files:**
  - `frontend/lib/core/router/app_router.dart:22-60` (`computeAuthRedirect`, `appRouterProvider`)

All navigation guards are centralized in a pure function `computeAuthRedirect({isLoading, user, location})` watched by `GoRouter`. While `authProvider` is still restoring on launch (`isLoading`), every non-splash route resolves to `/splash`. Once loaded, `null` users are sent to `/login` (unless already on `/login` or `/register`), admins are forced onto `/admin*`, and customers attempting `/admin*` or auth routes are redirected to `/home`. Note that `/booking-confirmed` also defines a route-level redirect sending direct/deep links lacking a `BookingModel` `extra` safely to `/bookings`.

- **Q1: Why extract `computeAuthRedirect` as a top-level pure function?**  
  Pure inputs (`isLoading`, `user`, `location`) make every auth and RBAC edge case trivial to unit-test in milliseconds without spinning up the full widget tree or backend.
- **Q2: How does role switching happen when logging out as customer and logging in as admin?**  
  `GoRouter` watches `authProvider`; as soon as `AuthNotifier` emits the new `AuthUser` or `null`, Riverpod rebuilds/re-evaluates redirect logic automatically.

---

## 11. Session Restore

- **Files:**
  - `frontend/lib/features/auth/presentation/auth_provider.dart:12-28` (`AuthNotifier.build`)
  - `frontend/lib/features/auth/presentation/splash_screen.dart`

On app start, `AuthNotifier.build()` reads the persisted JWT from `FlutterSecureStorage`. If missing or empty, it immediately resolves `null` (routing to `/login`); otherwise it validates the token by calling `GET /api/auth/me`. A valid response populates `AuthUser` and routes by role (`/home` or `/admin`); non-offline errors (such as `401`) clear the token and user session caches cleanly, while transient offline failures preserve the saved token and offline caches and route to `/login` until connectivity returns.

- **Q1: Why call `/api/auth/me` on startup instead of decoding JWT claims locally?**  
  Calling `/me` fetches fresh user profile fields (`name`, `phone`, `role`), confirms the account still exists, and guarantees expired or revoked tokens fail immediately rather than rendering stale screens first.

---

## 12. Secure Token Storage

- **Files:**
  - `frontend/lib/core/storage/secure_storage_service.dart:8-21`

The JWT access token is stored under key `serviflow_jwt_token` using `FlutterSecureStorage` configured with `AndroidOptions(encryptedSharedPreferences: true)`. On Android this leverages Keystore-backed AES encryption in EncryptedSharedPreferences rather than plaintext `SharedPreferences` or the unencrypted Hive cache box.

- **Q1: Why keep the JWT in `FlutterSecureStorage` while putting cached services and settings in Hive?**  
  Hive stores non-sensitive read-only UI caches and theme/locale preferences unencrypted for speed; bearer credentials require platform keystore protection (`EncryptedSharedPreferences` / Keychain).

---

## 13. Offline Cache & Fallbacks

- **Files:**
  - `frontend/lib/core/storage/local_cache_service.dart:10-115`
  - `frontend/lib/features/services/data/services_repository.dart:27-136`
  - `frontend/lib/features/booking/data/booking_repository.dart:63-82`

After every successful unfiltered `GET /api/services`, `GET /api/services/categories`, `GET /api/services/{id}`, and `GET /api/bookings/my`, raw JSON payloads are persisted into a Hive box (`serviflow_cache`) via safe `_readJson`/`_readMapList`/`_readStringList` helpers that recover to empty defaults if cached JSON is corrupted. When a `DioException` maps to `isOffline` (connection error or timeout), `ServicesRepository` decodes the cached catalog once and filters locally or looks up per-id detail cache (`cached_service_detail_<id>`), returning `CatalogResult(data, fromCache: true)`. Screens display an `OfflineBanner` ("Offline, showing saved data") and explicitly disable mutating actions (`Book now`, `Lock slot`, `Cancel booking`) while preserving read-only browsing.

- **Q1: Why restrict catalog caching to unfiltered responses plus individual opened details?**  
  Caching unfiltered services preserves the complete set for offline search/room filtering, while `saveServiceDetail(id, raw)` guarantees even items opened from search or older bookings load cleanly offline.

---

## 14. 30-Second Polling, Lifecycle Pause & Local Notifications

- **Files:**
  - `frontend/lib/features/booking/presentation/booking_provider.dart:23-155` (`MyBookingsNotifier`, `_BookingsLifecycleObserver`)
  - `frontend/lib/core/notifications/notification_service.dart:9-74` (`NotificationService`)

When an authenticated customer (not admin) is active, `MyBookingsNotifier` starts a 30-second `Timer.periodic` that calls `refreshSilently()` on `GET /api/bookings/my`. Each fresh response is diffed against `seen_booking_statuses` in Hive; whenever an existing booking ID changes status (`oldStatus != null && oldStatus != b.status`), `NotificationService` posts a local Android notification localized via `AppLocalizations.delegate.load(Locale(savedCode))` without needing a `BuildContext`. `_BookingsLifecycleObserver` (`WidgetsBindingObserver`) cancels the timer when the app enters `paused`, `detached`, or `hidden` states and immediately restarts polling plus triggers an immediate `refreshSilently()` on `resumed`.

- **Q1: Are these Firebase Cloud Messaging (FCM) push notifications?**  
  **No — explicitly local polling-based notifications.** When the app is foregrounded or resumed, it detects server changes every 30 seconds (or immediately on resume). Adding FCM later would deliver notifications even when the app process is completely terminated, without changing any status logic.
- **Q2: Why pause polling in `WidgetsBindingObserver`?**  
  Without pausing on background (`paused`/`detached`), periodic timers waste battery and network calls on a suspended app, and resuming immediately catches any admin updates made while backgrounded.

---

## 15. Debounced Search & Ranked Suggestions

- **Files:**
  - `frontend/lib/features/services/presentation/home_screen.dart:51-78, 198-270` (`_onSearchChanged`, overlay)
  - `backend/app/services/service_catalog_service.py:41-74` (`suggest_services`)

Typing in the search bar cancels any pending timer and schedules a 400 ms debounce (`Timer`), preventing a network request per keystroke while updating `setState` immediately for the Clear button. Suggestions come from `GET /api/services/suggestions?q=`, where the backend projects `{title, category, price}` across active services and scores them into 3 tiers: title prefix match (`rank 0`) > word prefix/substring match (`rank 1`) > category match (`rank 2`), sorted alphabetically and capped at 6. On Flutter, suggestions float in a `CompositedTransformFollower` overlay anchored to the search box (instead of pushing content down), displaying up to 5 saved recent searches when focused and empty.

- **Q1: Why rank suggestions in 3 tiers on the backend instead of client-side filtering?**  
  Prefix matches ("Split..." -> "Split AC Foam-Jet Servicing") surface exact intent first even as the service catalog scales beyond what the client currently holds in memory.

---

## 16. Localization (ARB + Gujarati Font Fallback)

- **Files:**
  - `frontend/lib/l10n/app_en.arb`, `frontend/lib/l10n/app_gu.arb`
  - `frontend/lib/core/theme/app_theme.dart:256-333` (`gujaratiFallback`, `AppTheme.mono`, `_applyFallback`)
  - `frontend/lib/features/profile/presentation/settings_provider.dart:19-31`
  - `frontend/test/l10n_completeness_test.dart`

All user-facing copy lives in `app_en.arb` and `app_gu.arb` (enforced equal key sets by `l10n_completeness_test.dart`), persisted via `LocaleNotifier` in Hive. Because `Bricolage Grotesque` and `DM Mono` have no Gujarati Unicode glyphs, `AppTheme` caches `GoogleFonts.notoSansGujarati` (400/500/600/700 bundled offline under `assets/google_fonts/` with `allowRuntimeFetching = false`) and mono fallback lists, raising line height (`>= 1.35`) when `locale == 'gu'` so Gujarati vowel signs and conjuncts never clip vertically. Booking status labels share one `localizedBookingStatus()` helper (`core/widgets/state_views.dart`).

- **Q1: Why bundle `.ttf` files in assets with `allowRuntimeFetching = false`?**  
  Runtime Google Fonts fetching fails offline or in restricted exam networks, falling back to generic Android system fonts and breaking typography across screenshots and offline demos.

---

## 17. Theme & `JobCardColors` Extension (Day & Night Shift)

- **Files:**
  - `frontend/lib/core/theme/app_theme.dart:4-170, 335-564` (`AppColors`, `JobCardColors`, `AppTheme`)
  - `frontend/lib/core/widgets/jobcard/work_lamp_background.dart`

Day shift uses a warm drafting-paper aesthetic (`#F5EFE4` paper, `#FFFBF2` cards, `#1B1F3B` ink, `#FF6B1A` safety orange), while Night shift applies Deep Teal-Slate surfaces (`#0C1416` background, `#142226` cards, `#192B30` raised surfaces, `#F1F7F7` paper-white ink, `#FF7A2E` orange with dark `#0C1416` foreground text). Custom semantic tokens (`hatchLine`, `dispatchHeaderBg`, `paperObjectStatusColor`, `verifiedGreen`, `stampRed`, `blueprintBlue`, `tapeYellow`) live in a typed `ThemeExtension<JobCardColors>` accessed via `context.jobColors`, keeping widgets free of hardcoded colors.

- **Q1: Why use `ThemeExtension` instead of overriding extra `ColorScheme` slots cleanly?**  
  Material `ColorScheme` has no dedicated slots for domain concepts like blueprint blue, tape yellow, hatch stripe contrast, or status-specific badge ink; `ThemeExtension` keeps them strongly typed and theme-animated via `lerp`.

---

## 18. Custom Painters & Gesture Widgets

1. **`TapeMeasureDateStrip`** (`frontend/lib/core/widgets/jobcard/tape_measure_date_strip.dart:9-286`)  
   Renders a 14-day yellow ruler with `_RulerBackdropPainter` (`CustomPainter` listening directly to `_scrollOffsetNotifier`) and `_visibleDateNotifier` driving the dynamic month/year header. Snaps to the nearest day on scroll end (`jumpTo` under reduced motion) and fires `HapticFeedback.selectionClick()` on date change without rebuilding the parent booking screen during scrubs.  
   - *Q1: Why pass `scrollOffset` as a `Listenable` (`super(repaint: scrollOffset)`) to `CustomPainter`?* Calling `setState` on every pixel of horizontal scroll would rebuild the entire booking form at 60–120 fps; `repaint: scrollOffset` redraws only the tick canvas layer.  
   - *Q2: How did you prevent 1.3x font scale overflow on the selected day circle?* The strip uses an `88px` track height with `FittedBox(fit: BoxFit.scaleDown)` inside each `48x50` day pill.

2. **`HatchedSlotChip`** (`frontend/lib/core/widgets/jobcard/hatched_slot_chip.dart:6-118`)  
   Displays each hourly slot in normal, selected (orange), past-muted, or taken states. Taken slots paint diagonal clipped stripes via `_HatchPainter`, strikethrough mono time text, disable taps (`onTap: null`), and overlay a rotated `BOOKED` `InkStamp`.  
   - *Q1: Why disable taken slots visually with hatches + strikethrough instead of hiding them?* Keeping taken slots visible reassures users that time slots are real shared inventory and reinforces duplicate-slot prevention.  
   - *Q2: How did you ensure hatches remain readable in Night shift?* Lifted `nightHatch` to `#426D79` (~3.3:1 contrast against `#0C1416`) alongside `#FB7185` (`nightRejected`) stamps.

3. **`TicketCard`** (`frontend/lib/core/widgets/jobcard/ticket_card.dart:17-265`)  
   Draws a tear-off job ticket using `_TicketBorderPainter` (circular side notches connected by a dashed perforation seam) and `_BarcodePainter` (deterministic bar-width bars hashed from `booking.id`), plus localized date/time and a thumping `InkStamp`.  
   - *Q1: How is the barcode generated without an external library?* `_BarcodePainter` seeds a deterministic bit pattern from `booking.id` code units so the same booking always produces an identical bar silhouette cleanly in 40 lines of Dart.  
   - *Q2: What happens if a user refreshes or lands on `/booking-confirmed` with no `BookingModel` extra?* The GoRouter route guard (`app_router.dart:95-96`) redirects cleanly to `/bookings` instead of crashing.

4. **`PipelineTracker`** (`frontend/lib/core/widgets/jobcard/pipeline_tracker.dart:24-398`)  
   Computes 4 live tracking nodes (`Requested`, `Dispatcher approved`, `Scheduled`, `Fixed`) in `computePipelineStages` using IST time comparisons (`_isBookingSlotFutureIst`), or renders a 2-node red stamped terminal pipe for `rejected`/`cancelled`. Uses custom painters (`_PipeSegmentPainter`, node checkmarks, pulsing ring animation respecting `disableAnimations`).  
   - *Q1: How is `Pro scheduled` distinguished from `Dispatcher approved` without a new backend status?* Client-side helper `_isBookingSlotFutureIst` compares the booking's `YYYY-MM-DD` + slot time against current IST wall time; if approved and still upcoming, `Pro scheduled` pulses as active.  
   - *Q2: Why explicitly pass an optional `nowUtc` parameter?* It lets unit tests inject deterministic timestamps right before and after a slot boundary.

5. **`FlipCounter`** (`frontend/lib/core/widgets/jobcard/flip_counter.dart:5-105`)  
   Split-flap counter tile displaying zero-padded counts (`04`, `02`, `09`) with a horizontal split hairline, `AnimatedSwitcher` numeric flip, and `FittedBox` scaling for 3-digit counts (`150`) and `1.3x` text scale.  
   - *Q1: Why wrap both digits and label in `FittedBox(fit: BoxFit.scaleDown)`?* Multi-digit counts (`150`) and longer Gujarati labels at `1.3x` system font scaling fit cleanly without horizontal clipping inside 3-column grids.  
   - *Q2: What happens when an admin taps a counter?* It sets `adminBookingFilterProvider` to that status and navigates directly to `/admin/bookings`.

6. **`SwipeDispatchCard`** (`frontend/lib/core/widgets/jobcard/swipe_dispatch_card.dart:9-231`)  
   Wraps admin booking cards in a horizontal drag gesture (`_triggerThreshold = 84.0`) revealing a green right band (`APPROVE` or `COMPLETE`) and red left band (`REJECT`) strictly filtered by `allowedNextStatuses`. Enforces an `_inFlight` lock against double-submission, springs back on sub-threshold drags or failed API calls, respects reduced motion, and always keeps full-size accessible fallback buttons visible.  
   - *Q1: Why not use Flutter's built-in `Dismissible`?* `Dismissible` wants to remove the widget from the tree immediately upon swipe completion; here cards must stay mounted while `PATCH` awaits, handle errors/spring-back cleanly, and remain inert in disallowed directions or terminal states.  
   - *Q2: Does dragging a card rebuild the whole list screen?* No — `_dragX` lives inside `_SwipeDispatchCardState` (`StatefulWidget`), verified in `stage8_fixes_test.dart` where parent `buildCount` stays `1`.

7. **`HouseRoomPicker`** (`frontend/lib/core/widgets/jobcard/house_room_picker.dart:21-726`)  
   Custom-painted 2.5D architectural roof/skylight/chimney (`_ArchitecturalRoofPainter`) over a 2x2 grid of tappable room tiles (`Kitchen`, `Bathroom`, `Living room`, `Bedroom`), each displaying a subtle interior wireframe painter (`_RoomSketchPainter`) and live `"N fixes"` count mapped client-side via `roomCategoryMap`.  
   - *Q1: Did room filtering require new backend endpoints?* No — `roomCategoryMap` (`services_provider.dart:10-21`) maps each room to existing seeded categories and filters the already-loaded service catalog in memory.  
   - *Q2: Does the custom house artwork remain accessible to screen readers?* Yes — the outer house exposes `"OR TAP THE ROOM"` and each room tile provides a semantic `Button` label `"Room, N fixes"` with `>= 48dp` height.

---

## 19. Weak Spots and How to Answer Honestly

1. **Notifications are local polling (not FCM):** Only fire when the customer app is open or resumed (every 30s or on resume). Production would add Firebase Cloud Messaging (`FCM`) + backend webhook triggers so closed/terminated devices receive pushes immediately.
2. **Release APK signing uses debug keys:** `frontend/android/app/build.gradle.kts:33` sets `signingConfig = signingConfigs.getByName("debug")` so assessors can build/install without private keystore secrets. Play Store deployment requires a dedicated upload keystore in CI/local secrets.
3. **No refresh tokens / token revocation list:** Tokens last 24 hours (`1440` min) with stateless logout (`POST /api/auth/logout` returns 200 and relies on client deletion + cache clearing). Production would pair short-lived 15-minute access tokens with rotating refresh tokens stored/revoked server-side.
4. **No API rate limiting or brute-force throttling:** Login/register/booking endpoints lack IP/user rate limits (`slowapi` or Redis token bucket).
5. **Single fixed working-hours grid:** All services share hourly slots (`09:00 AM–06:00 PM`) in `Asia/Kolkata` without technician capacity (multiple pros per category) or per-provider calendars.
6. **Backend catalog data stays English:** Chrome/UI labels, validations, statuses, dates, and notifications switch cleanly to Gujarati (`gu`), while seeded MongoDB `title`/`description`/`category` strings remain in English because there is no multi-locale CMS schema on `services`.
7. **Regex search over small catalog:** `list_services` and `suggest_services` run regex scans and Python-side scoring up to 200 active docs; large catalogs would add MongoDB Atlas Search or full-text indexed aggregation pipelines.
8. **Offline bookings are read-only:** Catalog and history can be viewed offline from Hive, while bookings/cancellations/admin mutations are intentionally blocked offline to uphold server-side atomic slot locks.
