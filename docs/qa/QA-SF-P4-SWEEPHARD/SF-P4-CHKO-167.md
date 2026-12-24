---
issue_id: "SF-P4-CHKO-167"
name: "Ordering and updated_at touch are safe"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The least-recently-looked-at ordering cannot starve a resolvable order, race into a wrong status, or touch a row that matters.

**Test case:** Read SweepLatePayments.php:36-66; `payments.order_id` is unique (migration), so the ordering subquery returns one row per order; `Order::payment` is `hasOne`.

**Result:** The touch updates only `updated_at` through the query builder (no status, no events), so it cannot overwrite a concurrent refund's columns. A webhook or capture that refunds between `refundIfPaid` and the touch only gets its `updated_at` bumped on a row that has left the set. Orders never looked at carry their creation time, so they sort ahead of looked-at ones; a fresh late payment waits at most backlog/100 runs (5 minutes each). The backlog is small in practice because the stored Stripe status `expired` removes an order after its first look. Test: 100 stuck + 1 late, the late one is refunded on run 2; session mutation removing the orderBy makes it fail.

**Conclusion:** Verified. The delay for a very large backlog is a design trade-off, not a bug.
