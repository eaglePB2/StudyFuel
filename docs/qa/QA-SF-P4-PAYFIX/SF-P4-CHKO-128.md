---
issue_id: "SF-P4-CHKO-128"
name: Stripe calls inside the order row lock
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### refundIfPaid holds a DB transaction and the order row lock while it calls Stripe (retrieve, then refund).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Performance / lock duration
> - **Observation:** OrderCapture.php:117-150: the lockForUpdate transaction wraps gateway->capture() and gateway->refund(), each an HTTP call (max_network_retries 1, up to tens of seconds when Stripe is slow). The order row stays locked, so a concurrent cancel, expiry sweep or admin action on the same order waits. No deadlock found: this path locks only the order row; capture's first transaction (user, order, merchant, foods) commits before it; OrderController::create takes user then order, same direction.
> - **Root Cause:** Serialisation was chosen over an in-flight marker.
> - **Impact:** Rare (dead orders only) and bounded by the HTTP timeout, hence Low.
> - **Action Items:**
>   - [ ] `Backend`: Optional: do the Stripe call outside the transaction and re-lock to save the result, relying on the refund idempotency key.
>   - [ ] `Frontend`: None
