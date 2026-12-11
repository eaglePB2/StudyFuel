---
issue_id: "SF-P1-CORE-032"
name: Guards refuse unsafe runs
type: Verification
status: Closed
module: "CORE"
---
### The command refuses without APP_ENV local, the flag, or a valid state.
> [!check]  Detailed Verification
> - **Test Case:** Static read of `DemoFootage.php:36-55` plus `DemoFootageTest.php:157-170`.
> - **Result:** Refuses (exit 1) with flag 0, with env testing, for s99, and without the footage student; checks happen before any write. Parent ran the Demo test: 5 passed.
> - **Conclusion:** Verified for non-base states; see SF-P1-CORE-030/031 for hardening.
