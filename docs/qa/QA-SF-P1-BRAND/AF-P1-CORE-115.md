---
issue_id: "AF-P1-CORE-115"
name: Cyan AdminFuel wordmark sits on a white light-mode topbar
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### In light mode the cyan wordmark is on white (about 1.5:1), against the README rule that cyan needs a dark surface.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / brand
> - **Observation:** `AdminPanelProvider.php:50` uses one logo for both modes and removed the dark variant. `brand/README.md` Rules say to put the logo on a surface "dark enough for the green / cyan". `#5CE1E6` on white is 1.57:1 (recomputed). Logos are exempt from WCAG 1.4.3, so this is not an axe failure. The e2e-tester spec `e2e/admin/af-p1-brand.spec.ts` covers the screenshots; I did not rerun it.
> - **Root Cause:** The rule in the README was written for logos in general, not for the panel.
> - **Impact:** The word "ADMIN" in the logo is pale on the light login page and topbar.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Judge the screenshot; if too faint, give the panel a darker topbar or a dark-surface logo variant.
