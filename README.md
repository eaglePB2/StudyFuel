# Studyfuel

A university food pre-order system: students order ahead and collect at campus stalls without queueing, partners (stalls) prepare and hand over orders, and admins run the platform.

https://github.com/user-attachments/assets/9e9d18c9-2948-4d8b-96e1-cf337329e8a5

Full 1080p copy (with sound, 2 min): [docs/demo/studyfuel-demo.mp4](docs/demo/studyfuel-demo.mp4).

**Contents:** 
- [Screenshots](#screenshots)
- [What I built](#what-i-built)
- [Tech stack](#tech-stack)
- [Test evidence](#test-evidence)
- [QA process](#qa-process)
- [Run it locally](#run-it-locally)
- [Documentation](#documentation)
- [Local ports](#local-ports)
- [Original project history](#original-project-history)
- [About this repo](#about-this-repo)

## Screenshots

| StudyFuel (student): home / menu | PartnerFuel (partner): sales | AdminFuel (admin): dashboard |
|---|---|---|
| ![Student home and menu](docs/images/studyfuel-student-menu.png) | ![Partner sales screen](docs/images/partnerfuel-sales.png) | ![Admin dashboard](docs/images/adminfuel-dashboard.png) |

All screenshots show the demo-footage data set (`DemoFootageSeeder`: five stalls, about 700 orders and about 40 ratings over 21 to 28 days), not the smaller `migrate --seed` data. To reproduce it, see [docs/demo/footage.md](docs/demo/footage.md).

## What I built

- Rebuilt my 2023-24 diploma final-year project from scratch in 2026 (history: [case study](docs/case-study.md), [original project history](#original-project-history)).
- One role-based Flutter app (student and partner; the role comes from the signed-in account), a Laravel API and a Filament admin panel at `/admin`.
- Payments are server-side only, behind a `PaymentGateway` interface with Stripe, PayPal and a demo `fake` driver (`backend/app/Payments/`, driver chosen by `PAYMENT_DRIVER`). The server computes totals ([checkout contract](docs/api/checkout-v1.md)).
- 15-minute pickup slots (today only, per-stall capacity, ASAP stays the default) ([contract](docs/api/pickup-slots-v1.md)). Handover by QR scan or typed order code ([contract](docs/api/partner-orders-v1.md)).
- Admin panel with an audit log, full refunds through the payment gateway and CSV export ([admin docs](docs/admin/)).
- Automated tests at four layers (backend, Flutter unit/widget, Flutter integration, Playwright), plus written QA audits (see below).

## Tech stack

Versions are read from the manifests in this repo.

| Part | Stack |
|---|---|
| App | Flutter, Dart `^3.14.0` (`app/pubspec.yaml`); Flutter 3.50.1 stable per [app/README.md](app/README.md); `flutter_riverpod`, `go_router`, `dio`, `material_ui` |
| API | Laravel `^13.17`, PHP `^8.3` required (`backend/composer.json`), Laravel Sanctum `^4.0`, Stripe SDK `^23.1` |
| Admin | Filament `^5.12` |
| Database | PostgreSQL 18 (`postgres:18`, `docker-compose.yml`) |
| Runtime | Docker Compose; FrankenPHP 1.14 on PHP 8.5 (`dunglas/frankenphp:1.14-php8.5`, `backend/Dockerfile`); Mailpit and Adminer for local mail and DB browsing |
| Tests | Pest `^4.7`, Flutter test + `integration_test`, Playwright |

## Test evidence

These are counts from recorded runs on the dates shown. They are not re-run by CI: the repo has no CI configuration (no `.github` folder).

| Layer | Result | Date | Source |
|---|---|---|---|
| Backend (Pest) | 1575 passed, 1 skipped (7176 assertions) | 2026-12-24 | `docker compose exec app php -d memory_limit=1G vendor/bin/pest` (base command from [backend/README.md](backend/README.md); the full suite needs the memory flag) |
| Flutter unit and widget | 1761 tests | 2026-12-23 | `flutter test` in `app/` |
| Flutter integration | 11 flows on the Android emulator, passing twice in a row (22/22) | 2026-12-23 (builder's log in the [ITSTACK QA report](docs/qa/QA-SF-P1-ITSTACK/QA-SF-P1-ITSTACK-P00-Report.md); QA did not rerun it) | `node tools/integration/run.mjs --runs 2`; 11 `*_test.dart` files in `app/integration_test/` |
| Admin panel (Playwright) | 6 spec files, 38 tests in `e2e/admin` | `playwright test --list` (2026-12-23); counts tests as Playwright runs them, including the light/dark loop in the brand spec | [e2e/admin](e2e/admin) |

Notes:
- The Pest, `flutter test` and integration figures are the numbers I recorded; the repo does not store their raw output. The Playwright count was recounted from the spec files.
- `e2e/demo` holds one footage-recording spec, not a test suite.
- Some admin specs run axe accessibility scans (`@axe-core/playwright`), and the brand spec uses `toHaveScreenshot` snapshots.

## QA process

Every change is audited by a QA reviewer before it counts as done. Reports are in [docs/qa](docs/qa/): 50 report folders (`QA-*` folders, one per audited change; counted 2026-12-23), plus impeccable UI audits, a [security review](docs/qa/security-review-SF-P7-slots.md) and wishlists of open items. Each finding has an ID like `SF-P3-MENU-001` (surface, phase, module, number) and each report states a PASS or FAIL verdict in its summary near the top. The surface code (`builder_code`) is SF for the student app and the backend it needs, PF for the partner role, AF for the admin dashboard ([CLAUDE.md](CLAUDE.md)).

## Run it locally

Prerequisites: Docker; for the app, Flutter and an Android emulator (tested on `Pixel_10`); Node 22+ for the integration runner.

From a fresh clone:

```powershell
docker compose up -d
docker compose exec app php artisan migrate --seed
```

The first `docker compose up -d` runs a one-shot `composer` service that installs `backend/vendor/`; on a Windows bind mount this can take 20+ minutes, and later starts take seconds ([backend/README.md](backend/README.md#start)). Seeding creates one verified demo user per role plus demo shops and foods. The demo accounts are listed in the backend README ("Seeded test users"); the admin password comes from `ADMIN_DEMO_PASSWORD` in your `.env`.

Then run the app on an emulator:

```
cd app
flutter pub get
flutter run
```

## Documentation

Start here:
- [Case study](docs/case-study.md): from diploma project to rebuild, and what changed
- [Architecture](docs/architecture/README.md): 21 diagrams (system context, containers, components, ERDs, use cases per role, order states, sequences, flows, deployment)
- [PRODUCT.md](PRODUCT.md): what the product is and who it is for

How it works:
- [API contracts](docs/api/): one versioned contract per area (auth, browse, checkout, orders, pickup slots, profile, FAQ, partner menu, orders, store and dashboard)
- [Payments: Stripe](docs/payments/stripe.md): test-mode setup and the webhook
- [Admin panel](docs/admin/): accounts, catalogue, orders and refunds, dashboard
- [Decision records](docs/decisions/): why a choice was made (dev server, auth, one app, admin panel, payments, invites, refund sweep, pickup slots)
- [Design briefs](docs/design/): UI direction for the partner orders and menu screens and the slot picker
- [CLAUDE.md](CLAUDE.md): stack decisions, conventions and the QA code scheme

Quality:
- [QA reports](docs/qa/): one folder per audited change, with findings and verdicts

Per folder:
- [backend/README.md](backend/README.md): API, auth, tests, decisions
- [app/README.md](app/README.md): app setup, design system, tests, integration runner
- [app/widgetbook/README.md](app/widgetbook/README.md): component catalogue
- [brand/README.md](brand/README.md): logo and brand assets
- [docs/demo/footage.md](docs/demo/footage.md): demo footage recording
- [docs/reference/legacy-fyp/README.md](docs/reference/legacy-fyp/README.md): figures from the original 2023-24 FYP report, showing what the old apps did

## Local ports
`docker-compose.yml` publishes every port (API 8000, Postgres 5432, Mailpit UI 8025, Adminer 8080) on `127.0.0.1` only, so nothing is reachable from the LAN.
- Android emulator: works as is. `10.0.2.2` is Android's alias for the host's loopback (the app's default `http://10.0.2.2:8000/api`).
- Physical device: run `adb reverse tcp:8000 tcp:8000` and build the app with `API_BASE_URL=http://localhost:8000/api`. (Or temporarily change the `app` port binding in `docker-compose.yml` to `0.0.0.0`.)

## Original project history
`main` is the rebuild. The original FYP history (all commits and authors) is part of `main`'s history through a history-only merge that changed no files; `git log --first-parent` shows just the rebuild. The final state of each original project is tagged:

| Tag | Original project |
|---|---|
| `archive/studyfuel-final` | Student app (Flutter) |
| `archive/partnerfuel-final` | Partner (merchant) app (Flutter) |
| `archive/adminfuel-final` | Laravel API + admin website |

Browse one with `git checkout archive/studyfuel-final`, or open Tags on GitHub. Two side lines that the original repositories never merged (student `modified_version`, Laravel `API-Test`) are folded in as history-only merges: their commits are kept, and the final code is unchanged.

These histories were rewritten before import to remove credentials and config (Firebase keys and app config, the PayPal sandbox secret, a bundled binary), so their commit IDs differ from the original repositories. They are read-only reference; nothing on `main` depends on them.

## About this repo
Portfolio project: the code is public to read, but it is not licensed for reuse (no licence file, so all rights are reserved), and pull requests are not accepted.
