---
issue_id: "PF-P1-ORDR-011"
name: Inactive shop keeps its paid orders
type: Verification
status: Closed
module: "ORDR"
---
### A merchant whose shop is is_active=false can still list, show, advance and hand over already-paid orders; deactivation only blocks new checkouts.
> [!check]  Detailed Verification
> - **Test Case:** Code review: EnsureMerchant.php:16 and PartnerOrderController::orders() (lines 73-79) filter on merchant_id and paid-or-later status only; there is no is_active check on the partner path. Not exercised by a test (see PF-P1-ORDR-001).
> - **Result:** Manager decision (coordinator, 2026-12-02): intended, because students must still collect paid food and checkout already refuses with merchant_unavailable.
> - **Conclusion:** Confirmed by code reading as intended behaviour. Not a bug.
