---
issue_id: "AF-P4-DASH-107"
name: CSV and no fake figures
type: Verification
status: Closed
module: "DASH"
---
### CSV columns, filename and audit entry; search for placeholder dashes, profit, fee, commission.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest CSV test (studyfuel-sales-7d-2026-12-03.csv, nine columns, export.dashboard audit with row count 3); grep of Widgets, Dashboard.php, PlatformSales.php and the switcher view.
> - **Result:** Content and name match. No profit, fee, commission, dash or infinity text found; empty rating shows 'No ratings'.
> - **Conclusion:** Meets the spec.
