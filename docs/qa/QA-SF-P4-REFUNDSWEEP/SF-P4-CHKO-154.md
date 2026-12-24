---
issue_id: "SF-P4-CHKO-154"
name: "Unresolvable orders retried and starve batch"
type: "Wishlist"
status: "Open"
severity: "Medium"
module: "CHKO"
github_issue: "None"
---
# Orders that never resolve are retried every 5 minutes for 3 days and can fill the 100-order batch.

## Summary

### Description

The sweep takes the 100 oldest eligible orders (`orderBy('id')`, `limit(100)`, SweepLatePayments.php:42-43). An order leaves the set only when it is refunded or Stripe reports the session `expired`. Orders whose refund keeps failing, or whose lookup keeps throwing, stay in the set for the whole 3-day window.

### Expected behavior

* A permanently failing order does not delay newer orders.
* A failing order is not retried (and logged) 864 times.

### Actual behavior

* Example: a payment the admin already refunded in the Stripe dashboard (docs/payments/stripe.md tells staff to do this) stays `captured` here. Every run asks Stripe to refund again, Stripe refuses, and `Log::error` is written (OrderCapture.php:138-141).
* With 100 such orders the oldest-first batch never reaches newer paid-late orders.

### Potential Impact

* Real late payments wait while the backlog grows; log noise hides real failures.

### Suggested Action Items

- [ ] `Backend`: Order by least recently tried (or add a `swept_at`/attempt counter), or skip orders that failed N times in a row.
- [ ] `Backend`: Make the refund path treat Stripe's "already refunded" answer as refunded and record it.
- [ ] `Backend`: Add a test with more than 100 eligible orders, the first 100 failing.

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Starvation and retry noise.

**Root cause:** Eligibility has no "tried recently" or "gave up" state; ordering is by id ascending.

**Evidence:**

- Reasoning from SweepLatePayments.php:35-44 and OrderCapture.php:137-141. Not run: the fake cannot answer "already refunded"; no test covers more than 100 orders.

**Not checked:** Stripe's real error for a refund of an already refunded charge.

## History

None.
