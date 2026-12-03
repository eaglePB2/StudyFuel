---
issue_id: "PF-P4-DASH-004"
name: Access scoping
type: Verification
status: Closed
severity: -
module: "DASH"
---
### All three endpoints are merchant-only and scoped to the caller's own shop.
> [!check]  Detailed Verification
> - **Test Case:** Review of routes/api.php and EnsureMerchant; DashboardTest 'is for verified merchants...' and 'never shows another shop its data'.
> - **Result:** 401 anonymous, 403 student, 403 shopless merchant (code forbidden), 200 merchant. Every query filters merchant_id = caller's shop (sales(), exportOrders(), ratingsOf() via foods.merchant_id); no id in any path.
> - **Conclusion:** Verified, no cross-shop leak in dashboard, reviews or export.
