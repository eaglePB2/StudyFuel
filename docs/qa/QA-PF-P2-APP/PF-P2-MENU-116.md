---
issue_id: "PF-P2-MENU-116"
name: Delete confirm and 422 mapping
type: Verification
status: Closed
module: "MENU"
---
### Delete asks first and field errors land under their fields.
> [!check]  Detailed Verification
> - **Test Case:** Ran the delete and 422 tests in food_form_test.dart; read food_form.dart:207-297.
> - **Result:** The dialog names the food, Cancel does nothing, Delete calls DELETE, pops and shows a snackbar; a failure stays with a banner. 422 errors for name, price_sen, stock and description show under their fields and focus the first one; unknown keys go to the banner; the error clears when the user edits the field.
> - **Conclusion:** Works. The 404-on-delete case is MENU-105.
