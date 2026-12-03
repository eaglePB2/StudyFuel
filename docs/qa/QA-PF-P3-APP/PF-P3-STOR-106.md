---
issue_id: "PF-P3-STOR-106"
name: Four-tab merchant shell
type: Verification
status: Closed
module: "STOR"
---
### The merchant shell has four tabs Orders, Menu, Store, Profile and the router refresh rule is untouched.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_shell.dart, app_router.dart:165-190, routes.dart:42-48 and the diff; ran merchant_shell_test.dart.
> - **Result:** Store branch added between Menu and Profile (app_router.dart:182-184); /merchant/store/hours is a pushed route under the /merchant prefix (redirect.dart:38 guards it). The refresh listenable and redirectInputsChanged lines (app_router.dart:49-57) are not in the diff.
> - **Conclusion:** Matches the contract and project rules.
