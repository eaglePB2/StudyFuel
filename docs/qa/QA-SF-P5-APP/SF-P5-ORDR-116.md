---
issue_id: "SF-P5-ORDR-116"
name: Unpaid statuses and P4 checkout
type: Verification
status: Closed
module: "ORDR"
---
### Unpaid statuses never display in Orders, and the P4 checkout flow still works with cancelled.
> [!check]  Detailed Verification
> - **Test Case:** Read the diff of order_status.dart, checkout/data/order.dart, order_summary.dart and orders_repository.dart; grep every use of orderStatus, tryParse and isActive; run flutter test.
> - **Result:** pending_payment, expired, cancelled and failed give null from tryParseFulfilment. The details screen shows not-found, the list drops those rows, and the badge and timeline keep a cancelled case for completeness. P4 reads only the raw status string and Order.isActive; checkout tests (payment_flow_test.dart, checkout_repository_test.dart) pass. flutter analyze clean in app/ and app/widgetbook; flutter test in app/: 977 passed, 0 failed.
> - **Conclusion:** No regression found in P4 checkout. Not run: integration tests, device tests, Widgetbook Playwright spec.
