---
issue_id: "SF-P4-CHKO-120"
name: Webhook warning wrong for unpaid session
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The webhook logs 'refund if it was paid' even when the session simply was not paid yet (async methods).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Observability
> - **Observation:** StripeWebhookController.php:57-60 logs the warning for any JsonResponse from OrderCapture, including payment_declined returned when a checkout.session.completed event carries payment_status unpaid (delayed method such as a bank redirect). The async_payment_succeeded event handles it later, so the warning is noise and trains staff to ignore it. Test 'asks Stripe itself' only checks status, not the log.
> - **Root Cause:** All error answers are treated alike.
> - **Impact:** Real dead-order cases (SF-P4-CHKO-117) get lost among false alarms.
> - **Action Items:**
>   - [ ] `Backend`: Log the warning only for order_expired, order_not_payable, slot_unavailable and out_of_stock; ignore payment_declined.
>   - [ ] `Frontend`: None
