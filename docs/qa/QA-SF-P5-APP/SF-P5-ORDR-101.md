---
issue_id: "SF-P5-ORDR-101"
name: Cancelled order shows full timeline
type: Bug
status: Closed
severity: Medium
module: "ORDR"
---
### An order with status cancelled, opened by id, renders as fully completed: every timeline step shows a check and 'Done'.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Contract mismatch / state mapping
> - **Observation:** order_status.dart tryParse returns OrderStatus.cancelled (its doc says unpaid values give null, but cancelled is in the enum). order_details_screen.dart:57 only treats null as not found, so a cancelled order reaches OrderDetailsBody. order_status_timeline.dart:47 marks a step reached when s.index <= status.index; cancelled has index 4, so paid, preparing, ready and collected all show a check and 'Done'. OrderSummary.fromJson (order_summary.dart:24) also accepts cancelled in a list. orders-v1.md lists cancelled as unpaid and never displayed here.
> - **Evidence:** Static trace. No test covers cancelled on the details screen (orders_data_test.dart:85 only checks isActive). Reachable by a typed or deep link to /student/orders/{id} of a P4 order the student cancelled; no in-app link leads there. Not executed: a QA reviewer may not add tests to app/test.
> - **Root Cause:** tryParse is shared with other UI so cancelled stays parseable; the details screen and the timeline do not exclude it.
> - **Impact:** A student who opens a cancelled order by link is told every step is done, next to a Cancelled badge. Low reach, but wrong against the contract.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: In order_details_screen.dart:57 show _NotFound unless the status is paid, preparing, ready or collected, and treat cancelled as a contract break in OrderSummary.fromJson. Add a widget test with a cancelled order.


> [!check] 2026-12-01 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Fixed as the Frontend action item asked. OrderStatus.tryParseFulfilment returns null for cancelled (order_status.dart:46-49); Order.orderStatus uses it (checkout/data/order.dart:122) and the details screen shows not-found when it is null (order_details_screen.dart:57); OrderSummary.fromJson throws on it and listOrders drops such rows (order_summary.dart:24-25, orders_repository.dart:40-44). The timeline reaches no step for a non-step status (order_status_timeline.dart:47). Tests: order_details_screen_test.dart:156 (unpaid and cancelled show not-found), orders_data_test.dart:86 and :111, order_status_timeline_test.dart:24. P4 checkout does not read orderStatus for cancelled (only Order.isActive, which is false), so it is unaffected. Minor: the tryParse doc comment (order_status.dart:35-36) still says unpaid values give null, but cancelled parses; use tryParseFulfilment for display.
> - **Sign-off:** 
