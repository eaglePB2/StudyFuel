---
issue_id: "AF-P3-ORDR-107"
name: Orders screen behaves to spec
type: Verification
status: Closed
module: "ORDR"
---
### Default Paid-and-later filter, search, shop and status filters, paid-at range in campus time, newest first, no N+1, no placeholder dashes, panel access.
> [!check]  Detailed Verification
> - **Test Case:** OrdersScreenTest and OrdersAccessTest; read of OrderResource.php:78-98.
> - **Result:** Date range converts campus start and end of day to UTC (OrderResource.php:94-95; the 23:30 and 00:30 case passes). Query count is the same for 2 and 12 orders (eager user, merchant, payment). Timeline steps that did not happen are hidden, empty cells use words ('Not paid'). Every admin can open it, others cannot.
> - **Conclusion:** Spec met.
