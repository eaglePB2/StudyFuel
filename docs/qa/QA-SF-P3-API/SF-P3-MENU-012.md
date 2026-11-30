---
issue_id: "SF-P3-MENU-012"
name: Queries, tests, pint and deviations
type: Verification
status: Closed
module: "MENU"
---
### Query counts are constant, the full suite and pint pass, and the reported deviations are acceptable.
> [!check]  Detailed Verification
> - **Test Case:** Full Pest run, pint --test, query-count tests (tests/Feature/Browse/MerchantsTest.php:114-143, FoodsTest.php:270-292), diff review of the contract edit (docs/api/browse-v1.md:19).
> - **Result:** 202 Pest tests (708 assertions) pass; pint PASS on 93 files. Merchant list loads hours and tags once for all shops; the food list is count + page + one merchant eager load; detail adds tags and one merchant prepare. Deviations judged: id regex [0-9]{1,18} (fine); merchant sort open-now, lower(name), id (matches contract line 48, deterministic); the boundary sentence in contract line 19 is an additive clarification matching OpeningHours and its unit tests. The rating 3 vs 3.0 deviation is logged as SF-P3-FOOD-002.
> - **Conclusion:** Passes.
