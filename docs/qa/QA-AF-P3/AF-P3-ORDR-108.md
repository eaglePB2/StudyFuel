---
issue_id: "AF-P3-ORDR-108"
name: CSV columns and escaping
type: Verification
status: Closed
module: "ORDR"
---
### Export has the ten spec columns, BOM, formula escaping and an audit entry.
> [!check]  Detailed Verification
> - **Test Case:** OrdersScreenTest export test: a refund reason '=cmd, "bad"' and a shop '=Evil Shop'.
> - **Result:** Both cells get a leading quote, commas and quotes are escaped, times are in campus time, audit export.orders records the row count. In-memory loading is the existing AF-P1 shortcut.
> - **Conclusion:** Spec met.
