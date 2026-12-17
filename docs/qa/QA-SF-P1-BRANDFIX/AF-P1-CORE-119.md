---
issue_id: "AF-P1-CORE-119"
name: Filament logo config and files correct
type: Verification
status: Closed
module: "CORE"
---
### Light mode serves the darkened one-line logo, dark mode the cyan one; both files exist, are vector, and are byte copies of `brand/svg`.
> [!check]  Detailed Verification
> - **Test Case:** Read `AdminPanelProvider.php:49-53` (`brandLogo` = `adminfuel-wordmark-line-on-light.svg`, `darkModeBrandLogo` = `adminfuel-wordmark-line.svg`, `->darkMode()` at 56) and `BrandingTest.php`. `python tools/brand_variants.py` rerun: cyan `#5CE1E6` 1.57 to `#199FA4` 3.21 on white, red `#FF3131` unchanged (3.66 recomputed), output byte-identical to the committed files. `cmp` of `brand/svg` against `backend/public/brand` for the on-light logo and the mark: same. Dark logo flat fills on `#1F1F1F`: cyan 10.49, red 4.50 (recomputed). The e2e spec asserts the other mode's `<img>` is hidden (`:232-233`), which is a real check because Filament renders both.
> - **Result:** Config, files, copies and variant output agree. Pest `BrandingTest` (5 tests) and Playwright (7 passed, strict axe light and dark, no exclusions) were run by the parent and not rerun by me. Closes the concern of earlier item AF-P1-CORE-115 (cyan on white topbar), which was left Open in `QA-SF-P1-BRAND`.
> - **Conclusion:** Verified. Screenshot baselines are a separate Bug (AF-P1-CORE-117).
