---
issue_id: "AF-P1-ADMN-004"
name: Vacuous test: never prints a token
type: Wishlist
status: Closed
severity: Medium
module: "ADMN"
---
### The make-admin 'never prints a token' test checks the wrong token, so it cannot fail.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** MakeAdminTest.php:35-41 reads the token of the first invite, then runs the command again (which issues a new token) and asserts the old token is absent from output. Pest also reports the test as risky (no assertions: 1 risky in the Admin run).
> - **Root Cause:** Token read before the second run.
> - **Impact:** A command that printed the new token would still pass.
> - **Action Items:**
>   - [ ] `Backend`: Capture the output of the run that creates the token (or read the token after the run) and assert it is not in that output; use a real expect assertion.
>   - [ ] `Frontend`: None


> [!check] 2026-12-04 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** MakeAdminTest.php:35-43 now reads the token from the captured `InviteNotification` of the run that created it (`$sent->token`), asserts it is a non-empty string, then asserts the second run's output does not contain it. The test makes real assertions and no longer shows as risky.
> - **Sign-off:** 
