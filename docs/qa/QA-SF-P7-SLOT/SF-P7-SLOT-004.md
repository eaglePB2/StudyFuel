---
issue_id: "SF-P7-SLOT-004"
name: Long functions over the 40 line threshold
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### `OrderController::create` and `_Pickup.build` exceed 40 lines.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Refactoring
> - **Observation:** OrderController.php:53-106 (54 lines, pre-existing closure moved and grown by the slot check); checkout_body.dart `_Pickup.build` about 66 lines.
> - **Root Cause:** Slot block added inline.
> - **Impact:** Harder to read; threshold is the PO's call.
> - **Action Items:**
>   - [ ] `Backend`: Extract the slot check into a helper (reserveSlot) and the slot/gateway steps.
>   - [ ] `Frontend`: Split `_Pickup` into notice, mode choice and grid parts.
