---
issue_id: "AF-P4-DASH-101"
name: PF-P4 unchanged after extraction
type: Verification
status: Closed
module: "DASH"
---
### PartnerSales now runs on SalesWindow with no duplicated SQL and unchanged behaviour.
> [!check]  Detailed Verification
> - **Test Case:** git diff b7bb711..HEAD on PartnerSales.php, tests/Feature/Partner untouched (empty diff), Pest tests/Feature/Partner/DashboardTest.php.
> - **Result:** The diff only swaps the private LOCAL, utc() and sales filter for SalesWindow::LOCAL, utc(), sales() and bucketed(). Previous window math is identical (to-days, midnight minus days-1). exportOrders now filters the same chain via array_column values. No partner test changed; all pass (61 passed in the targeted run, 223 assertions).
> - **Conclusion:** PF-P4 behaviour preserved; one query core.
