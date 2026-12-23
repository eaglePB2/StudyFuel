---
issue_id: "SF-P4-CHKO-148"
name: "Unique payments order_id migration"
type: "Verification"
status: "Closed"

module: "CHKO"
github_issue: "None"
---
# The unique index on payments.order_id is added safely, fails loud on duplicates and reverses cleanly.

**Test case:** database/migrations/2026_12_16_100000_make_payments_order_id_unique.php: up() lists duplicate order ids and throws RuntimeException before touching the schema; down() drops the index. Only one code path creates a payment per order (OrderController.php:94, DemoRefundedOrder.php:58).

**Result:** OrderSchemaTest 'refuses a second payment for one order' and PaymentMigrationsTest (down, insert two, up throws naming the order id) pass; RefundSchemaTest demo idempotency still passes.

**Conclusion:** Correct; one payment per order is also what Order::payment() (hasOne) already assumed.
