---
issue_id: "AF-P3-ORDR-105"
name: Handover and advance refuse a refunded order
type: Verification
status: Closed
module: "ORDR"
---
### A stall cannot advance or hand over a refunded order, and the error does not reveal it.
> [!check]  Detailed Verification
> - **Test Case:** PartnerOrderController.php:70-83 (orders() uses the chain unless refunded: true, and only index and show pass it); RefundApiTest handover by token and by code, advance dataset, model canAdvanceTo.
> - **Result:** Handover returns the same 404 not_found as an unknown code.
> - **Conclusion:** Spec met.
