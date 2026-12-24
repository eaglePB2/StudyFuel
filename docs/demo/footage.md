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
Flags: `--no-up` (stack already running); `--keep-stack` (only silences the closing "stop the stack" hint: the runner never stops the stack itself).

The runner (`tools/demo-footage/record.mjs`): starts compose project `rec1`, resets the database (`studyfuel:demo-footage base`),
then for each shot resets the shot's state, drives it and records it, and finally converts the admin videos to H.264.
Stop the stack afterwards: `docker compose -p rec1 down -v`.

### The fake payment driver is enforced, not assumed
The runner starts `rec1` with `-f docker-compose.yml -f tools/demo-footage/compose.rec.yml`. The override (loaded only by the runner; the `studyfuel` dev stack never sees it) sets container env on **app and queue** (no scheduler in this stack; orders expire by the lazy check): `PAYMENT_DRIVER=fake`, empty `STRIPE_*` / `PAYPAL_CLIENT_*` secrets, mail host, port and mailer pinned to the stack's own Mailpit, `APP_ENV=local`. Container env beats `backend/.env`, so the developer's stripe/test keys cannot leak in.
**Preflight:** after the stack is up and before anything is reset or recorded (also with `--no-up`), the runner asks the app and the queue container for the *resolved* `config('services.payment_driver')` and aborts (exit 2) unless both say `fake`. The app is checked before the database reset; the queue right after the `base` reset (its worker crash-loops until the migration has created the `jobs` table), still before any shot. A stack left over from before the override fails this check: `docker compose -p rec1 down -v`, then run again without `--no-up`.

### Running a subset
`node tools/demo-footage/record.mjs S04 S16` works after a full run: `base` resets the database each time. S08 used to leave `demo-student@studyfuel.test` behind (the dev route `POST /dev/partner/demo-order` creates its student), which the `base` guard (only `@footage.example` users may be wiped) refused. The override sets `DEV_DEMO_STUDENT_EMAIL=demo-student@footage.example`, so the guard stays as strict as it was. No `down -v` needed between runs.

## Prerequisites
- Docker; compose project **rec1** on loopback ports `APP_PORT=8106`, `DB_PORT=5446`, `MAILPIT_UI_PORT=8129` (set by the runner; free ports, not the `studyfuel` project). `PAYMENT_DRIVER=fake` (internal key; shown as "Demo"; `APP_ENV=local`, see below): no PayPal or Stripe call is ever opened and no credential is used.
- `APP_URL` is not set for `rec1`, so it stays `http://localhost:8000`. That is harmless here: every URL the API returns (images, payment return pages) uses the request's host, `10.0.2.2:8106`. Only invite emails would carry the wrong port, and no shot opens one (see [backend/README.md](../../backend/README.md#app_url-and-other-ports)).
- Android emulator `Pixel_10` running as `emulator-5554`. The runner sets `wm size 1080x2400` and the system-UI demo mode (clock 10:30, full battery, wifi, no notifications) and resets both afterwards. The API is `http://10.0.2.2:8106/api`.
- Flutter (`app/`: `flutter pub get`), Node 22+, `ffmpeg`/`ffprobe`, and `cd e2e/demo; npm install; npx playwright install chromium`.
- **Time of day:** pickup slots use the *server* clock (Asia/Kuala_Lumpur), not the emulator's demo clock. The demo stalls are open all day on every weekday, so record between **00:00 and about 23:00 Kuala Lumpur time** (a stall counts as closing soon from 23:29:59 and the slot wheel never crosses midnight, so after about 23:00 the pickup picker has no slots; S03 and S04 would fail).

## How it works
- `backend/database/seeders/DemoFootageSeeder.php`: the base world. Five fictional stalls (Banyan Bites is the recording partner's), 7-8 foods each with generated pictures (abstract plates drawn with GD), 14 history students, about 700 collected orders over 28 days (Banyan) and 21 days (others), a few refunds, about 40 ratings, the fixed order `SF-LUNCH2` (for S15). Accounts: `student@footage.example`, `partner@footage.example` (password `demo-footage-pass`), `admin@footage.example` (password from `ADMIN_DEMO_PASSWORD`, random per run, never printed).
- `php artisan studyfuel:demo-footage <state>`: `base` (migrate:fresh + seed) or a per-shot state (`s05` paid order, `s06` ready, `s07` collected unrated, `s09` three paid orders, `s10` one preparing, `s11` one ready, `s16` refundable paid order; every other shot runs `clean`). Refuses unless `APP_ENV=local` and `DEMO_FOOTAGE_ALLOW=1`. Last stdout line is JSON the runner passes to the driver.
- Phone: `app/integration_test/demo/footage_test.dart` (one `testWidgets` per shot). The driver prints `@@REC start` / `@@REC stop`; the runner starts/stops `adb shell screenrecord` on them. Pre-roll (login, navigation) is not recorded. Each take has about 2.6 s of still head (the recorder starts about 1 s after the marker, so at least 1 s survives) and 2.5 s of still tail; the runner ends the recording at the stop marker, before the app's teardown screen. Slow dev-API calls make loading skeletons visible, so takes run longer than the nominal action time; `record.mjs` speeds the API up (`zz-rec.ini`, opcache without mtime checks) and taps "Try again" when a section gives up. A failed shot does not stop the others; the runner lists them at the end (`FAILED: ...`).
- Admin: `e2e/demo/admin-footage.spec.ts` (Playwright, viewport and `recordVideo.size` 1920x1080). Login happens in a throwaway context; the recorded context starts on the start screen and the runner trims the page-load seconds.
- Test: `backend/tests/Feature/Demo/DemoFootageTest.php`.
  Run it inside the `rec1` stack from the repo root (PowerShell) with `APP_ENV=testing`, because the override pins `APP_ENV=local` and container env beats `phpunit.xml`; without it one test fails. The pin test (compose.rec.yml) skips unless `tools/` and `docker-compose.yml` sit next to `backend/` (that is `/var/www`), so copy them in first:

  ```powershell
  docker compose -p rec1 exec -T app mkdir -p /var/www/tools/demo-footage
  docker compose -p rec1 cp tools/demo-footage/compose.rec.yml app:/var/www/tools/demo-footage/compose.rec.yml
  docker compose -p rec1 cp docker-compose.yml app:/var/www/docker-compose.yml
  docker compose -p rec1 exec -T -e APP_ENV=testing app php artisan test --filter=DemoFootageTest
  ```

  Expected: 9 passed, 0 skipped. Without the copy: 8 passed, 1 skipped; without `APP_ENV=testing`: 1 failed (SF-P1-CORE-174). The command was assembled from those results and not re-run by the batch that wrote it.

## Shots
Delivered files in `video-studio/projects/studyfuel/footage/`, all H.264. Duration and resolution are the ffprobe values of those
files (recorded 2026-12-15). Each file has about 2.6 s of still head and 2.5 s of still tail (admin: 1.6 s each); video-studio trims.

| Shot | File | Target | ffprobe | Start -> end | Deviations from the shot list |
|---|---|---|---|---|---|
| S01 | S01.mp4 | 4 s | 9.37 s, 1080x2400 | Home -> Banyan Bites page | Generated stall/food pictures, not photos. |
| S02 | S02.mp4 | 4 s | 8.12 s, 1080x2400 | Stall -> food -> Added to cart | Same. |
| S03 | S03.mp4 | 4 s | 8.37 s, 1080x2400 | Cart (3 items) -> Checkout -> pickup time chosen | Goes one step further than "checkout button focused": it shows the real slot picker. |
| S04 | S04.mp4 | 8 s | 13.20 s, 1080x2400 | Checkout -> pay -> Payment successful | The payment page is the dev-only **card-payment demo page** ("Card payment (demo)", a single "Pay" button; the footage shows no provider name). The driver stands in for it, the only thing a test can drive; no provider page is ever opened. |
| S05 | S05.mp4 | 6 s | 10.78 s, 1080x2400 | Order received -> Preparing -> Ready | Status changes are made by the dev route and the screen is refreshed at once (time-compressed). |
| S06 | S06.mp4 | 4 s | 6.64 s, 1080x2400 | Ready order -> QR | The QR is on the order page; the app has no separate full-screen QR view. |
| S07 | S07.mp4 | 4 s | 14.68 s, 1080x2400 | Completed order -> 5 stars + comment -> saved | None. |
| S08 | S08.mp4 | 4 s | 7.97 s, 1080x2400 | Idle orders -> new-order banner | One emulator: the order is placed through the dev route during the take, and the screen's poll is triggered at once. The alert is the in-app banner (sound/vibration exist in the app but screenrecord has no audio). No FCM exists. |
| S09 | S09.mp4 | 4 s | 8.33 s, 1080x2400 | Incoming orders -> Preparing | Orders are ASAP. |
| S10 | S10.mp4 | 4 s | 8.46 s, 1080x2400 | Preparing -> Ready | Same. |
| S11 | S11.mp4 | 8 s | 10.85 s, 1080x2400 | Scanner -> QR detected -> Handed over | The emulator has no camera: the camera view is replaced by a dark stand-in showing the order's QR, and after 3.2 s the driver gives the app the scan text the real scanner would. The handover itself (shared submit function, API) is real. |
| S12 | S12.mp4 | 4 s | 11.59 s, 1080x2400 | Menu -> edit price -> switch off menu | "Price toggle" = edit the price, then the availability switch. |
| S13 | S13.mp4 | 4 s | 8.27 s, 1080x2400 | Store -> pause orders 15 min | The app has no open/close toggle; the closest real control is pausing new orders (resumed after the take). Opening hours are not shown. |
| S14 | S14.mp4 | 6 s | 10.99 s, 1080x2400 | Sales Today -> 7 days -> revenue by day | "Weekly total" = the 7-days range revenue. |
| S15 | S15.mp4 | 6 s | 12.43 s, 1920x1080 | Orders -> search SF-LUNCH2 -> order view | None. |
| S16 | S16.mp4 | 8 s | 16.10 s, 1920x1080 | Order -> Refund... -> confirm -> Refunded | Demo payment driver (shown as "Demo" in the order view, ids `DEMO-...`); the refund goes through the demo gateway. No "fake" or provider name appears on screen. |
| S17 | S17.mp4 | 8 s | 9.27 s, 1920x1080 | Platform dashboard -> slow scroll | None. |

Known limits for all phone shots: taps show as a small green crosshair (the Flutter test binding's pointer overlay; kept on purpose, it shows where the finger lands), no audio, `screenrecord` output has a variable frame rate (about 37 fps average).
S17 shows the dashboard's own period (7 days) with the loaded data; S15/S16 show no password or token (login happens in a separate, unrecorded context).
