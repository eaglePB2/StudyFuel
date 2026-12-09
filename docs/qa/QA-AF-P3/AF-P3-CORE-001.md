---
issue_id: "AF-P3-CORE-001"
name: No axe coverage for Orders
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### The Orders list, view page and refund modal have no axe accessibility test yet.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** e2e/admin has only af-p1-accounts.spec.ts and af-p2-catalogue.spec.ts; no spec covers /admin/orders, the view page or the Refund modal, in light or dark mode.
> - **Root Cause:** The spec assigns Playwright and strict axe to e2e-tester after QA PASS; the backend session did not add it.
> - **Impact:** Contrast or label problems on the new screens (status badge, warning colour, modal textarea) cannot be ruled out; AF-P1 and AF-P2 both had contrast bugs from Filament defaults.
> - **Action Items:**
>   - [ ] `Backend`: None.
>   - [ ] `Frontend`: None. e2e-tester adds an axe step per af-p3-orders.md (list, view, modal, light and dark).
