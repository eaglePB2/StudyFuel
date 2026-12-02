---
issue_id: "PF-P1-ORDR-009"
name: Dev demo-order route
type: Verification
status: Closed
module: "ORDR"
---
### The dev route is gated to local and testing and creates a paid order with no payment row and no stock change.
> [!check]  Detailed Verification
> - **Test Case:** DevDemoOrderTest.php: 201 shape; order paid with copied price, token and paid_at, only visible food; Payment count 0 and stock unchanged; demo student reused and verified; at most two foods; 404 for unknown merchant or non-merchant email; 422 for no visible food, closed shop, missing or array email; route:list subprocess shows the route for local and testing and not for production.
> - **Result:** web.php:22 uses the same devCommandsEnabled gate as the existing hook. All pass. APP_ENV misconfiguration is the accepted risk (same as /dev/orders).
> - **Conclusion:** Matches the dev-only helper section.
