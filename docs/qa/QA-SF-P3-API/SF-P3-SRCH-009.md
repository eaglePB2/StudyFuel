---
issue_id: "SF-P3-SRCH-009"
name: Search safe against wildcards and injection
type: Verification
status: Closed
module: "SRCH"
---
### q, tags, merchant_id, sort and paging combine correctly, wildcards match literally and no SQL is built from user input.
> [!check]  Detailed Verification
> - **Test Case:** FoodsTest.php:55-292 plus probes: `q=' OR 1=1--`, `tags[a]=rice`, `page=abc|-1|99999999999999999999`, `tags[]=%25`, `q=%00`.
> - **Result:** ILIKE with addcslashes (FoodController.php:28) makes %, _ and backslash literal (including "e_C"); matches food and merchant name; trim and blank handling; any-match tags without duplicates; all-unknown slugs return empty; popular, name and price sorts with id tiebreak; per_page 1-50; links keep the query. Every user value is a binding; the only raw SQL (orderByRaw lower(...), count(distinct)) is constant. Probes return 200 with no SQL error, except malformed UTF-8 (see SF-P3-SRCH-001).
> - **Conclusion:** Meets docs/api/browse-v1.md:55-64 (SF-P3-SRCH-001 now fixed).
