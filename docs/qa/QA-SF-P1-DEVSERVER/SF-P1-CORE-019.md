---
issue_id: "SF-P1-CORE-019"
name: Helpers do not mask failures
type: Verification
status: Closed
module: "CORE"
---
### pumpUntil*, tapOn and awaitCode fail loudly with no retry or blind sleep around server calls.
> [!check]  Detailed Verification
> - **Test Case:** Code read of app/integration_test/support/helpers.dart, auth_flow_test.dart, browse_flow_test.dart; grep for secrets and legacy.
> - **Result:** pumpUntilFound throws with the on-screen text (helpers.dart:70-83); pumpUntilGone throws; tapOn waits for the keyboard with a 5 s deadline, uses the topmost match and throws on a missed tap; awaitCode polls Mailpit every 500 ms against a 20 s deadline and throws. No retry wrappers, no swallowing catch. Only test-password literals; nothing from legacy/.
> - **Conclusion:** Helper design is honest; the defects found are logged separately (SF-P1-CORE-012, SF-P1-CORE-013).
