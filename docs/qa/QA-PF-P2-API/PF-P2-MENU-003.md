---
issue_id: "PF-P2-MENU-003"
name: Stale image_path after food delete
type: Wishlist
status: Closed
severity: Low
module: "MENU"
---
### After DELETE the food row keeps image_path pointing at a file that was just deleted.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data hygiene (Should-fix, non-blocking)
> - **Observation:** PartnerFoodController.php:89-91 deletes the file, then soft-deletes without nulling image_path. Probe: image_path is still 'foods/9f1c...e2.jpg' on the trashed row.
> - **Root Cause:** destroy() only deletes the file.
> - **Impact:** A future path that builds an image_url from a trashed food (OrderItem::food is withTrashed) would emit a 404 URL. No response does so today.
> - **Action Items:**
>   - [ ] `Backend`: Set image_path to null in the same update as the soft delete, and delete the file after the row is saved.
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** PartnerFoodController.php:90-93 deletes the file, sets image_path to null, then soft-deletes. Test 'removes the image file when the food is deleted' (MenuImageTest.php:~119-125) asserts the file is missing and Food::withTrashed()->image_path is null; the null assertion fails without the fix. Closed on the manager's instruction as well.
> - **Sign-off:** 
