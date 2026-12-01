---
issue_id: "SF-P5-ORDR-004"
name: List scopes order paging summary
type: Verification
status: Closed
module: "ORDR"
---
### GET /orders honours scope, ordering, 15 per page and the summary format.
> [!check]  Detailed Verification
> - **Test Case:** backend/tests/Feature/Orders/ListOrdersTest.php: scope required (422 for null, empty, all, ACTIVE, paid); active = paid/preparing/ready by paid_at asc then id; history = collected by collected_at desc then id desc; unpaid and other students' orders never listed; 16 orders give 15 + 1 with meta/links; items_summary '2x A, 1x B', first 3 lines plus ' +N more'; item_count = sum of quantities; constant query count at 2 vs 8 orders (eager loading at backend/app/Http/Controllers/Checkout/OrderController.php:81-90).
> - **Result:** Pass; also matches code reading.
> - **Conclusion:** Matches the contract.
