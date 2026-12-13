# Wishlist sweep 2026-12: remaining backend items

Reaudit of `docs/qa/wishlist-sweep-2026-12.md` (backend half), 2026-12-10. Scope: items whose code lives in `backend/`, `e2e/` or `docs/api`. Spec: `wishlist-sweep-2026-12.md`.

| Result | Count |
|---|---|
| Fixed by a sweep commit (finding set to Closed, callout Status: Fixed) | 14 |
| Closed by evidence (already fixed, file:line read) | 12 |
| Still open in backend scope (listed below; includes SF-P4-CHKO-001, deferred) | 42 |
| Out of scope: app items, left to the app session | 57 |
| Ambiguous, left open and counted as app: SF-P1-CORE-012 (`app/integration_test/support/helpers.dart`) | 1 |

Fixed by commit: SF-P4-CHKO-006 (58a8ce0), AF-P2-CORE-004 (c9ad6eb), AF-P1-CORE-010 (4b36bee), AF-P3-PAY-002 (e018a76), AF-P2-SHOP-003 (8d4b777), AF-P4-DASH-003 (e5a4e08), SF-P6-PROF-009 (44cf385), AF-P3-ORDR-004 (1ee0c15, docs), AF-P4-DASH-004 (e65b150), SF-P1-CORE-022 (404384f, config).
Sweep 2 (2026-12-13, audit in `QA-SF-P4-SWEEP2/`): SF-P4-CHKO-002 (d726e9d), QA-SF-P1-01 (12b2e44), SF-P2-AUTH-006 (81c20dc), PF-P3-STOR-001 (60c625c). SF-P4-CHKO-001 is partly fixed: the missing-captures half is fixed in 5b73aa8; the PENDING half is deferred, needs option (a), PaymentStatus::Pending + reconcile; blocked on a working PayPal sandbox. SF-P4-CHKO-003 (request-id check) also needs the sandbox. New from the sweep 2 audit: QA-SF-P4-01 (Bug, fixed by 6ca056d), QA-SF-P4-02 to 05 (wishlist).
Closed by evidence: SF-P4-CART-007, AF-P1-STUD-006, AF-P1-AUDT-003, AF-P1-CORE-008, AF-P2-CORE-007, AF-P3-CORE-001, AF-P4-CORE-001, SF-P5-ORDR-117, SF-P5-ORDR-003, SF-P5-ORDR-012, SF-P1-CORE-023, PF-P1-ORDR-001.

Not closed although the sweep plan listed it as known fixed: **SF-P3-FOOD-002**. Backend still sends `rating.average` 3.0 as JSON `3` (checked: `json_encode((float) 3)` gives `3` here), and `docs/api/browse-v1.md` has no note. The app already tolerates it (`app/lib/features/browse/data/food_rating.dart:9` reads `num`), so impact is nil; only the doc line is missing.

Effort: S under 1 h, M 1 to 3 h, L more. Ranked by user impact (money and security first, then data errors, then dev/doc/test debt).

## Ranked list

| # | ID | One line | Effort | Where |
|---|---|---|---|---|
| 1 | SF-P4-CHKO-002 | FIXED (d726e9d) | - | `backend/app/Http/Controllers/Checkout/OrderController.php:122-139` |
| 2 | SF-P4-CHKO-001 | DEFERRED, PENDING half only (missing-captures half fixed in 5b73aa8): needs option (a), PaymentStatus::Pending + reconcile; blocked on a working PayPal sandbox. Today PENDING answers 422 payment_declined, the order is not failed and may expire while money settles. | M | `backend/app/Payments/PayPalGateway.php:119-122` |
| 3 | SF-P2-AUTH-006 | FIXED (81c20dc) | - | `backend/app/Providers/AppServiceProvider.php:63-64`, `backend/routes/api.php:40` |
| 4 | QA-SF-P1-01 | FIXED (12b2e44) | - | `backend/database/seeders/DatabaseSeeder.php:15-35` |
| 5 | PF-P3-STOR-001 | FIXED (60c625c) | - | `backend/app/Http/Requests/Partner/StorePauseRequest.php:13` |
| 6 | SF-P4-CHKO-004 | Return/cancel URLs are built from the Host header; no trusted hosts or proxies outside local. | M | `backend/app/Payments/PaymentUrls.php:15,20`, `backend/bootstrap/app.php` |
| 7 | SF-P4-CHKO-005 | Order and food row locks are held while waiting on PayPal (up to about 30 s); no lock timeout. | M | `backend/app/Http/Controllers/Checkout/OrderController.php:107-122`, `backend/app/Payments/PayPalGateway.php:150` |
| 8 | SF-P4-CHKO-009 | Two simultaneous POST /orders by one student can both stay pending. | S | `backend/app/Http/Controllers/Checkout/OrderController.php:39-42` |
| 9 | SF-P4-CHKO-003 | Same `PayPal-Request-Id` for create, capture and lookup; confirm in sandbox, else suffix capture. Needs a working PayPal sandbox. | S | `backend/app/Payments/PayPalGateway.php:143` |
| 10 | SF-P6-PROF-003 | Password change uses `currentAccessToken()->id`: 500 for a cookie session after the password changed. | S | `backend/app/Http/Controllers/Profile/ProfileController.php:29` |
| 11 | SF-P2-AUTH-007 | A concurrent duplicate register hits the unique index as a 500 (no 422 mapping). | S | `backend/app/Http/Controllers/Auth/AuthController.php:22-30` |
| 12 | PF-P2-MENU-012 | NUL byte in food name/description is accepted and stored cut at the NUL. | S | `backend/app/Http/Requests/Partner/FoodRequest.php:18-19` |
| 13 | PF-P3-STOR-003 | Same NUL-byte truncation for shop name, description, address. | S | `backend/app/Http/Requests/Partner/StoreRequest.php:16-18` |
| 14 | PF-P3-STOR-002 | Shop name is unique only in the request; two concurrent renames can both pass (no unique index). | M | `backend/app/Http/Requests/Partner/StoreRequest.php:31-39` |
| 15 | QA-SF-P1-02 | Postgres, Adminer, Mailpit UI and app ports published on all interfaces with trivial credentials. | S | `docker-compose.yml:8,35,48,54` |
| 16 | AF-P2-SHOP-005 | Shops 'Paused' cell shows 'Until 14:30' with no date for a pause ending tomorrow. | S | `backend/app/Filament/Resources/Shops/ShopResource.php:150` |
| 17 | AF-P2-FAQ-006 | Concurrent FAQ create/delete gives duplicate positions or a raw FK error. | S | `backend/app/Services/Admin/Faq.php:23-24,37` |
| 18 | AF-P1-ADMN-012 | Two super admins deactivating each other at once surfaces a Postgres deadlock as a generic error. | S | `backend/app/Filament/Support/AccountActions.php:27-35`, `backend/app/Services/Admin/Accounts.php:204,218` |
| 19 | SF-P3-MRCH-003 | No DB CHECK for `closes_at > opens_at`, break rules, or `rating_average` 0 to 5. | S | `backend/database/migrations/2026_11_29_100100_create_merchant_hours_table.php:24`, `..._100200_create_foods_table.php:27-29` |
| 20 | AF-P3-ORDR-003 | Student's collected count drops when an order is later refunded (product decision needed). | S | `backend/app/Filament/Resources/Students/StudentResource.php:39` |
| 21 | AF-P2-TAG-002 | Tags table has no 'created' column (no timestamp in the data model); amend spec or add a nullable column. | S | `backend/app/Filament/Resources/Tags/TagResource.php:40-44` |
| 22 | AF-P1-CORE-014 | Filament gray-400 placeholders and icons under contrast (kit); deactivate modal not scanned in dark. | M | `e2e/admin/af-p1-accounts.spec.ts:428-470` (Filament kit for the colours) |
| 23 | AF-P1-CORE-110 | The 'invite-dark' axe scan repeats the light scan: the invite page has no dark styling and nothing asserts dark. | S | `e2e/admin/af-p1-accounts.spec.ts:455-461`, `backend/resources/views/invite/show.blade.php` |
| 24 | AF-P1-AUDT-007 | Audit log is immutable in the model only, not in Postgres (no trigger). | M | `backend/app/Models/AdminAuditLog.php:16-17` |
| 25 | AF-P1-STUD-005 | CSV export test never reads the file body or exports the formula-looking name. | S | `backend/tests/Feature/Admin/CsvExportTest.php:29-40` |
| 26 | SF-P4-CHKO-006 (residual) | `paypal` with empty client id/secret fails only at first call; capture does not refuse when `payment.driver` differs from the active driver. Item closed for the sweep scope; this is the leftover. | S | `backend/app/Providers/PaymentServiceProvider.php:21-25`, `OrderController.php:122` |
| 27 | SF-P4-CHKO-008 | README has no Checkout/PAYMENT_DRIVER section. | S | `backend/README.md` (none), `.env.example:65` |
| 28 | SF-P3-MENU-004 | README still says no route needs `verified`. | S | `backend/README.md:77` |
| 29 | PF-P3-STOR-004 | `browse-v1.md` and `checkout-v1.md` lack `merchant_paused`, `is_paused`, `paused_until`. | S | `docs/api/checkout-v1.md:32,63`, `docs/api/browse-v1.md` |
| 30 | SF-P6-PROF-002 | The 16 MP / 8000 px avatar limit is not in the contract. | S | `docs/api/profile-v1.md`, `backend/app/Http/Requests/Profile/AvatarRequest.php:12-16` |
| 31 | SF-P5-ORDR-011 | Malformed dev-hook code gives an HTML 404 while the doc says errors are always JSON. | S | `docs/api/orders-v1.md:103,107`, `backend/routes/web.php:28` |
| 32 | SF-P3-FOOD-002 | Whole-number rating is sent as `3`; add one doc line (app already copes). | S | `backend/app/Http/Resources/FoodSummaryResource.php:28`, `docs/api/browse-v1.md:41` |
| 33 | SF-P1-CORE-011 | README does not say the browse integration test needs `BrowseDemoSeeder` run the same day. | S | `backend/README.md:109-114` |
| 34 | PF-P3-STOR-005 | Throttles tested by middleware name only; PATCH, hours, pause share one bucket. | S | `backend/app/Providers/AppServiceProvider.php:85`, `backend/tests/Feature/Partner/StoreTest.php:51-61` |
| 35 | PF-P1-ORDR-002 | No test that handover/advance take a row lock. | S | `backend/app/Models/Order.php:76-100` |
| 36 | PF-P4-DASH-001 | No test pins that a deactivated shop still sees its own sales. | S | `backend/tests/Feature/Partner/DashboardTest.php` |
| 37 | SF-P5-FOOD-001 | Rating row lock has no test. | S | `backend/app/Http/Controllers/Orders/RatingController.php:40` |
| 38 | SF-P3-MENU-005 | RoleTest lost exact account counts; two assertions cannot fail. | S | `backend/tests/Feature/RoleTest.php:39-52`, `Browse/MerchantsTest.php:112`, `Browse/SeederTest.php:28` |
| 39 | SF-P3-MRCH-015 | Query-count cap is 15 against a real count of 6. | S | `backend/tests/Feature/Browse/MerchantsTest.php:145`, `FoodsTest.php:293` |
| 40 | PF-P4-DASH-003 | Partner demo seeder still calls `mt_srand` and makes empty orders when a shop has no foods (the AF-P4 fix did not touch it). | S | `backend/database/seeders/PartnerSalesDemoSeeder.php:50` |
| 41 | SF-P5-ORDR-002 | A frozen migration calls `App\Models\Order::newPickupToken()`. | S | `backend/database/migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php:29` |
| 42 | AF-P3-CORE-005 | Refund migration `down()` turns refunded orders into collected (declared shortcut). | S | `backend/database/migrations/2026_12_09_100000_add_order_refunds.php:38` |
| 43 | AF-P1-CORE-009 | Admin CSV export loads all rows in memory (declared limit about 50k). | M | `backend/app/Filament/Support/AccountActions.php:117-118` |
| 44 | PF-P4-DASH-002 | Partner CSV export holds the whole window in memory (declared limit 30 days of one stall). | M | `backend/app/Http/Controllers/Partner/PartnerDashboardController.php:38` |
| 45 | AF-P4-DASH-002 | StallsTable is unpaginated (declared limit a few hundred shops). | S | `backend/app/Filament/Widgets/StallsTable.php:69` |
| 46 | AF-P1-ADMN-011 | Panel session sweep works only with the database session driver (declared). | S | `backend/app/Services/Admin/Accounts.php:231-233` |
| 47 | PF-P2-MENU-004 | 16 MP image cap tied to the 128M memory limit (declared). | S | `backend/app/Services/ImageService.php:12` |

(Rows 1, 3, 4 and 5 are fixed by sweep 2 and kept for history. 47 rows because SF-P4-CHKO-006's residual is listed once above although its finding is Closed; the open findings are rows 2, 6 to 25 and 27 to 47 = 42.)

## Edge cases found while reviewing the sweep commits (none is a bug)
- Refunds: `Refunds` takes the gateway in its constructor and `ViewOrder.php:32` resolves it inside the action. In production with no `PAYMENT_DRIVER`, an admin's Refund click now throws PaymentGatewayException, which `AccountActions::guard` does not catch (only AccountRuleException). The same already happened for a PayPal transport error. Fails closed, but the admin sees a generic error: wishlist, S.
- Hidden-food capture answers `out_of_stock` ("out of stock. You were not charged."), as the sweep row allowed. A food the partner soft-deleted while the order waited still captures (the check uses `withTrashed()`, fix 4cac742; the full suite caught this regression in c9ad6eb, `MenuSoftDeleteTest` proves it).
- No queued job, console command or scheduler resolves the gateway (grep of `app/`: only OrderController and Refunds), so nothing else throws at boot when the driver is unset. The singleton is lazy.
- `.env.example:65` still has `PAYMENT_DRIVER=fake`, which is right for local; a production `.env` copied from it would be refused with a 502 and a logged config error, as intended.
