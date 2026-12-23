---
issue_id: "SF-P1-CORE-171"
name: "Diagram claims match the code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The new statements in diagrams 02, 04b, 06, 09 and the architecture README are true against the code.

**Test case:** Read `2026_12_16_100000_make_payments_order_id_unique.php`, `PaymentStatus.php`, `docker-compose.yml:45-55`, `routes/console.php`, `ExpireOrders::handle`, `Order::expireIfDue` (line 104) and `scopeExpirable` (line 129), `Order::payment` (hasOne, line 162).

**Result:** `payments.order_id` is unique (migration `up`); `PaymentStatus` has `created`, `captured`, `refunded` only; scheduler runs `php artisan schedule:work` with the healthcheck disabled and builds `./backend` (same image as app); `orders:expire` is `everyMinute()->withoutOverlapping()`; the sweep uses `expirable()` (pending, uncaptured, past `expires_at`) and `expireIfDue` is the lazy backstop. The 1:1 note, "FK · unique" and the status list are right. `docs/api/checkout-v1.md:24` already said the same.

**Conclusion:** No inaccurate claim found. Nit, not logged: the 04b footer still says indexes are not drawn while one unique mark now is.
