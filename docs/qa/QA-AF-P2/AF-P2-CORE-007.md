---
issue_id: "AF-P2-CORE-007"
name: No axe coverage for Catalogue screens
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### The six new Catalogue screens have no axe scan yet; image alt text on Foods and Shops is also unverified.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage
> - **Observation:** e2e/admin has only af-p1-accounts.spec.ts. The spec (af-p2-catalogue.md Tests) schedules Playwright with axe in light and dark after QA PASS, so this audit could not run it. FoodResource.php:76 ImageColumn and the ImageEntry photos may render img without useful alt (image-alt, critical); not verified because vendor files were not readable in the container in time.
> - **Root Cause:** Not written yet.
> - **Impact:** Contrast (AF-P2-CORE-001) and any image-alt hits are unchecked.
> - **Action Items:**
>   - [ ] `Backend`: e2e-tester: add axe scans for Shops, Foods, Tags, Reviews, FAQ, FAQ categories plus one open View modal each, light and dark, asserting serious and critical, and report any kit violation as a Wishlist naming the Filament file.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `e2e/admin/af-p2-catalogue.spec.ts:536-586` (test 6) scans every Catalogue screen plus the shop view, food view, food hide and tag merge modals, light and dark. Not re-run in this audit.
> - **Sign-off:** 
