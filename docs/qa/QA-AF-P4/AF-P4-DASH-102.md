---
issue_id: "AF-P4-DASH-102"
name: Sales and refund rules match the spec
type: Verification
status: Closed
module: "DASH"
---
### A sale is a chain-status order with paid_at in the window; refunds count only on the Refunds card by refunded_at.
> [!check]  Detailed Verification
> - **Test Case:** Read of SalesWindow.php:51-55, PlatformSales.php refunds()/totals(); DashboardTest headline dataset for today, 7d, 30d, 90d with pending, failed, expired, cancelled, future and refunded orders.
> - **Result:** Exact figures per window and previous window pass; refunded orders are absent from sales, orders, students and stalls and present in refunds (count, RM). Active student and stall are distinct buyers and shops with a sale; listed count is is_active.
> - **Conclusion:** Matches the Decisions section.
