---
issue_id: "PF-P1-ORDR-109"
name: One handover path for all callers
type: Verification
status: Closed
module: "ORDR"
---
### Scanner, typed code and integration test share handoverSubmitProvider.
> [!check]  Detailed Verification
> - **Test Case:** Traced merchant_scan_screen.dart:90 and :102 and partner_orders_flow_test.dart:98 to handover_submit.dart:18-33.
> - **Result:** All three call the same function; it never throws (ApiException becomes HandoverFailed) and reloads both lists unless 404. merchant_scan_screen_test.dart:121-170 covers token submit and no double submit.
> - **Conclusion:** Shared as required.
