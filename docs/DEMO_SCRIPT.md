# ServiFlow Demo Video Script (~4 Minutes)

## Required Pre-Recording State
1. Run `python seed.py --demo` inside `backend/` so the database contains:
   - **Admin:** `admin@serviflow.com` / `Admin@123`
   - **Customer 1:** `user@serviflow.com` / `User@123` (5 demo bookings covering `pending`, `approved`, `completed`, `rejected`, `cancelled`)
   - **Customer 2:** `user2@serviflow.com` / `User2@123`
   - **12 active services** across 6 categories (including `Tap, Mixer & Leak Repair` taken on `Sun` at `11:00 AM`).
2. Start backend daemon: `uvicorn app.main:app --host 0.0.0.0 --port 8000` (keep Swagger UI open in a browser tab at `http://localhost:8000/docs`).

## Pre-Recording Checklist
- [ ] Emulator (`Pixel_7` / `1080x1920`) font scale `1.0`, animation scale `1.0`, Day shift, English, Airplane mode OFF.
- [ ] Notifications permission granted (`App info -> Notifications -> Allowed`).
- [ ] Screen recorder ready (`scrcpy --record demo.mp4` or OBS + terminal visible for `pytest`).
- [ ] Terminal window ready in `backend/` with `pytest -v` already visible.

---

## Timed Narration & Tap Script

| Time | Action on Screen | Narration (What to Say) | PDF Requirement Proved |
|---|---|---|---|
| **0:00 – 0:30** | Start on Login -> tap **Register**. Enter invalid email/short password -> submit to show red validation banner & inline field errors. Fix fields, register `testuser@serviflow.com`, land on Customer Home. | "This is ServiFlow, built with Flutter, FastAPI, and MongoDB. Registration enforces inline client validation and bcrypt-hashed accounts stored in MongoDB." | Authentication, form validation, JWT issuance |
| **0:30 – 1:05** | On Home, type `foam` into search -> wait 400ms for floating suggestion overlay -> tap suggestion. Clear search (`X`), tap **Bathroom** on the 2.5D House Room Picker -> show matching plumbing/cleaning `JobTag` cards -> tap **All rooms**, tap `Carpentry` chip. | "Customers can search with 400ms debounce and ranked backend suggestions, filter by trade chips, or tap a room on the custom-painted house illustration." | Home discovery, categories, debounced search, bonus search suggestions |
| **1:05 – 1:50** | Log out -> log in as `user2@serviflow.com` / `User2@123`. Open **Tap, Mixer & Leak Repair** -> **Book now**. Scrub the yellow `TapeMeasureDateStrip` to Day +2 (`approved` demo date). Point out **11:00 AM** is hatched with a **BOOKED** stamp and disabled. Select `02:00 PM`, enter address, tap **Lock ... ->**. See **Your job card** tear-off ticket with barcode and thumping **PENDING** stamp -> tap **Track this job**. | "Taken slots are locked at the database layer via a `slot_key` partial unique index and shown hatched and stamped on the frontend. Confirming creates a live pending booking and renders a Job Card ticket." | Booking flow, duplicate-slot prevention UI & DB lock |
| **1:50 – 2:30** | Log out -> log in as `admin@serviflow.com` / `Admin@123`. Show **Dispatch Board** (`FlipCounter` tiles). Tap **Pending** tile -> opens **Jobs** filtered to Pending. Swipe `user2`'s **Tap, Mixer & Leak Repair** card right to **Approve** (or tap **Approve**). Visit **Rate card** -> show service menu switches (`ON SHELF` / `OFF SHELF`) and `+ New service` sheet. | "Admins have role-guarded routes protected server-side by `Depends(require_admin)`. From the Dispatch Board they can filter, approve or reject via swipe gestures matching strict state transitions, and manage the service rate card." | Admin panel, RBAC, status state machine, rate card management |
| **2:30 – 3:05** | Log out -> log in as `user2@serviflow.com`. Open **My jobs** -> show status updated to **APPROVED** (and point out local notification triggered by the status diff poll), tap card to open `PipelineTracker` sheet (`Dispatcher approved`, `Pro scheduled` pulsing, dashed pending-only cancel notice). Switch back briefly or cancel a new pending booking via **Cancel Booking** -> confirm dialog -> verify slot frees up. | "Returning to the customer shows the booking now Approved in the live pipeline tracker, triggering a localized local notification, while Cancel is restricted strictly to Pending jobs." | Tracking, status updates, pending-only cancel, bonus local notifications |
| **3:05 – 3:40** | Open **Me** tab -> toggle **Night shift** (Deep Teal-Slate theme) and switch **Language** to **ગુજરાતી** (`Gujarati`). Return to Home/History showing crisp bundled Noto Sans Gujarati fonts. Turn Wi-Fi/Backend OFF (or stop uvicorn) -> pull-to-refresh Home -> show **"ઓફલાઇન, સાચવેલ ડેટા બતાવી રહ્યા છીએ"** offline banner with read-only catalog and disabled Book button, then restart backend. | "Bonus features include persisted Night shift dark mode, full Gujarati localization with bundled offline fonts, and Hive read-only offline caching." | Bonus: Dark mode, Gujarati + English, Offline caching |
| **3:40 – 4:00** | Flash Swagger UI (`http://localhost:8000/docs`) and run `pytest -v` in terminal (`8 passed`, calling out the concurrent race `[201, 409]` test and bundle booking test). | "Finally, the FastAPI Swagger docs and pytest integration suite—including a concurrent asyncio double-booking race test—pass against live MongoDB." | Backend REST API, Swagger docs, verification |

## Live Fallback Plan
- **If emulator image fails over network:** Category icon placeholders (`Icons.plumbing_rounded`, `Icons.ac_unit_rounded`, etc.) load automatically without layout jumps.
- **If backend request hangs during live recording:** Restart `uvicorn app.main:app --host 0.0.0.0 --port 8000`, verify `http://localhost:8000/api/health` returns `{"status":"ok"}`, and re-tap **Retry**.
- **If you want a clean slate mid-take:** Run `python seed.py --demo` inside `backend/` (<1 second) and clear app data if switching accounts.
