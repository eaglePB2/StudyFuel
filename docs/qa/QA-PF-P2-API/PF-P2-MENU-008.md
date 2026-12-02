---
issue_id: "PF-P2-MENU-008"
name: List, filters, counts, low_stock, LIKE escaping, tag suggestions
type: Verification
status: Closed
module: "MENU"
---
### GET /partner/foods and /partner/tags behave as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** MenuCrudTest.php 'list' and 'tag suggestions' groups. The query-count test adds 6 foods with tags and the query count is unchanged (no N+1). LIKE % and _ match literally. Counts ignore q and filter via one aggregate (PartnerFoodController.php:46). Threshold 5 default in config/studyfuel.php:30, overridable. Max 10 tags. Deleted foods not counted.
> - **Result:** All pass.
> - **Conclusion:** Matches contract (bad-byte q aside, MENU-002).
