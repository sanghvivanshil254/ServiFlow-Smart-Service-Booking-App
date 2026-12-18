# ServiFlow — Architecture & Design Decisions

## Phase 1 & 2 (Setup & Backend)
- **Python 3.12 venv + `bcrypt` directly:** Avoided `passlib` due to Python 3.13/3.14 `crypt` removal and `bcrypt>=4.1` incompatibility; hashing uses `bcrypt.hashpw`/`checkpw` directly.
- **`PyJWT` for tokens:** Lightweight HS256 JWT signing/verification with explicit `exp` and `sub`/`role` claims.
- **`motor` async MongoDB driver + `tzdata`:** Async I/O with FastAPI; `tzdata` ensures `ZoneInfo("Asia/Kolkata")` works on Windows without an OS tzdb.
- **`slot_key` + partial unique index:** `slot_key = f"{service_id}|{booking_date}|{time_slot}"` is set only for `pending`/`approved` bookings and `$unset` on terminal statuses (`cancelled`/`rejected`/`completed`). Partial unique index `{slot_key: {$type: "string"}}` prevents concurrent double-booking races atomically at the DB level.
- **Soft delete for services:** `DELETE /api/admin/services/{id}` sets `is_active = False` so historical bookings always resolve service details.
- **Consistent error shape:** Global exception handlers normalize HTTP, validation, and DB duplicate errors into `{"detail": "...", "code": "..."}`.

## Phase 3–8 (Flutter Frontend)
- **Feature-first + Riverpod + GoRouter:** Widgets stay UI-only (`widget -> provider -> repository -> Dio`); `computeAuthRedirect` centralizes auth and customer/admin role guards.
- **Secure token + Hive offline cache:** JWT lives in `flutter_secure_storage`; Hive caches only real API responses for catalog/categories/read-only history while disabling booking mutations offline.
- **Material 3 Light/Dark + EN/GU ARB l10n:** Unified Deep Teal (`#0F766E`) / Warm Amber (`#F59E0B`) theme with persisted `ThemeMode` and `Locale` (`en`/`gu`).
- **Local polling notifications:** 30-second periodic poll compares booking statuses against locally persisted last-seen statuses and fires `flutter_local_notifications` without requiring Firebase setup (trade-off: delivers while app is alive, not when terminated; timer pauses on app pause/detach and refreshes on resume).
- **Android release signing:** `buildTypes.release` in `android/app/build.gradle.kts` currently signs with the `debug` key because this is an assessment build rather than a Play Store distribution; production deployment would supply a dedicated upload keystore via Gradle `signingConfigs`.
