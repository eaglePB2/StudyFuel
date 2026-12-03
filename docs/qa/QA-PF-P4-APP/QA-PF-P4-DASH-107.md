---
issue_id: "QA-PF-P4-DASH-107"
name: Shell, routes and Orders have no regressions
type: Verification
status: Closed
module: "DASH"
---
### git diff of app_router.dart, routes.dart, merchant_shell.dart and merchant_shell_test.dart; full flutter test.
> [!check]  Detailed Verification
> - **Test Case:** Five tabs in order Orders, Menu, Sales, Store, Profile (asserted from NavigationBar.destinations); Store and Profile routes and back-to-Orders behaviour retained; reviews route pushed over the shell. Orders and pause-chip tests unchanged and pass.
> - **Result:** Conforms.
> - **Conclusion:** 
