---
issue_id: "SF-P4-CHKO-131"
name: Refund needs a capture or webhook call
type: Wishlist
status: Closed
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
>   - [x] `Backend`: Say in docs/payments/stripe.md that the webhook is required in production for the automatic refund; consider a scheduled sweep of captured-or-open Stripe sessions of dead orders. Done: `payments:sweep-late` (every 5 min) runs OrderCapture::refundIfPaid for recent dead orders, so no webhook is needed; docs/payments/stripe.md updated.
>   - [ ] `Frontend`: None
> [!success] Resolution
> Closed 2026-12-24 by the scheduled `payments:sweep-late` command (backend/app/Console/Commands/SweepLatePayments.php, scheduled in backend/routes/console.php). QA: docs/qa/QA-SF-P4-REFUNDSWEEP/.
