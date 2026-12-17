---
issue_id: "PF-P1-ORDR-003"
name: Tests fail without the fix
type: Verification
status: Closed
module: "ORDR"
---
### The new tests really detect the bug.
> [!check]  Detailed Verification
> - **Test Case:** Temporarily removed all crossAxisAlignment.stretch lines from paged_list_view.dart only, ran merchant_orders_screen_test and orders_screen_test, then restored the file.
> - **Result:** 2 failed: 'pill stays centred while History loads, empty, and with data' (merchant) and 'pill stays centred and the skeleton is visible while loading' (student). Error-state and data-state tests still pass (guard tests).
> - **Conclusion:** Regression tests are valid. File restored; analyze clean.
