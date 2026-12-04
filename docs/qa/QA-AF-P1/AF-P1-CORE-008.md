---
issue_id: "AF-P1-CORE-008"
name: No axe coverage of admin screens yet
type: Wishlist
status: Open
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
