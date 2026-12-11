---
issue_id: "AF-P1-CORE-008"
name: No axe coverage of admin screens yet
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### No axe or Playwright spec exists for the panel screens or the invite page.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility coverage
> - **Observation:** No a11y.spec.ts or axe steps cover /admin screens or /invite/{token}. The spec defers Playwright and axe to e2e-tester after QA PASS.
> - **Root Cause:** Not written yet.
> - **Impact:** Serious a11y violations in the invite page or panel would be unseen.
> - **Action Items:**
>   - [ ] `Backend`: After PASS, e2e-tester adds @axe-core/playwright on login, partners, students, admins, audit log and the invite page.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). Axe now covers login, login dark, partner create, the four list pages in light and dark and the invite page: `e2e/admin/af-p1-accounts.spec.ts:415-460` (axeScan helper :122). The only exclusion, `label-content-name-mismatch` on four list pages (:149-154), has a written reason above it (:144-148). Specs not re-run in this audit.
> - **Sign-off:** 
