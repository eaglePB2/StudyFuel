---
issue_id: "PF-P2-MENU-105"
name: Delete of a deleted food stays on form
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### A 404 on Delete shows 'no longer exists' but leaves the form open with Delete still available.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** food_form.dart:290-296 maps every ApiException to the banner. For not_found the goal (the food is gone) is already reached.
> - **Root Cause:** No special case for 404 on delete.
> - **Impact:** The stall taps Delete again, gets the same message and must go back by hand; the list row stays until return.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: On not_found treat the delete as done: snackbar and pop (the list refreshes on return).
