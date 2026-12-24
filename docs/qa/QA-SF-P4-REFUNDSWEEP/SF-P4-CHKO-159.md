---
issue_id: "SF-P4-CHKO-159"
name: "Eligibility query is correct"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The eligibility query selects only dead, unrefunded Stripe orders inside the window.

**Test case:** Read SweepLatePayments.php:35-44 and ran the "ignores live, paid, admin-refunded and already refunded orders, other drivers, and orders past the window" test.

**Result:** Pending, paid, admin-refunded, refunded, PayPal and 3-day-old orders are all skipped. `coalesce(payload->>'status','')` handles a null payload; `payments.payload` is `jsonb` (create_orders_tables migration:45). The unqualified `payload` resolves to the `payments` subquery. A Stripe `expired` session is dropped after one look (test "stops asking once Stripe says it expired").

**Conclusion:** Works as stated. Starvation under persistent failures is a separate Wishlist (SF-P4-CHKO-154).
