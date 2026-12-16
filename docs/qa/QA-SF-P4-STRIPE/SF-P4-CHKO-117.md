---
issue_id: "SF-P4-CHKO-117"
name: Paid on Stripe after order ended
type: Wishlist
status: Open
severity: Medium
module: "CHKO"
---
### A student who pays on Stripe after the order expired, was cancelled or failed is charged with no order and no automatic refund.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Money safety / documented known gap (docs/payments/stripe.md Known gap)
> - **Observation:** StripeGateway.php:20 gives the session 31 minutes while the order lives 15 (config/studyfuel.php:27), so the last 16 minutes of the Stripe page are payable for an order that has expired. A cancelled order (OrderController::cancel) or a later order that cancels earlier pending ones leaves its session open as well. When the money arrives, OrderCapture.php:27-34 answers order_expired/order_not_payable and StripeWebhookController.php:57-60 only writes a log warning. Tested at StripeGatewayTest.php 'warns when a paid session belongs to an order that cannot be paid any more'.
> - **Root Cause:** Stripe requires a 30+ minute session; nothing expires the session when the order ends, and there is no refund on that path.
> - **Impact:** A real student can lose money until staff read the log and refund by hand. Disclosed in the docs, rare for the happy path, hence Wishlist and not a Bug; the PO should decide before live keys.
> - **Action Items:**
>   - [ ] `Backend`: Expire the session (stripe checkout.sessions.expire) when the order is cancelled, expires or fails; or refund automatically when the webhook finds a paid session for a dead order; at least surface it in the admin panel, not only the log.
>   - [ ] `Frontend`: None
