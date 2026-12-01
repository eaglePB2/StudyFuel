---
issue_id: "SF-P5-ORDR-112"
name: Rating line behaviour
type: Verification
status: Closed
module: "ORDR"
---
### Rating is only for collected orders; double submit, saved view and error mapping work.
> [!check]  Detailed Verification
> - **Test Case:** Read order_item_rating_line.dart, order_details_body.dart:164, orders_messages.dart, orders_repository.dart.
> - **Result:** Shown only when canRate. _save ignores taps while saving or with 0 stars (line 69) and the button shows loading. 500 limit by formatter with a live counter. After success the line shows stars, comment and Edit, and the order reloads. order_not_collected and validation map to inline text. PUT path and body match orders-v1.md.
> - **Conclusion:** No double-submit or stale-after-save defect found. See ORDR-102 (reload race) and ORDR-104 (no Cancel).
