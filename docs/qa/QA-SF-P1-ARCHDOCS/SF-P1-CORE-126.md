---
issue_id: "SF-P1-CORE-126"
name: "Order lifecycle matches code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Diagram 06 shows exactly the nine order statuses and every transition, actor and guard in the code.

**Test case:** Compared 06-order-state.svg (rendered and read) with `OrderStatus.php`, `Order.php`, `OrderController.php`, `OrderCapture.php`, `PartnerOrderController.php`, `Refunds.php`, `StripeWebhookController.php` and the order migrations.

**Result:** Nine cases and the 9-value CHECK agree. Create (OrderController.php:82), capture to paid (OrderCapture.php:96, also by webhook), checks-fail to failed (:45,:57, before money moves), lazy expiry (Order.php:104), cancel and replace-on-next-checkout (OrderController.php:143,:68, only while no capture id), paid to preparing to ready to collected forward only with skips stamped (Order.php:85, OrderStatus::canAdvanceTo), handover from paid or preparing with a second scan refused (PartnerOrderController.php:62-70), admin refund from the four chain statuses with stock restored only from paid (Refunds.php:25-54). Dev-only routes exist only in local and testing (web.php:32-36). The footnotes are right: `payments.status` has `failed` in the CHECK but no code sets it; a charged dead order keeps its status (OrderCapture::refundIfPaid). Arrows and labels match the code, including who triggers each.

**Conclusion:** Pass. No invented status, move or guard.
