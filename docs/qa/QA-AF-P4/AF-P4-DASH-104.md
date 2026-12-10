---
issue_id: "AF-P4-DASH-104"
name: Constant query count and grouped SQL
type: Verification
status: Closed
module: "DASH"
---
### The page runs the same number of queries with 6 more shops and their sales and refunds.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest 'runs the same number of queries' with freezeSecond() before any request, a warm-up request, then log counts; read of PlatformSales::stalls() (two grouped sub-selects joined to merchants, partner eager-loaded).
> - **Result:** Counts equal before and after. Stalls list includes zero-sale listed shops and a hidden shop with window history, excludes a hidden shop with none.
> - **Conclusion:** No N+1; matches the performance rule.
