---
issue_id: "PF-P1-ORDR-112"
name: Advance double-tap guard and 422 refresh
type: Verification
status: Closed
module: "ORDR"
---
### A second tap is ignored while in flight; invalid_transition reloads the list.
> [!check]  Detailed Verification
> - **Test Case:** Read partner_orders_providers.dart:37-61; tests merchant_orders_screen_test.dart:198-258.
> - **Result:** The in-flight id set is checked and updated synchronously (:46-47), the button shows loading, the finally removes the id guarded by ref.mounted (:59); invalid_transition refreshes the active list and answers 'Order already moved on' (:56-57; snackbar at screen :72).
> - **Conclusion:** Correct.
