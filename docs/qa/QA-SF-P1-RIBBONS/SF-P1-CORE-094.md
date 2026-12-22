---
issue_id: "SF-P1-CORE-094"
name: "Brand tests pass"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The Flutter brand tests and backend BrandingTest pass on the new assets.

**Test case:** `flutter test test/core/components/brand_assets_test.dart test/core/components/sf_brand_logo_test.dart`; `docker compose -p sfrib exec -T app php -d max_execution_time=0 artisan test --filter=Branding`.

**Result:** Flutter: 24 passed, 0 failed. Pest BrandingTest: 5 passed (45 assertions). The rewritten test (brand_assets_test.dart:24-36) checks the command sequence of left, right and the mark's ribbon for all three brands, so a drifted ribbon would fail it.

**Conclusion:** Pass. The test compares command letters only, not coordinates, so it would not catch a wrong scale or mirror (not a bug, the Playwright baselines cover look).
