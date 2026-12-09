---
issue_id: "AF-P3-ORDR-103"
name: Student list and partner history
type: Verification
status: Closed
module: "ORDR"
---
### A refunded order sits in History with a text-plus-icon badge for both student and stall, and never reaches the stall queue, alert or count.
> [!check]  Detailed Verification
> - **Test Case:** orders_screen_test.dart "a refunded order sits in History"; merchant_orders_screen_test.dart "history shows a Refunded badge" and "a refunded order in the active feed is dropped" (asserts the tab Badge shows 1, not 2); partner_data_test.dart and orders_data_test.dart parse tests (refund and refunded_at present, null, absent); sf_status_badge_test.dart.
> - **Result:** Pass. The badge is Icons.undo plus the label 'Refunded' (sf_status_badge.dart:22), semantics 'Order status: Refunded', colours from the existing contrast-tested pair. The new-order alert only reacts to `paid` (new_order_alert.dart:80); the active tab count is items.length of the filtered feed (merchant_orders_screen.dart:165); the action button maps only paid, preparing and ready. Partner history label 'Refunded {clock}' uses refunded_at, student label 'Refunded {date}'.
> - **Conclusion:** Behaviour tests, not render-only. Refund parsing is null-safe for missing or null objects (order_refund.dart:17-18, partner optTime); malformed data is covered in AF-P3-ORDR-002. Widgetbook gets the badge variant via OrderStatus.values and a demo order card (demo_data.dart).
