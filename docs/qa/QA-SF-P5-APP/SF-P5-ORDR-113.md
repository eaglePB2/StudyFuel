---
issue_id: "SF-P5-ORDR-113"
name: Orders list, pagination, success screen, redirects
type: Verification
status: Closed
module: "ORDR"
---
### Lists, empty and error states, pagination guard, role redirects and the P4 success buttons behave per spec.
> [!check]  Detailed Verification
> - **Test Case:** Read orders_screen.dart, paged_list_view.dart, paged_notifier.dart, payment_success_view.dart, redirect.dart; ran analyze and the full test suite.
> - **Result:** Segmented control is 48dp; cards show 'Ready around HH:mm' or the collected date; both empty states and Browse menu exist; SfErrorState retries; pull-to-refresh works on an empty list. Older responses are dropped (paged_notifier.dart:44,65,113) and loadMore runs only when idle. View order goes to Orders then pushes the detail, so Back lands on Orders (payment_success_view.dart:25-31); Back to menu kept. New routes sit under the student-only prefixes in redirect.dart. OrderStatus paid is 'Order received'. flutter analyze: clean in app/ and app/widgetbook. flutter test: 969 passed, 0 failed. integration_test/orders_flow_test.dart analyzes clean, not run.
> - **Conclusion:** Meets the spec apart from the open items.
