# Case study: StudyFuel, from diploma project to full rebuild

Every fact about the first version is labelled **2023-24**. Everything else describes the 2026 rebuild in this repository.

## 1. Summary
- StudyFuel is a university food pre-order system: students order ahead and pick up at a campus stall without queueing; merchants prepare and hand over orders; admins run the platform ([PRODUCT.md](../PRODUCT.md)).
- I built it first as a diploma final-year project (2023-24, three separate apps), then rebuilt it from scratch in 2026 as one role-based Flutter app, a Laravel API and a Filament admin panel.
- The rebuild moves security, money and role checks to the server, and replaces manual test tables with automated tests at every layer (section 6).

## 2. The problem and goals
**The problem.** Campus stalls get long queues at peak times, and students without much time between classes lose it waiting. The 2023-24 report frames this as online-ordering demand plus self-pickup convenience.

**2023-24 objectives** (as numbered in the report): streamline ordering and avoid canteen queues; save time, especially for students without transport; reduce crowding at peak times; help hawkers manage orders; customisation (favourites, recommendations); more partner merchants; PayPal payment. Stated limits: campus only, self-pickup only, no delivery or order tracking, no cancellation.

**2026 goals** ([PRODUCT.md](../PRODUCT.md)):
- A student goes from "hungry" to a paid order in under a minute and collects without queueing.
- A merchant sees a clear queue of what to prepare next.
- The server is the truth for prices, totals, roles and order state; the app only displays them.
- Only university-verified students can order; the allowed email domains are configuration, so any university can run it.

Scope is unchanged on purpose: campus pickup, not delivery.

## 3. Then and now

| Area | 2023-24 | 2026 rebuild |
|---|---|---|
| Auth | Firebase (members and partners); a Firebase uid was trusted from the request body | Laravel Sanctum, email + password only; students must use an allowed university email domain and verify the email before ordering ([CLAUDE.md](../CLAUDE.md)) |
| Database and hosting | MySQL on Laragon (local) | PostgreSQL, Laravel in Docker Compose, Mailpit for mail, Adminer as DB browser. Production hosting is not decided |
| Apps | Three: student app, merchant app (both Flutter), Laravel Blade admin website | One role-based Flutter app (role picked by the account after login) plus a Filament admin panel at `/admin` |
| Accounts | Separate tables and logins for members, partners, admins | One users table with a role; role checks in server middleware ([backend/routes/api.php](../backend/routes/api.php)) |
| Payments | PayPal handled in the Flutter app (client id and secret in app code) | Server-side only, behind a `PaymentGateway` interface with Stripe, PayPal and a `fake` demo driver ([PaymentGateway.php](../backend/app/Payments/PaymentGateway.php), [Stripe doc](payments/stripe.md)) |
| Testing | Manual scenario tables, all passed: 12 + 11 + 31 cases; only the frameworks' default scaffold tests (25 default Laravel test methods, one default `widget_test.dart` per Flutter app) | Automated layers: Pest, Flutter unit/widget, Flutter integration, Playwright, plus written QA audits (section 6) |
| New admins and partners | A shared default password | One-time set-password invite link |

Checked against the old code (reference-only `legacy/`, nothing copied): the student app depends on `firebase_core`/`firebase_auth` and a PayPal checkout package, with the PayPal client id and secret held in the app's own payment code; the Laravel project is configured for MySQL. The Laragon detail comes from the 2023-24 report.

## 4. Key decisions and why
- **Server decides money and roles.** Payment is server-side only and the server computes totals ([checkout contract](api/checkout-v1.md)). Every role check is on the server; the app only hides screens ([CLAUDE.md](../CLAUDE.md)).
- **Payment behind an interface.** `PaymentGateway` lets PayPal, Stripe and a `fake` driver swap by `PAYMENT_DRIVER`, so tests and demos never touch a real provider ([stripe.md](payments/stripe.md), QA: [Stripe report](qa/QA-SF-P4-STRIPE/SF-P4-STRIPE-00-Report.md)).
- **Invite links, no typed passwords.** Admins and partners are created by an admin and receive a 72-hour one-time set-password link; no default passwords anywhere ([AF-P1 accounts](admin/af-p1-accounts.md)).
- **Audit log from the first admin phase.** Every admin write is recorded, and rows are never edited or deleted ([AF-P1 accounts](admin/af-p1-accounts.md)).
- **Pickup QR carries a per-order token, not the order code**; the student shows it and the stall scans ([orders contract](api/orders-v1.md)).
- **FrankenPHP for the dev server.** Decision record: [ADR 0001](decisions/0001-frankenphp-dev-server.md).
- **One order, one stall.** An order belongs to a single merchant, replacing the 2023-24 orders that could span stalls with a status per item ([checkout contract](api/checkout-v1.md), [legacy notes](reference/legacy-fyp/README.md)).
- **Admin as a Filament panel** inside the Laravel backend, replacing the Blade admin ([CLAUDE.md](../CLAUDE.md)).

## 5. Added and dropped
**Added** (each has a contract or doc):
- 15-minute pickup slots, today only, with per-stall capacity; ASAP stays the default and is uncapped ([pickup-slots-v1](api/pickup-slots-v1.md)).
- Admin full refunds through the payment gateway, with a new `refunded` order status ([AF-P3 orders](admin/af-p3-orders.md)).
- Audit log, CSV export of admin tables, tag cleanup and an editable FAQ served to the app ([CLAUDE.md](../CLAUDE.md) phases AF-P1, AF-P2).
- Partner dashboard (sales, top foods, ratings) ([partner-dashboard-v1](api/partner-dashboard-v1.md)) and partner store settings with a pause-orders toggle ([partner-store-v1](api/partner-store-v1.md)).
- Handover by QR scan or typed code in the partner app ([partner-orders-v1](api/partner-orders-v1.md)).
- Email verification and a university-domain rule for students ([auth-v1](api/auth-v1.md)).

**Dropped** ([CLAUDE.md](../CLAUDE.md)): payment types and the 2023-24 5% "profit" figure; the shared default admin password; orders spanning several stalls (section 4). Stall refusal and refunds of paid orders are not in the partner app; refunds are admin-only.

## 6. Results
Counts as verified by me on the dates shown. They are not re-run by this document.

| Layer | Result |
|---|---|
| Backend (Pest) | 1534 passed, 1 skipped (2026-12-22) |
| Flutter unit and widget tests | 1761 (2026-12-23) |
| Flutter integration flows | 11 flows, passing twice in a row: 22/22 (`node tools/integration/run.mjs --runs 2`) |
| Admin panel (Playwright) | 6 spec files, 38 tests in [e2e/admin](../e2e/admin) (`playwright test --list`, 2026-12-23; counts tests as Playwright runs them, including the light/dark loop), plus one footage-recording spec |
| QA | 50 QA report folders (counted 2026-12-23) under [docs/qa](qa/), plus impeccable design audits and a [security review](qa/security-review-SF-P7-slots.md) |

For contrast, the 2023-24 version had 54 manual cases (12 + 11 + 31), and no tests of its own beyond the frameworks' default scaffold tests (25 default Laravel test methods, one default `widget_test.dart` per Flutter app); the report lists no performance or security tests.

## 7. Lessons and what I would do differently
- **Chase the root cause, not the retry.** Random "Something went wrong" errors on the emulator came from `php artisan serve` responses with no `Content-Length`, losing the last byte in about 7% of cases through the emulator network. Adding client retries was tried and removed; switching the server fixed it at the source ([ADR 0001](decisions/0001-frankenphp-dev-server.md)). Register time fell to about 0.5 s after also queueing mail.
- **Dev settings can hide bugs.** An opcache setting made the dev server silently serve stale code; it was reverted ([ADR 0001](decisions/0001-frankenphp-dev-server.md), follow-on findings).
- **Hard-coded line numbers in docs go stale.** The ADR cited Dockerfile lines that later moved ([QA finding SF-P1-CORE-084](qa/QA-SF-P1-COLDSTART/SF-P1-CORE-084.md), fixed). The ADR now names the `FROM`, `HEALTHCHECK` and `CMD` instructions instead, and I would link to names, not line numbers.
- **Reading the old report first paid off.** Its contradictions (self-pickup only, yet future work lists rider tracking) and flaws (separate account tables, secrets in the app) shaped the rebuild ([legacy notes](reference/legacy-fyp/README.md)).

## 8. What's next
- Production hosting is not decided ([ADR 0001](decisions/0001-frankenphp-dev-server.md)); a real domain needs trusted hosts and proxies configured first ([backend README](../backend/README.md), QA item SF-P4-CHKO-004, listed in [wishlist-remaining-backend](qa/wishlist-remaining-backend.md)).
- iOS is a bonus: it needs Xcode 26 on macOS 15.6+ and has not been built ([app README](../app/README.md)).
- Open wishlist items remain, ranked by impact: [backend](qa/wishlist-remaining-backend.md), [app](qa/wishlist-remaining-app.md).
- The PayPal pending-payment handling is deferred until a working sandbox is available (same backend wishlist, SF-P4-CHKO-001).
