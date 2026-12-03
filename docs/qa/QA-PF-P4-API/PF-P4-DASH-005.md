---
issue_id: "PF-P4-DASH-005"
name: Sale definition and windows
type: Verification
status: Closed
severity: -
module: "DASH"
---
### paid_at set and status in paid/preparing/ready/collected; closed windows; previous shifted back by whole days.
> [!check]  Detailed Verification
> - **Test Case:** Code read of PartnerSales::__construct/sales()/utc(); DashboardTest boundary cases for today, 7d, 30d (00:00:00, now, now+1s, 23:59:59, same-time-yesterday).
> - **Result:** Never-paid and stray-paid_at failed/expired/cancelled orders excluded. Windows [midnight, now] and previous [from-N days, now-N days] never overlap (previous end is always before current start). Asia/Kuala_Lumpur has no DST.
> - **Conclusion:** Verified.
