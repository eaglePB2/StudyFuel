---
issue_id: "AF-P3-PAY-002"
name: Refund button hidden without explanation
type: Wishlist
status: Open
severity: Medium
module: "PAY"
---
### A paid, captured order with no capture id shows no Refund button and no reason.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** Refunds::refundable() (app/Services/Admin/Refunds.php:25-28) also requires payment.capture_id. ViewOrder.php:22 hides the action when it is false. An old PayPal payment whose stored response had no capture id (backfill leaves it null, add_order_refunds.php:32) looks like any refundable order but the admin gets no button and no hint. The Payment block shows 'Not captured' for the capture id (OrderResource.php:148), which is also misleading for a captured payment.
> - **Root Cause:** Hidden action, no disabled state with a tooltip.
> - **Impact:** An admin cannot tell why a paid order cannot be refunded and may think the panel is broken. The refund has to be done by hand in PayPal.
> - **Action Items:**
>   - [ ] `Backend`: Show the action disabled with a tooltip ('No PayPal capture id on record; refund in PayPal') when the order is paid-or-later and the capture id is null; show 'Missing' instead of 'Not captured' when payment.status is captured.
>   - [ ] `Frontend`: None.
