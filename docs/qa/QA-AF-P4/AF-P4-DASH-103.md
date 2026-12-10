---
issue_id: "AF-P4-DASH-103"
name: Timezone, windows and comparison wording
type: Verification
status: Closed
module: "DASH"
---
### Today runs midnight to now in campus time and compares with yesterday to the same time of day; a 23:30 order lands on its campus day; previous 0 never divides.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest: 23:30 and 00:30 boundary, today vs yesterday 14:06 excluded, compare() for up, down, flat and previous 0 (e.g. 'No sales in the previous 7 days', 'No sales yesterday'), unknown window falls back to 7d.
> - **Result:** All pass. Trend is text plus an arrow icon (descriptionIcon) and colour only backs it.
> - **Conclusion:** Meets the spec.
