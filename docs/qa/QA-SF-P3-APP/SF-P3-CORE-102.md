---
issue_id: "SF-P3-CORE-102"
name: Cards ignore image_url
type: Wishlist
status: Closed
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

> [!check] 2026-12-13 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit 7e0fe5a added `SfNetworkImage` and passed `image_url` from every student card; commit 22a94e4 fixed the hero distortion found in the first audit (SF-P3-CORE-119). Verified in `docs/qa/QA-SF-P3-PHOTOS/` (SF-P3-CORE-122, -124).
> - **Sign-off:** 

