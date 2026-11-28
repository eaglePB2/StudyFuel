---
issue_id: "SF-P2-AUTH-107"
name: Redirect matrix and no loops
type: Verification
status: Closed
module: "AUTH"
---
### The redirect matrix covers every session state without loops.
> [!check]  Detailed Verification
> - **Test Case:** Traced redirectFor (redirect.dart:17-38) for loading, startup error, signed out, unverified student, verified student, merchant and admin across every route.
> - **Result:** Each state has a fixed destination that returns null on itself, so no loop; signed-out may stay on login/register/forgot/reset; unverified student pinned to /verify; roles confined to their shell. router_test.dart covers it.
> - **Conclusion:** Works as designed. Role checks stay on the server; the app only picks a shell.
