---
last_mapped_commit: 2a3f4bcb0d4e644e9a847e14c81dad6dfc2f2e8c
last_mapped_at: 2026-12-19
---
# Concerns, Tech Debt & Risks

**Analysis Date:** 2026-12-19

## Security & Auth Risks

- **Default JWT secret fallback:** `backend/app/core/config.py` defaults `jwt_secret` to `"dev-secret-change-me"`. Production deployments must override `JWT_SECRET` in `.env` with a strong random value.
- **Permissive CORS:** `backend/app/main.py` configures `allow_origins=["*"]` with `allow_credentials=True` — acceptable for local emulator/LAN dev, must be restricted to explicit origins in production.
- **No refresh tokens / revocation / rate limiting:** Single 24-hour (`1440` min) HS256 JWT; `POST /api/auth/logout` is stateless; auth and booking routes have no throttling (`slowapi` / Redis).
- **Android release signing:** `frontend/android/app/build.gradle.kts` signs release builds with the debug keystore (intentional for self-contained assessment builds; documented in `DECISIONS.md`).

## Functional Limitations

- **Notifications are local polling only (not FCM):** Status-change alerts fire only while the app is foregrounded (30s poll) or resumed — not when the app process is terminated.
- **Offline mode behavior:** Read-only offline browsing works for catalog, per-id details, and booking history. On cold start *completely offline* with a saved token, `AuthNotifier.build()` now preserves the token and cached bookings (fixed from wiping them), though it still returns `null` to `/login` until connectivity returns.
- **Single fixed schedule:** Hourly slots `09:00 AM`–`06:00 PM` in `Asia/Kolkata` shared per service; no multi-technician capacity or custom shop hours.
- **English-only catalog data:** UI chrome, validations, dates, statuses, and notifications localize to Gujarati (`gu`), while MongoDB service titles/descriptions/categories remain English.

## Scalability & Performance Debt

- **Regex catalog search & in-memory suggestion ranking:** `backend/app/services/service_catalog_service.py` uses case-insensitive regex scans (`$regex`, unindexed for leading/substring matches) and Python ranking over up to `200` active services (`suggest_services` now projects only `{title, category, price}`). Large catalogs should migrate to MongoDB Atlas Search or text-indexed aggregation.
- **Unpaginated admin/history lists:** `list_all_services` (limit 200), `list_all_bookings` (limit 300), and `list_my_bookings` (limit 200) have hard caps without cursor/page pagination.
- **Search keystroke rebuilds in `HomeScreen`:** `_onSearchChanged` in `frontend/lib/features/services/presentation/home_screen.dart` calls `setState(() {})` on every keystroke to keep the clear icon and suggestion overlay in sync. Low cost for 12 services, worth scoping to a `ValueListenableBuilder` if the list grows large.

## Maintainability Notes

- **Stale OpenAPI export / doc drift:** `backend/docs/openapi.json` is static and should be regenerated whenever route/schema contracts change (current refactor preserved URLs and shapes, only tightening whitespace validation).
- **Large UI files:** `home_screen.dart` (~1,070 lines) and `house_room_picker.dart` (~726 lines, mostly custom canvas art) are the biggest Dart files; both are stable and heavily tested (`home_screen_test.dart`, `jobcard_widgets_test.dart`, `stage8_fixes_test.dart`).
- **Pre-existing test warning:** `JobCardColors.paperObjectStatusColor` simply delegates to `statusColor` and is kept solely because `frontend/test/jobcard_widgets_test.dart` asserts it directly.

<!-- refreshed: 2026-12-19 -->
