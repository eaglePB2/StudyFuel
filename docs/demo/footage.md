# Demo footage: how to re-record S01-S17

Raw footage for the portfolio demo video (shot list: `video-studio/projects/studyfuel/shot-list.md`, section 3). Everything is
recorded from scripts in this repo, against its own throwaway stack, with fictional data only. The video-studio side does frame
rate, phone frames, captions and editing.

## One command
```powershell
node tools/demo-footage/record.mjs all          # or: S03 S05 ... (any subset)
```
Env: `FOOTAGE_OUT` (output folder; default `./footage-out`, gitignored; the runner refuses to overwrite an existing file, move it
away first), `ADB`, `FLUTTER` (tool paths; defaults are the Windows SDK and `C:\dev\flutter`).
Flags: `--no-up` (stack already running).

The runner (`tools/demo-footage/record.mjs`): starts compose project `rec1`, resets the database (`studyfuel:demo-footage base`),
then for each shot resets the shot's state, drives it and records it, and finally converts the admin videos to H.264.
Stop the stack afterwards: `docker compose -p rec1 down -v`.

## Prerequisites
- Docker; compose project **rec1** on loopback ports `APP_PORT=8106`, `DB_PORT=5446`, `MAILPIT_UI_PORT=8129` (set by the runner; free ports, not the `studyfuel` project). `PAYMENT_DRIVER=fake` (`APP_ENV=local`): no PayPal page is ever opened and no credential is used.
- Android emulator `Pixel_10` running as `emulator-5554`. The runner sets `wm size 1080x2400` and the system-UI demo mode (clock 10:30, full battery, wifi, no notifications) and resets both afterwards. The API is `http://10.0.2.2:8106/api`.
- Flutter (`app/`: `flutter pub get`), Node 22+, `ffmpeg`/`ffprobe`, and `cd e2e/demo; npm install; npx playwright install chromium`.
- **Time of day:** pickup slots use the *server* clock (Asia/Kuala_Lumpur), not the emulator's demo clock. The demo stalls are open all day on every weekday, so record between **00:00 and about 22:30 Kuala Lumpur time** (a stall stops taking orders 30 minutes before closing at 23:59, and the slot grid never crosses midnight).

## How it works
- `backend/database/seeders/DemoFootageSeeder.php`: the base world. Five fictional stalls (Banyan Bites is the recording partner's), 7-8 foods each with generated pictures (abstract plates drawn with GD), 14 history students, about 700 collected orders over 28 days (Banyan) and 21 days (others), a few refunds, about 40 ratings, the fixed order `SF-LUNCH2` (for S15). Accounts: `student@footage.example`, `partner@footage.example` (password `demo-footage-pass`), `admin@footage.example` (password from `ADMIN_DEMO_PASSWORD`, random per run, never printed).
- `php artisan studyfuel:demo-footage <state>`: `base` (migrate:fresh + seed) or a per-shot state (`s05` paid order, `s06` ready, `s07` collected unrated, `s09` three paid orders, `s10` one preparing, `s11` one ready, `s16` refundable paid order; every other shot runs `clean`). Refuses unless `APP_ENV=local` and `DEMO_FOOTAGE_ALLOW=1`. Last stdout line is JSON the runner passes to the driver.
- Phone: `app/integration_test/demo/footage_test.dart` (one `testWidgets` per shot). The driver prints `@@REC start` / `@@REC stop`; the runner starts/stops `adb shell screenrecord` on them. Pre-roll (login, navigation) is not recorded. Each take has 1.6 s of still head and tail around the shot's actions.
- Admin: `e2e/demo/admin-footage.spec.ts` (Playwright, viewport and `recordVideo.size` 1920x1080). Login happens in a throwaway context; the recorded context starts on the start screen and the runner trims the page-load seconds.
- Test: `backend/tests/Feature/Demo/DemoFootageTest.php`.

## Shots
Length = the shot's own actions (the file also has about 1.6 s of still head and tail). Durations and resolutions below are the
ffprobe values of the delivered files; see the report of the recording session.

| Shot | File | Target | Start -> end | Deviations from the shot list |
|---|---|---|---|---|
| S01 | S01.mp4 | 4 s | Home -> Banyan Bites page | Generated stall/food pictures, not photos. |
| S02 | S02.mp4 | 4 s | Stall -> food -> Added to cart | Same. |
| S03 | S03.mp4 | 4 s | Cart (3 items) -> Checkout -> pickup time chosen | Goes one step further than "checkout button focused": it shows the real slot picker. |
| S04 | S04.mp4 | 8 s | Checkout -> pay -> Payment successful | The "PayPal approval" page is the app's own **fake PayPal** stand-in (a single "Approve on fake PayPal" button), the only thing a test can drive; the real sandbox page is never opened. |
| S05 | S05.mp4 | 6 s | Order received -> Preparing -> Ready | Status changes are made by the dev route and the screen is refreshed at once (time-compressed). |
| S06 | S06.mp4 | 4 s | Ready order -> QR | The QR is on the order page; the app has no separate full-screen QR view. |
| S07 | S07.mp4 | 4 s | Completed order -> 5 stars + comment -> saved | None. |
| S08 | S08.mp4 | 4 s | Idle orders -> new-order banner | One emulator: the order is placed through the dev route during the take, and the screen's poll is triggered at once. The alert is the in-app banner (sound/vibration exist in the app but screenrecord has no audio). No FCM exists. |
| S09 | S09.mp4 | 4 s | Incoming orders -> Preparing | Orders are ASAP. |
| S10 | S10.mp4 | 4 s | Preparing -> Ready | Same. |
| S11 | S11.mp4 | 8 s | Scanner -> QR detected -> Handed over | The emulator has no camera: the camera view is replaced by a dark stand-in showing the order's QR, and after 3.2 s the driver gives the app the scan text the real scanner would. The handover itself (shared submit function, API) is real. |
| S12 | S12.mp4 | 4 s | Menu -> edit price -> switch off menu | "Price toggle" = edit the price, then the availability switch. |
| S13 | S13.mp4 | 4 s | Store -> pause orders 15 min | The app has no open/close toggle; the closest real control is pausing new orders (resumed after the take). Opening hours are not shown. |
| S14 | S14.mp4 | 6 s | Sales Today -> 7 days -> revenue by day | "Weekly total" = the 7-days range revenue. |
| S15 | S15.mp4 | 6 s | Orders -> search SF-LUNCH2 -> order view | None. |
| S16 | S16.mp4 | 8 s | Order -> Refund... -> confirm -> Refunded | Fake payment driver; the refund goes through the fake gateway. |
| S17 | S17.mp4 | 8 s | Platform dashboard -> slow scroll | None. |

Known limits for all phone shots: no touch indicators (taps are injected inside Flutter), no audio, `screenrecord` output has a variable frame rate.
