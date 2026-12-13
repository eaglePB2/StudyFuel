# AF-P3 Orders: implementation notes

How the backend and panel half of the Orders slice is built. The behaviour is in `af-p3-orders.md`; the API changes are in `docs/api/orders-v1.md`, `partner-orders-v1.md` and `partner-dashboard-v1.md`. The Flutter changes are not covered here.

## Run it
```
docker compose exec app php artisan migrate     # 2026_12_09_100000_add_order_refunds: refunded status, refund columns, capture_id + backfill
```
Tests: `docker compose exec app php -d memory_limit=1G vendor/bin/pest --compact tests/Feature/Orders tests/Feature/Admin/OrdersScreenTest.php` (the whole suite takes about 17 minutes).

## Demo data and the failure trigger (local and testing only)
```
php artisan studyfuel:demo-refunded-order                  # SF-DEMRFD: a refunded order of student@studyfuel.test at Kopi Corner (demo); idempotent
php artisan studyfuel:demo-refunded-order --refundable     # a new paid, captured order the panel can refund
php artisan studyfuel:demo-refunded-order --refundable --fail   # same, but its refund fails (code SF-FAILnn)
```
- Needs `php artisan db:seed`. Registered only in `local` and `testing` (like `studyfuel:demo-admin-hide`). No audit entry (no admin signed in). The reason is "Demo: the stall ran out of rice".
- **FakeGateway failure trigger**: `FakeGateway::refund()` fails for an order whose code starts with `SF-FAIL`, but only when `AppServiceProvider::devCommandsEnabled` (local/testing). The code generator has no letter I, so a real order never matches. Tests can also set `FakeGateway::$failRefunds = true` (reset it in `afterEach`).

## How it fits together
- **`App\Services\Admin\Refunds::refund(Order, reason)`** is the one place. Transaction, `lockForUpdate` on the order, refusal "This order can't be refunded", then the gateway call under the lock, then the writes, restock, audit `order.refunded` (`code`, `amount_sen`, `previous_status`, `restocked`) and the queued `OrderRefunded` mail (after commit). A failed gateway call throws `AccountRuleException` before any write, so nothing changes. A second refund is refused by the status.
- **`PaymentGateway::refund(Payment, reason): RefundResult`**. PayPal: `POST /v2/payments/captures/{capture_id}/refund`, body only `note_to_payer` (255 chars), header `PayPal-Request-Id: refund-{code}`; `COMPLETED` and `PENDING` are success. Admin-visible errors are fixed strings; details go to the log without credentials.
- **`refunded` stays out of `OrderStatus::chain()`**, so every chain filter (stall queue, advance, handover, sales, CSV) already excludes it. Only the history lists and the stall's order detail add it. Handover of a refunded order is the usual 404 `not_found`. Capture now stores `capture_id` (`CaptureResult::$captureId`).
- **Panel**: `OrderResource` (group **Sales**), list + view page, no create/edit/delete. It reuses `CataloguePolicy` (look + `manage` + `export` for every admin); `Order` is registered with it. The Refund action is on the view page header (`ViewOrder`). The export is `AccountActions::exportCsv('orders', ...)`; audit entry `export.orders`. The audit table now labels an order subject by its code.
- **Order and student links**: the shop link opens the Shops table searched by the shop name (`?tableSearch=`), because the shop has no view page. The student link opens the AF-P1 student page. The Student column shows the `reviewerName()` form; search covers the student's name and email.

## Spec notes and deviations
- `orders_pickup_token_check` is unchanged: it only demands a token for paid to collected, so a refunded order may already keep its token.
- History order for student and stall: `coalesce(refunded_at, collected_at)` descending.
- Stall `GET /partner/orders/{id}` now also answers for a refunded order (needed to open it from History); advance and handover do not.
- `orders_collected` (`ProfileController::stats`) and the admin "Orders collected" count (student table, page, CSV) both use `Order::pickedUp()` (`Order.php:123-128`): status `collected`, or `refunded` with `collected_at` set. A refund after pickup keeps the order counted; a refund before pickup does not (PO decision, 2026-12-13).
- The migration's `down()` turns refunded orders back into `collected` and refunded payments into `captured` (not reversible in spirit).
- Not done here (out of backend scope): Flutter app changes, Playwright and axe runs.
- Orders search (e2e): a `users ->> text` SQL error seen in the browser could not be reproduced in code. The Livewire/Pest search test already passes on Postgres for code, student name, email and shop, so the dev server had stale code (opcache `validate_timestamps=0` in `zz-dev.ini`: restart the `app` container after editing PHP). After a restart, e2e search works.
- Orders Filter button: with the default status filter the badge shows "1" while the accessible name was "Filter" (axe label-content-name-mismatch); `OrderResource` now names it "N active filters".
