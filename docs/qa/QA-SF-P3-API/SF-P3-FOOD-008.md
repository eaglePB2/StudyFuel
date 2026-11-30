---
issue_id: "SF-P3-FOOD-008"
name: Food list and detail match contract
type: Verification
status: Closed
module: "FOOD"
---
### Food summary and detail return the contract fields, null rating when unrated, available from stock, and never leak inactive rows.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Browse/FoodsTest.php:15-65, FoodDetailTest.php; code read of FoodController.php and the Food resources; id probes.
> - **Result:** FoodSummary and Food shapes exact (detail merchant is a full MerchantSummary with tags and is_open_now); rating is null when rating_count is 0; sold-out food is listed with available=false; inactive food, food of an inactive shop, and their ids on the detail route return 404 not_found; ids 9223372036854775807 and 999999999999999999 give 404; merchant_id=9223372036854775807 gives 200 with an empty list.
> - **Conclusion:** Meets docs/api/browse-v1.md:36-43,53-67.
