---
issue_id: "AF-P3-ORDR-104"
name: API fields match docs/api
type: Verification
status: Closed
module: "ORDR"
---
### Student and partner resources and the three contract docs agree.
> [!check]  Detailed Verification
> - **Test Case:** Read of OrderResource.php:43-53, OrderSummaryResource.php:35, PartnerOrderResource.php:30, the controllers and git diff of docs/api; RefundApiTest.
> - **Result:** Student: status refunded, refund {at, reason} or null, pickup_token null (isActive), can_rate false, existing rating kept; history includes refunded, active never. Partner: refunded_at, history only; docs updated for orders-v1, partner-orders-v1 and partner-dashboard-v1. The stall show of a refunded order is a documented deviation.
> - **Conclusion:** Contract met; see ORDR-003 and ORDR-004 for two small notes.
