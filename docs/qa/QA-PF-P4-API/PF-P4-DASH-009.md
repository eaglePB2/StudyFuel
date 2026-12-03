---
issue_id: "PF-P4-DASH-009"
name: CSV export
type: Verification
status: Closed
severity: -
module: "DASH"
---
### BOM, header, Content-Disposition, columns, local time, money from sen, injection prefix, quoting, header-only.
> [!check]  Detailed Verification
> - **Test Case:** DashboardExportTest (14 cases) and code read of the controller.
> - **Result:** BOM and header correct; filename uses local date; paid_at local YYYY-MM-DD HH:MM; ringgit built with intdiv and str_pad; text() prefixes = + - @ tab CR on code, customer and food; fputcsv quotes commas, quotes, newlines and tabs; empty window gives header only; rows by paid_at, id then line id.
> - **Conclusion:** Verified.
