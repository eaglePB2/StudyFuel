---
issue_id: "SF-P3-CORE-123"
name: Every card gets the url
type: Verification
status: Closed
module: "CORE"
---
### All student-facing cards pass the image url, with no new dependency and no literal sizes.
> [!check]  Detailed Verification
> - **Test Case:** Grep of `SfFoodCard(`, `SfMerchantCard(`, `FoodSummaryCard(` in `app/lib`. Review of `pubspec.yaml` (unchanged) and `sf_network_image.dart` (uses `SfRadius.mdAll`, `SfImagePlaceholder`). Widgetbook catalogue.
> - **Result:** `SfFoodCard` has one caller (`food_summary_card.dart:19` now passes `food.imageUrl`), used by home popular, merchant foods and search. `SfMerchantCard` has one caller (`home_partners_section.dart:98`). The hero uses the same widget. Widgetbook has Loading, Loaded, Error Falls Back, No Url plus "With Photo" for both cards. The `provider` and `imageProvider` params are optional and documented as test/Widgetbook overrides. The default 80 is the same as `SfImagePlaceholder` (existing).
> - **Conclusion:** Complete and consistent. Other `Image.network` uses (avatar, partner menu) are out of scope.
