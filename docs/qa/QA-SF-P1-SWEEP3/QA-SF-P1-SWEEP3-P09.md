---
issue_id: "QA-SF-P1-SWEEP3-P09"
name: Order lock held during PayPal call
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The new student-row lock lives for the whole POST /orders transaction, including the PayPal createOrder call, and the test does not pin where the lock sits.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Concurrency follow-up to SF-P4-CHKO-009
> - **Observation:** OrderController.php:44 takes the lock, and `$gateway->createOrder` (line 63) runs before the commit. A second POST from the same student therefore waits for a PayPal round trip (up to about 30 s per SF-P4-CHKO-005) with no lock timeout, and any other write to that user row (for example a profile update) waits too. The test at CreateOrderTest.php:174-189 only checks the lock query ran inside some transaction, not before the cancel and insert; moving line 44 below the update would still pass it.
> - **Root Cause:** Locking and the external call share one transaction (the design that makes a gateway failure roll back everything).
> - **Impact:** Low: a double tap on Pay waits instead of failing; worst case a few seconds to the PayPal timeout. No wrong data.
> - **Action Items:**
>   - [ ] `Backend`: Set a short `lock_timeout` or `SET LOCAL` for this transaction (answer 409/429 on timeout), or fold into the CHKO-005 redesign. Strengthen the test to assert the lock precedes the pending-orders UPDATE (query order).
>   - [ ] `Frontend`: None
