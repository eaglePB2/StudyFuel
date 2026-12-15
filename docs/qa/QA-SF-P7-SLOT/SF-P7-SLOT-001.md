---
issue_id: "SF-P7-SLOT-001"
name: Merchant lock held over gateway call
type: Wishlist
status: Open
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
>   - [ ] `Backend`: Use `->lock('for no key update')` for the merchant row (still serialises slot checks, does not block FK inserts), or create the gateway order after the slot is reserved and the lock released.
>   - [ ] `Frontend`: None
