---
issue_id: "PF-P1-CORE-009"
name: SVG assets declared and render in Flutter
type: Verification
status: Closed
module: "CORE"
---
### The four SVG assets are declared in pubspec and render without error.
> [!check]  Detailed Verification
> - **Test Case:** `pubspec.yaml:77` declares `assets/brand/` (the directory covers all four files). `sf_brand_logo_test.dart:23-37` loads every brand x variant through the real asset bundle, checks the asset name, label and height, and `takeException` is null; a partner dark theme render is also tested (:39-47). Widgetbook resolves the package prefix through `PackageAssetBundle` (`package_asset_bundle.dart`).
> - **Result:** `flutter analyze`: no issues. Targeted run: 185 passed, 0 failed.
> - **Conclusion:** Verified. Widgetbook rendering was not run in a browser (CPU constraint).
