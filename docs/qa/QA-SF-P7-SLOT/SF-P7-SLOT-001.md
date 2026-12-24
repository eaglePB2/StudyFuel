---
issue_id: "SF-P7-SLOT-001"
name: Merchant lock held over gateway call
type: Wishlist
status: Closed
severity: Medium
module: "SLOT"
---
### The merchant row stays locked FOR UPDATE while the PayPal order is created, so slotted checkouts serialise per stall and block other inserts.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Concurrency / performance
> - **Observation:** OrderController.php:68 takes the lock, the transaction ends at :43 after `$gateway->createOrder` (:89). Every insert of an order for that merchant (also ASAP) takes FOR KEY SHARE on the merchants row through the foreign key and waits for it.
> - **Root Cause:** FOR UPDATE conflicts with the key-share lock of FK checks; the external HTTP call runs inside the lock.
> - **Impact:** Each slotted checkout holds up every other checkout of the same stall for one gateway round trip; ASAP is not capped but is slowed. No deadlock found (order user -> order -> merchant -> foods holds in both paths).
> - **Action Items:**
>   - [x] `Backend`: Use `->lock('for no key update')` for the merchant row (still serialises slot checks, does not block FK inserts), or create the gateway order after the slot is reserved and the lock released.
>   - [ ] `Frontend`: None

## History

**Re-audit 2026-12-24 (af69171 plus uncommitted diff):** Closed. OrderController.php:73 now uses lockForNoKeyUpdate(); the transaction stays single so a gateway failure still rolls back the cancelling of the other pending orders. OrderCapture.php:176 stays FOR UPDATE on purpose (no network call in that transaction; it still excludes create). Lock order user, order, merchant, foods unchanged.

**Closed 2026-12-24:** Fixed by the first option in the action item (FOR NO KEY UPDATE); the second option (create the gateway order after releasing the lock) was not taken. Checked by: code reading, PickupSlotsTest 45 passed, full suite 1575 passed 1 skipped (caller's run), report docs/qa/QA-SF-P7-SLOTLOCK/. Not tested: a real two-connection Postgres lock conflict test. Not yet committed or merged.
