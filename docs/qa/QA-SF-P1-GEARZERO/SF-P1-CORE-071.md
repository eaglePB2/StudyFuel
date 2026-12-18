---
issue_id: "SF-P1-CORE-071"
name: Flutter brand tests pass
type: Verification
status: Closed
module: "CORE"
---
### `sf_brand_logo_test.dart` and `brand_assets_test.dart` pass with the new SVGs.
> [!check]  Detailed Verification
> - **Test Case:** `cd app && flutter test test/core/components/sf_brand_logo_test.dart test/core/components/brand_assets_test.dart`
> - **Result:** 24 passed, 0 failed (includes on-dark flat-fill contrast, pure-path and dark-theme render checks).
> - **Conclusion:** Assets load and the contrast and no-text assertions hold. Idempotency of the lettering step itself (second `letter_brand` call) is guarded by the `id="lettering"` marker; code read, not run (font unavailable).
