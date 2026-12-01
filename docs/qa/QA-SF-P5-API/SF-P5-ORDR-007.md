---
issue_id: "SF-P5-ORDR-007"
name: Access, error order and throttle
type: Verification
status: Closed
module: "ORDR"
---
### Roles, ownership, 404/422 ordering and the 20/min throttle behave as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** AccessTest.php: 401, merchant/admin 403 forbidden, unverified, deactivated for list/show/rate; request 21 gets 429 in the error envelope, separate bucket per user (backend/app/Providers/AppServiceProvider.php:35). RatingTest.php: another student's item is 404 even with a bad body (no existence leak), then field 422, then 422 order_not_collected for paid/preparing/ready/pending. Queries are scoped by user_id (RatingController.php:24-27, OrderController.php find()); no ownership leak found.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract; the contract does not rank the two 422s, so the chosen order is acceptable.
