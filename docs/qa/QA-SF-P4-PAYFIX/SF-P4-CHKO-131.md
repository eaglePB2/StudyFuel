---
issue_id: "SF-P4-CHKO-131"
name: Refund needs a capture or webhook call
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### Nothing refunds a paid late session unless the app calls capture or the optional webhook is configured.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Known limit, documented only in part
> - **Observation:** OrderCapture::refundIfPaid runs only from capture(). A student who pays on Stripe after the order ended and closes the app, with no STRIPE_WEBHOOK_SECRET set, stays charged; docs/payments/stripe.md calls the webhook optional. The 'minute 14' limit is documented; this one is not.
> - **Root Cause:** Event-driven design, no sweeper.
> - **Impact:** Unrefunded money until noticed.
> - **Action Items:**
>   - [ ] `Backend`: Say in docs/payments/stripe.md that the webhook is required in production for the automatic refund; consider a scheduled sweep of captured-or-open Stripe sessions of dead orders.
>   - [ ] `Frontend`: None
