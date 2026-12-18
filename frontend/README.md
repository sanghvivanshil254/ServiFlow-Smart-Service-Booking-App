# ServiFlow Frontend (Flutter)

Flutter mobile client for **ServiFlow** (Customer & Admin flows, Light/Dark theme, English + Gujarati localization, Hive offline cache, and local status-change notifications).

## Prerequisites
- Flutter SDK (`>=3.24` recommended, Dart `>=3.4`)
- Android Studio / Android SDK + Emulator (or physical device with USB debugging)
- Running ServiFlow FastAPI backend (see `../backend/README.md`)

## Setup & Run (Windows PowerShell)

If platform folders (`android/`) have not been generated yet in `frontend/`, generate them once without overwriting `lib/` or `pubspec.yaml`:

```powershell
cd frontend
flutter create . --project-name serviflow --org com.serviflow --platforms=android
flutter pub get
```

Verify static analysis and unit/widget tests:

```powershell
flutter analyze
flutter test
```

Run on an Android emulator (connects to host FastAPI via `10.0.2.2:8000` by default):

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

For a physical device on the same Wi-Fi LAN, replace the IP with your machine's LAN IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000
```

## Implemented Features
- **Auth & Role Routing:** Register, Login, Logout, Profile edit, JWT persistence (`flutter_secure_storage`), 401 auto-logout, `go_router` customer/admin role guards.
- **Discovery & Booking:** Category chips, debounced search (`400 ms`), recent + server search suggestions, service detail, 14-day date strip, taken-slot disabled grid, `409 Conflict` auto-refresh, booking history with pending-only cancel.
- **Admin Module:** Status summary dashboard, Services Manager (add/edit/soft-delete), Bookings Manager (status filter + valid transition actions only).
- **Bonus Features:** Light/Dark/System theme toggle, English + Gujarati (`en`/`gu`) ARB localization, Hive offline catalog cache with offline banner, and 30-second polling local notifications on booking status updates.
