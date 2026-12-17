---
issue_id: "SF-P1-CORE-061"
name: SfBrandLogo and admin placeholder correct
type: Verification
status: Closed
module: "CORE"
---
### `SfBrandLogo` picks the `-on-dark` file from the theme brightness, and the admin placeholder shows the logo with a header label.
> [!check]  Detailed Verification
> - **Test Case:** Read `sf_brand_logo.dart` (`assetFor(Brightness)`, `Theme.of(context).brightness`), `admin_placeholder_screen.dart`, `feature_placeholder.dart` (title now a `Widget`; only the admin screen uses it, per grep of `app/lib`). Ran `cd app && flutter test test/core`.
> - **Result:** 634 passed, 0 failed. `sf_brand_logo_test.dart` loops every brand, variant and brightness: asset name, that the asset loads from the bundle (`rootBundle.load`), semantics label, and flat fills of every on-dark file at 3:1 on `SfPalette.darkSurface`. `router_test.dart` asserts the admin screen has the StudyFuel logo and no `Studyfuel` text. Partner dark picks `partnerfuel-wordmark-line-on-dark.svg`. The three call sites (Home, form scaffold, partner Orders) sit on the theme surface, so theme brightness is the right switch. Partner tabs: Menu/Store/Sales/Profile use text titles, like student Orders/Profile (consistent).
> - **Conclusion:** Verified. Light-theme contrast of green and coral is reported separately (SF-P1-CORE-058, PF-P1-CORE-013).
