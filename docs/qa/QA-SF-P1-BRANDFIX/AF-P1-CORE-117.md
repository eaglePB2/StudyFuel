---
issue_id: "AF-P1-CORE-117"
name: Screenshot baselines still show old logo
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### The four `af-p1-brand.spec.ts` screenshot baselines were not regenerated: they still show the old cyan logo, and the 1% tolerance lets the spec pass anyway.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Test coverage / stale fixture (AdminFuel e2e)
> - **Observation:** The brief says the baselines in `e2e/admin/af-p1-brand.spec.ts-snapshots/` were regenerated. They were not: `git hash-object` of `login-light-chromium-win32.png` is `33f8a3ff...`, identical to the blob in the index, `git status` shows no change under that folder, and the files carry the worktree checkout time. The image shows the old bright cyan `#5CE1E6` logo, not the darkened `#199FA4` file now served in light mode. The spec still passes because `toHaveScreenshot` uses `maxDiffPixelRatio: 0.01` (`af-p1-brand.spec.ts:238,250`): 1% of 1280x720 is about 9,200 pixels, more than the logo (about 170x30 = 5,000 px).
> - **Evidence:** ![[evidence/AF-P1-CORE-117-1.png|600]]
>   ![[evidence/AF-P1-CORE-117-2.png|600]]
>   Reproduce: `git ls-files -s e2e/admin/af-p1-brand.spec.ts-snapshots` and `git hash-object e2e/admin/af-p1-brand.spec.ts-snapshots/login-light-chromium-win32.png` print the same hash. Result: baseline equals HEAD.
> - **Root Cause:** Baselines were not committed to the diff (probably `--update-snapshots` was not run after the final logo swap, or its output went elsewhere), and the tolerance hides a logo-sized change.
> - **Impact:** The screenshot assertion cannot detect the logo swap (or its reversal), so the claimed "baselines regenerated, 7 passed" does not prove the new logo renders as intended. The dark baselines are in the same state.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Run `playwright test e2e/admin/af-p1-brand.spec.ts --update-snapshots`, confirm `git status` shows the four PNGs changed, and tighten the logo region (for example a `clip` on the topbar logo with `maxDiffPixels` 0, or a separate tight screenshot of the logo).

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Eight baselines now in `e2e/admin/af-p1-brand.spec.ts-snapshots/` (4 regenerated, 4 new `logo-login-*` / `logo-topbar-*` element shots with `maxDiffPixels: 30`, `af-p1-brand.spec.ts:241,252`). `git status` shows them changed/new; login-light shot shows the darkened logo. Parent reports 7 passed twice, stable (not rerun by me).
> - **Sign-off:** 
