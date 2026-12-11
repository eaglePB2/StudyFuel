---
issue_id: "AF-P4-CORE-001"
name: No axe coverage for Dashboard
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### The dashboard (cards, chart, window switcher, stalls table) has no axe accessibility test yet.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** e2e/admin has af-p1, af-p2 and af-p3 specs only; nothing covers /admin as the Dashboard in light or dark mode.
> - **Root Cause:** The spec assigns Playwright and strict axe to e2e-tester after QA PASS; the backend session did not add it.
> - **Impact:** Contrast of the Stat description colours (success/danger on cards), the segmented switcher, the chart canvas alternative and the table cannot be ruled out; earlier AdminFuel phases had contrast bugs from Filament defaults.
> - **Action Items:**
>   - [ ] `Backend`: None.
>   - [ ] `Frontend`: None. e2e-tester adds a strict axe step per af-p4-dashboard.md (all four windows, light and dark, chart text alternative, switcher names).
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `e2e/admin/af-p4-dashboard.spec.ts:448-460` (test 9) scans the dashboard for every window, light and dark. Not re-run in this audit.
> - **Sign-off:** 
