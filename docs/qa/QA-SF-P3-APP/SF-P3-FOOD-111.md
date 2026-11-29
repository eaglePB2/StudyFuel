---
issue_id: "SF-P3-FOOD-111"
name: Food page has no cart stub
type: Verification
status: Closed
module: "FOOD"
---
### The food page has a placeholder, merchant link, price and sold-out state, and no add-to-cart.
> [!check]  Detailed Verification
> - **Test Case:** Read food_details_screen.dart, food_details_body.dart, food_merchant_row.dart and food_details_screen_test.dart; removed the sold-out pill as a mutation.
> - **Result:** Placeholder hero, merchant row (one labelled node, opens /merchants/:id), SfPrice, rating only when not null, sold-out as text plus pill with muted price, no add-to-cart or stub button, bottom space reserved for P4 (food_details_body.dart:77). The sold-out mutation made the test fail.
> - **Conclusion:** Meets the Food details requirements.
