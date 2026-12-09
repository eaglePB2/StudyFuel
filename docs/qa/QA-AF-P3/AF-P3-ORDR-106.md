---
issue_id: "AF-P3-ORDR-106"
name: Dashboard and other consumers exclude refunded
type: Verification
status: Closed
module: "ORDR"
---
### Partner dashboard, items, top foods and CSV never count a refunded order.
> [!check]  Detailed Verification
> - **Test Case:** PartnerSales.php:67 and :190 filter on OrderStatus::chain(), which excludes refunded; grep of app/ for status and paid_at consumers (profile count, rating, student admin screen); RefundApiTest dashboard tests.
> - **Result:** Excluded in the window it was paid and every other. No other consumer was broken: RatingController needs collected, the checkout capture only touches pending orders.
> - **Conclusion:** No change needed to PartnerSales.
