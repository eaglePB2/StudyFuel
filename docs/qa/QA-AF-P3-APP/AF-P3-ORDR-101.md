---
issue_id: "AF-P3-ORDR-101"
name: Refunded status and exhaustive switches
type: Verification
status: Closed
module: "ORDR"
---
### Adding `refunded` to OrderStatus leaves every exhaustive switch handled and the status never active.
> [!check]  Detailed Verification
> - **Test Case:** Read all OrderStatus switches (order_status.dart:31-35, sf_status_badge.dart:17-22, order_status_timeline.dart:31-35, partner_orders_providers.dart:43, sf_partner_order_card.dart:56, merchant_orders_screen.dart:245); flutter analyze (app and widgetbook); orders_data_test "refunded is a terminal, displayable status".
> - **Result:** All switches cover refunded (analyze reports no missing case). isActive is false (order_status.dart:19-22), so no QR, no polling and no active list membership. The unknown status 'chargeback' still parses to null and unpaid statuses are still dropped (tryParseFulfilment unchanged apart from accepting refunded).
> - **Conclusion:** Matches the spec; unknown-status tolerance unchanged.
