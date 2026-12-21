---
issue_id: "SF-P1-CORE-068"
name: AdminFuel Playwright goldens not regenerated
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### `e2e/admin/af-p1-brand.spec.ts` was not run and its AdminFuel logo goldens still show the old lettering.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage gap (open item, known to the brief)
> - **Observation:** The two AdminFuel wordmark files changed (viewBox 65 90 366 69 to 66.3 90.3 363.3 68.4, new lettering). The snapshots in `e2e/admin/af-p1-brand.spec.ts-snapshots/` (`logo-login-*`, `logo-topbar-*`, probably `login-*`, `dashboard-*`) are unchanged from HEAD, so the spec will fail or, per the 1% tolerance history (AF-P1-CORE-117), pass without proving the new logo.
> - **Root Cause:** Spec not run: npm install approval and a worktree stack pending.
> - **Impact:** Until regenerated, the AdminFuel visual and axe checks are unverified for this diff. The viewBox aspect is 5.31 vs 5.30 before, so topbar sizing should not move.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: After install and stack, run the spec with `--update-snapshots` for the logo shots, check the diff by eye, run the axe tests (`-g axe`), commit the goldens.

> [!check] 2026-12-18 Re-Audit 
> - **Status:** Still open (accepted open item)
> - **Resolution:** PO decision 2026-12-18: the spec is deliberately not re-run (no npm install approved). After merge, regenerate in `e2e/admin/af-p1-brand.spec.ts-snapshots/`: `logo-login-light`, `logo-login-dark`, `logo-topbar-light`, `logo-topbar-dark` (definitely), and `login-light`, `login-dark`, `dashboard-light`, `dashboard-dark` (probably, if the topbar logo moves pixels beyond maxDiffPixelRatio). Then run `-g axe`.
> - **Sign-off:** 
