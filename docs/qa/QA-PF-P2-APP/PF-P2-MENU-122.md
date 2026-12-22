---
issue_id: "PF-P2-MENU-122"
name: "Related suites pass"
type: "Verification"
status: "Closed"
module: "MENU"
github_issue: "None"
---
# The new width test and the food form and store form suites pass together.

**Test case:** In app/: flutter test test/features/merchant_menu test/features/merchant_store.

**Result:** 193 passed, 0 failed (includes the 4 new tests in food_photo_field_test.dart, food_form_test.dart and store_form_test.dart). The width assertion is exact (160), and without the SizedBox the button sits in a Column with start alignment and loose width, so it takes its content width and the assertion cannot hold; I reasoned this from the code and did not mechanically revert the fix, because QA does not edit code. Known unrelated flaky test: browse/search_notifier_test.dart (150-char clamp), reported by the builder, not rerun.

**Conclusion:** Works.
