---
issue_id: "SF-P3-CORE-112"
name: Routes and redirect rules are correct
type: Verification
status: Closed
module: "CORE"
---
### The new routes are student-gated, deep-linkable and pushed over the shell.
> [!check]  Detailed Verification
> - **Test Case:** Read app_router.dart, redirect.dart, routes.dart and router_test.dart; removed the /search clause in redirect.dart as a mutation.
> - **Result:** /search, /merchants/:id and /foods/:id are top-level routes beside the shell (pushed over it, no PopScope on them). Signed-out goes to login, unverified to verify, merchant and admin are sent away, students stay. /merchants/3 does not collide with the /merchant prefix. The mutation made router_test fail.
> - **Conclusion:** Gating is correct and tested; only the bare-prefix edge case is logged as SF-P3-CORE-103.
