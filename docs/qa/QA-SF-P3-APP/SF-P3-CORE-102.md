---
issue_id: "SF-P3-CORE-102"
name: Cards ignore image_url
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### List cards always show the placeholder even when the API sends an image URL.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / consistency
> - **Observation:** app/lib/core/components/sf_food_card.dart:83 always renders const SfImagePlaceholder; FoodSummaryCard (app/lib/features/browse/food_summary_card.dart:15) does not pass imageUrl, and MerchantSummary.imageUrl is unused in home_partners_section.dart. Food details (food_details_body.dart:96) does load Image.network.
> - **Root Cause:** SfFoodCard and SfMerchantCard have no image parameter.
> - **Impact:** No visible effect with seed data (all null). Once PF adds uploads, list cards and the detail page will disagree.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add an optional imageUrl to SfFoodCard and SfMerchantCard (placeholder on null or load error, excluded from semantics) and pass it from the browse widgets.
