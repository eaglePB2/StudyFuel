---
issue_id: "AF-P2-CORE-101"
name: Single visibility rule on all student reads
type: Verification
status: Closed
module: "CORE"
---
### Every student read path and CheckoutQuoter use Food::visibleToStudents(); no ad-hoc food filter is left.
> [!check]  Detailed Verification
> - **Test Case:** Grep of app/ for is_active, Food::, foods() plus read of FoodController, ReviewController, TagController, PartnerTagController, MerchantBrowse, CheckoutQuoter; tests/Feature/Catalogue/VisibilityTest.php.
> - **Result:** List, detail, search, tag filter, merchant filter, food reviews, popular tags, partner tag counts and quote all use visibleToStudents (Food.php:43) or onMenu (shop tags, partner on/off). A hidden food in a cart gets problem 'unavailable' and cart_invalid on order create; no new error code. Remaining is_active uses are shop listing (MerchantController) and the dev demo hook.
> - **Conclusion:** Spec point met. See AF-P2-CORE-004 for the capture gap.
