---
issue_id: "PF-P1-ORDR-006"
name: Show 404 rules
type: Verification
status: Closed
module: "ORDR"
---
### Show returns 404 not_found for another shop's, unknown and never-paid orders.
> [!check]  Detailed Verification
> - **Test Case:** ReadOrdersTest.php:34-42 over another shop, id 999999 and the four never-paid statuses.
> - **Result:** PartnerOrderController.php:31-34 uses findOrFail on the shop-scoped paid-or-later query; the route id is constrained to digits (api.php:61). All pass.
> - **Conclusion:** Matches GET /partner/orders/{id}.
