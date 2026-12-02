---
issue_id: "PF-P1-ORDR-005"
name: List scopes, order, paging
type: Verification
status: Closed
module: "ORDR"
---
### Active and history lists follow the contract's filters, ordering, page size and 422 rule.
> [!check]  Detailed Verification
> - **Test Case:** ReadOrdersTest.php:49-97: active oldest paid_at first with id tie-break, excluding collected, other shops and the four never-paid statuses; history by collected_at desc with id tie-break; 20 per page and page 2; scope missing, bogus or 'collected' gives 422 on scope; query-count test (under 10 queries) with user and items eager loaded.
> - **Result:** PartnerOrderController.php:20-29 orders as specced; withQueryString keeps scope in links; no N+1. All pass.
> - **Conclusion:** Matches GET /partner/orders. The query-count bound is loose but adequate.
