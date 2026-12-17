---
issue_id: "AF-P3-PAY-111"
name: Admin e2e wording change not re-run
type: Wishlist
status: Closed
severity: Low
module: "PAY"
---
### The provider-neutral wording of AF-P3-PAY-110 is in place, but e2e/admin/af-p3-orders.spec.ts was not re-run.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Unverified (environment)
> - **Observation:** Changed: e2e/admin/af-p3-orders.spec.ts:14,270,359 (header, step title 'The provider error is shown', test title 'a paid order without a capture id...'), DemoRefundedOrder.php:20,28, docs/admin/af-p3-orders.md:5. Assertion strings and selectors are untouched (diff read). e2e/admin has no node_modules and npm ci needs PO approval, so the run is unverified. Remaining PayPal mentions in these files are about the PayPal gateway itself (docs lines 26, 34-37, 119, 142) and correct. AF-P3-PAY-110 can be closed once the spec is run.
> - **Root Cause:** Environment: dependencies not installed.
> - **Impact:** None expected (titles only).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Run the spec after approved install; then close AF-P3-PAY-110 and this item.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Spec run by the task session: af-p3-orders.spec.ts 6/6 passed on its stack. Scenario 4's expected CSV header was stale since AF-P5 added 'Pickup at'; the spec now includes that column (e2e/admin/af-p3-orders.spec.ts, added line near 310). Screenshot baselines e2e/admin/screens/af3-*.png were regenerated (8 modified PNGs in the diff): not reviewed visually by QA. Not re-run by QA.
> - **Sign-off:**
