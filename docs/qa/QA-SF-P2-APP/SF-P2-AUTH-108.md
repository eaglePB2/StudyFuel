---
issue_id: "SF-P2-AUTH-108"
name: Session lifecycle 401, logout, reset
type: Verification
status: Closed
module: "AUTH"
---
### 401 at startup, failed logout and password reset all leave the session in the right state.
> [!check]  Detailed Verification
> - **Test Case:** Read SessionNotifier and its tests: 401 at startup, offline startup, logout with failing call, reset password.
> - **Result:** 401 or deactivated at start clears token and signs out (session_notifier.dart:34-43); offline keeps the token and shows Try again; logout clears token and state in finally even on failure (:88-96); reset clears the local session and goes to login instead of signing in (:76-87).
> - **Conclusion:** Matches the contract.
