---
issue_id: "PF-P1-CORE-011"
name: Merchant-only wordmark test is meaningful
type: Verification
status: Closed
module: "CORE"
---
### Merchants see PartnerFuel only, students see StudyFuel only, and the tests would fail otherwise.
> [!check]  Detailed Verification
> - **Test Case:** `merchant_shell_test.dart:88-98` pumps the merchant shell and expects one PartnerFuel logo, no StudyFuel logo, and the exact asset `assets/brand/partnerfuel-wordmark-line.svg`. `home_screen_test.dart:30-31` expects one StudyFuel and no PartnerFuel logo. `login_screen_test.dart:26` and `sf_form_scaffold_test.dart:62,72` expect the StudyFuel logo present or absent with the `showWordmark` flag. The finders (`brand_finders.dart`) match on the widget brand, so swapping the brand fails them.
> - **Result:** All pass (185 in the targeted run).
> - **Conclusion:** Verified.
