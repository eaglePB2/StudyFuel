---
issue_id: "QA-SF-P4-03"
name: Crash before capture id is saved
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### If the process dies after PayPal charges but before `capture_id` is committed, the retry runs the stock/visibility check again and can mark the order failed without reaching the gateway's ORDER_ALREADY_CAPTURED path.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data consistency (narrow window left by CHKO-002)
> - **Observation:** `OrderController.php:121-131` fails the order (`out_of_stock`) when capture_id is null and stock or visibility changed; the gateway call comes after (`:143`). A kill or DB drop between `:143` and the update at `:149` leaves capture_id null with money taken. A concurrent second first-capture also reaches PayPal twice; that case is safe (same PayPal-Request-Id, ORDER_ALREADY_CAPTURED then lookup, `PayPalGateway.php:74-78`).
> - **Root Cause:** Only gateway success is recorded; "attempt started" is not.
> - **Impact:** Very rare (microsecond window); outcome is a charged student with a failed order.
> - **Action Items:**
>   - [ ] `Backend`: Before failing on out_of_stock, look the PayPal order up (GET) and finish as paid if already COMPLETED, or store an "attempting" marker before the gateway call.
>   - [ ] `Frontend`: None
