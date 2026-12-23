# Studyfuel

University food pre-order system: students order ahead and pick up without queueing; merchants (campus stalls) prepare and hand over orders; admins manage the platform.

Full rebuild (2026) of a 2023-24 diploma FYP. The old code is in `legacy/`: `studyfuel/` (Flutter student app), `merchantfuel/` (Flutter merchant app) and `studyfuel-laravel/` (Laravel 10 API plus the admin dashboard in `resources/views/admin`). It is reference only: gitignored, each project keeps its own git history, and nothing in it is edited, imported or copied (it contains old credential files). Worktree sessions don't have `legacy/`; point them at the main checkout path if they need it.

## Layout
```
backend/   Laravel API (runs in Docker, no local PHP)
app/       Flutter app, ONE app for every role (role picked by the account after login)
legacy/    old student app, reference only
```

## Stack decisions
- **Backend:** Laravel + PostgreSQL in Docker Compose. Mailpit catches mail locally. Adminer is the DB browser.
- **Auth:** Laravel Sanctum, email + password only. No Firebase anywhere.
  - Students self-register. The email must end in an allowed university domain (from config/env, not hardcoded), and the account must verify the email (`MustVerifyEmail`) before it can order. Verifying proves the student controls the inbox; the domain check alone proves nothing.
  - Merchants and admins are created by an admin, never self-registered.
  - Every role check happens on the server (policies/middleware). The app only hides screens.
- **Payment:** Stripe (test mode, the driver in use) and PayPal sandbox, both server-side only, behind the `PaymentGateway` interface (`PAYMENT_DRIVER` selects the driver), plus a fake driver for tests. The server computes totals. No payment secret ever goes into the app.
- **App UI:** component-based. Design tokens are a `ThemeExtension`, reusable `Sf*` widgets live in a shared design system, each feature has its own folder, and a Widgetbook catalogue shows every component. One widget per file, `const` constructors.
- **Testing:** Laravel feature tests (Pest/PHPUnit); Flutter widget tests + `integration_test` on an emulator. Playwright only for web surfaces (admin dashboard, Widgetbook).
- **Platforms:** Android first. iOS is a bonus: it needs Xcode 26 on macOS 15.6+.

## QA codes
Report title format: `<builder_code>-<phase> <Phase name> — <Module name>`, e.g. `SF-P3 Browse — Menu`.
Finding / item IDs: `<builder_code>-<phase>-<module>-<NNN>`, e.g. `SF-P3-MENU-001`.

### builder_code
| Code | App surface |
|---|---|
| SF | StudyFuel: student role (and shared foundation work the student role needs first) |
| PF | PartnerFuel: merchant role (merchants are "partners" in the brand) |
| AF | AdminFuel: admin dashboard |

Backend work takes the code of the surface it serves (e.g. cart API = SF).

### phase (StudyFuel), derived from the legacy student pages
| Phase | Name | Covers |
|---|---|---|
| P1 | Foundation | repo, Docker, Laravel skeleton, Flutter shell, design system, Widgetbook |
| P2 | Auth | register, login, email verification, forgot/reset password, logout |
| P3 | Browse | home/menu, merchant list + details, food details, search, tags |
| P4 | Cart & Checkout | cart, checkout, payment (Stripe in use, PayPal sandbox driver kept) |
| P5 | Orders | current/history orders, order details, QR pickup, rating |
| P6 | Profile & Support | profile, edit profile, change password, FAQ |
| P7 | Pickup slots | 15-minute pickup slots (today only), ASAP stays default, partner-set capacity per slot; agreed 2026-12-13 |

PF and AF phases are derived from the legacy sources the same way: PF from `legacy/merchantfuel/` (Flutter merchant app), AF from `legacy/studyfuel-laravel/resources/views/admin` and its controllers. Same rule as above: read for feature parity, never copy.

### module (StudyFuel)
| Module | Legacy source |
|---|---|
| CORE | theme, components, base_page (bottom nav shell), API client |
| AUTH | login_page, register_page, forgot_password_page, renew_password, auth_page |
| ONB | intro_page |
| MENU | menu_page |
| SRCH | search_page |
| MRCH | partner_details_page (merchant / stall details) |
| FOOD | food_details_page |
| CART | cart_page |
| CHKO | checkout_page, payment/paypal |
| ORDR | order_page, order_details_page, QR scan, rating |
| PROF | profile_page, profile_details_page |
| FAQ | q_n_a |
| SLOT | none (new: pickup time slots; partner/admin parts of the same feature use PF-P5 / AF-P5 with module SLOT) |

### phase (PartnerFuel), agreed 2026-12-02
| Phase | Name | Covers |
|---|---|---|
| P1 | Orders | incoming queue, preparing → ready, handover by QR scan or typed code, new-order alert, Profile tab (reuses SF-P6) |
| P2 | Menu | add/edit/delete food, image, tags, stock, availability, low-stock warning |
| P3 | Store | stall profile, image, opening hours and break per weekday, pause-orders toggle |
| P4 | Dashboard | sales: today's orders and revenue, top foods, average rating |

No stall refusal or refund of a paid order in PF (left to AF).

### module (PartnerFuel)
| Module | Legacy source (`legacy/merchantfuel/lib`) |
|---|---|
| CORE | base_page, custom_footer (merchant shell) |
| ORDR | order_page, order_tile, gen_qr (direction reversed: the stall scans) |
| MENU | product_list_page, add_product_page, product_item |
| STOR | view_profile_page, custom_checkbox_days |
| DASH | menu_page (its charts were sample data) |
| PROF | profile_page, renew_password |

### phase (AdminFuel), agreed 2026-12-03
The admin dashboard is a **Filament** panel inside `backend/` at `/admin` (session login, Playwright-tested). It replaces the legacy Blade admin.
| Phase | Name | Covers |
|---|---|---|
| P1 | Accounts | panel, admin login, admins (super admin manages admins), partners + their shop by invite link, students (deactivate/reactivate), audit log, CSV export of these tables |
| P2 | Catalogue | shops (activate, view hours/pause), foods (hide/restore), tags (rename/merge/delete), ratings (hide/unhide), editable FAQ served to the app |
| P3 | Orders | order search and detail, full refund through the payment gateway (new status `refunded`), orders CSV |
| P4 | Dashboard | platform-wide sales, orders, active stalls and students, per-stall breakdown (real data only) |

Decisions: new admins and partners get a one-time set-password invite link, never a default or admin-typed password. Payment types and the legacy 5% "profit" figure are dropped.

### module (AdminFuel)
| Module | Legacy source (`legacy/studyfuel-laravel`) |
|---|---|
| CORE | layouts, auth (panel, login, nav) |
| ADMN | admins views, AdminController |
| PART | partners views, PartnerController (account + shop) |
| STUD | members views, MemberController |
| AUDT | none (new: audit log) |
| SHOP | partners views (shop status, hours) |
| FOOD | products views, ProductController |
| TAG | none (new: tag cleanup) |
| RATE | RatingController (was a stub) |
| FAQ | none (new: editable FAQ) |
| ORDR | orders views, OrderController (was view only) |
| PAY | none (new: refunds) |
| DASH | dashboard views, DashboardController |
