---
issue_id: "AF-P1-CORE-118"
name: Logo contrast checks are static only
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### The AdminFuel logo contrast test checks flat fills only and mislabels the dark surface; the e2e spec never measures the rendered logo.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality / doc drift
> - **Observation:** `BrandingTest.php:43` names the dark surface "Filament gray-800" but tests against `#1F1F1F`, which is this panel's gray-900 (`AdminPanelProvider.php:75`; gray-800 is `#2e2e2e`). The regex reads `fill=` only, so the gradient stops of the ribbons (the part `brand_variants.py` also adjusts) are not checked. `af-p1-brand.spec.ts:232-233,245` assert which `<img>` is visible or hidden (real: Filament renders both, `dark:` classes hide one) but not the colours the browser draws; axe does not test `<img>` pixels.
> - **Root Cause:** The 3:1 bar is verified from the SVG text, not from the rendered page.
> - **Impact:** A future recolour of a gradient stop, or a different dark topbar colour, would not fail any test.
> - **Action Items:**
>   - [ ] `Backend`: Fix the test title (gray-900) and include `stop-color` values in the loop (pale and grey glint stops excluded, as in the tool).
>   - [ ] `Frontend`: Optional: read the topbar background in the spec and compare it with the expected surface constant.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `BrandingTest.php:43` now names gray-900 `#1F1F1F`; flat-fills-only is declared intentional (gradient ribbons are accents), and the rendered logo is now covered by the element screenshots (see AF-P1-CORE-117).
> - **Sign-off:** 
