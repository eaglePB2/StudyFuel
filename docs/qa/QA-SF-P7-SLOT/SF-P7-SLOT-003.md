---
issue_id: "SF-P7-SLOT-003"
name: Own pending order hides its slot
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### The quote counts the student's own unpaid order as taking a place, so a slot can show Full to the student who holds it.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Edge case
> - **Observation:** PickupSlots.php:98-104 `occupying` has no user filter; `listing` (:81-95) does not exclude the asking student. Create itself does free the place (replace test, PickupSlotsTest.php:153).
> - **Root Cause:** Quote is user-agnostic.
> - **Impact:** With capacity 1 and a student who backed out of PayPal, the slot is shown Full for up to the order TTL although create would accept it. Rare at the default capacity 10.
> - **Action Items:**
>   - [ ] `Backend`: Exclude the caller's uncaptured pending orders in `listing`.
>   - [ ] `Frontend`: None
