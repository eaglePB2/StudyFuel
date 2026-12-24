# 0007. Refund late Stripe payments with a scheduled sweep, webhook optional

- Status: Accepted (behaviour as merged on `main`; hardening of the sweep is in progress)
- Date: 2026-12-24 (commit `75a81e1`, merged in `34220c1`; closes QA item SF-P4-CHKO-131). The earlier automatic refund on capture or webhook came on 2026-12-17 (`b2c7c80`).
- Scope: Stripe payments for orders that already ended. PayPal and the fake driver are not swept ([0005](0005-server-side-payments-behind-gateway.md)).

## Context

Stripe takes the student's money on its own page before the server checks stock, slot and expiry. A Checkout Session cannot live less than 30 minutes and the app uses 31, while an unpaid order expires after 15 (`order_ttl_minutes`). So a student can pay for an order that is already `expired`, `cancelled` or `failed`. These cannot be aligned ([docs/payments/stripe.md](../payments/stripe.md), "Paid but no longer payable").

The first fix refunded such a payment when the capture call or the Stripe webhook found it. QA then recorded the gap: the refund ran only from `capture()`, so a student who paid late and closed the app, with no `STRIPE_WEBHOOK_SECRET` set, stayed charged. Root cause given: "Event-driven design, no sweeper" ([SF-P4-CHKO-131](../qa/QA-SF-P4-PAYFIX/SF-P4-CHKO-131.md)).

## Decision

Add a scheduled command, `payments:sweep-late`, that refunds such payments without needing a webhook. The webhook stays as a faster path, not a requirement ([docs/payments/stripe.md](../payments/stripe.md)).

- **Schedule.** Every 5 minutes, with `withoutOverlapping` ([backend/routes/console.php](../../backend/routes/console.php)).
- **Selection.** Up to 100 orders per run (`BATCH`) that are `expired`, `failed` or `cancelled`, created within the last 3 days (`WINDOW_DAYS`), whose payment driver is Stripe, not already `refunded`, and whose stored session is not already `expired` at Stripe ([backend/app/Console/Commands/SweepLatePayments.php](../../backend/app/Console/Commands/SweepLatePayments.php)::handle).
- **One refund path.** Each order goes through [backend/app/Services/OrderCapture.php](../../backend/app/Services/OrderCapture.php)::refundIfPaid, the same method the capture call and the webhook use. It locks the order row, re-checks status, asks Stripe whether the session is paid, and refunds with idempotency key `refund-{code}`. A run racing a capture call, the webhook or another run therefore refunds once ([QA report](../qa/QA-SF-P4-REFUNDSWEEP/SF-P4-REFUNDSWEEP-00-Report.md), item SF-P4-CHKO-160).
- **Failures.** A Stripe error or failed refund is logged and the order stays eligible for the next run; one failing order does not stop the batch.
- **Audit entry with no actor.** An automatic refund (or recording a charge already refunded by hand) writes one `order.refunded_automatically` entry through `Audit::recordSystem`, inside the refund's transaction, with `admin_id` null (the Filament audit log shows "System"); decided 2026-12-24. Nothing is written for a refused refund or when nothing was paid. It is also recorded on the payment row (`refunded`, `refund_id`, `refunded_at`) and in the log. The order keeps its terminal status; `refunded` order status stays reserved for an admin refund of a paid order ([docs/payments/stripe.md](../payments/stripe.md)).

## Alternatives rejected

- **Webhook only.** QA item SF-P4-CHKO-131 found it leaves late payments unrefunded when the webhook is not configured.
- **Making the webhook mandatory in production.** The item's action item reads: "Say in docs/payments/stripe.md that the webhook is required in production for the automatic refund; consider a scheduled sweep of captured-or-open Stripe sessions of dead orders." The recorded resolution is the sweep, so no webhook is needed ([SF-P4-CHKO-131](../qa/QA-SF-P4-PAYFIX/SF-P4-CHKO-131.md)).
- **Aligning the session and order lifetimes.** Stated as not possible: Stripe's 30-minute minimum against the 15-minute order lifetime ([docs/payments/stripe.md](../payments/stripe.md)).
- **A new gateway method for the sweep.** The reviewers note the author used `StripeGateway` directly and added no new gateway method; they judged it consistent with the webhook path ([QA report](../qa/QA-SF-P4-REFUNDSWEEP/SF-P4-REFUNDSWEEP-00-Report.md), section 4). The author's reasons are not recorded.

## Consequences

- Inference: with the 5-minute schedule, a late payment is refunded within about one sweep interval, with no webhook. The sources do not state a service-level promise.
- Known limit: a student who pays at minute 14 whose webhook and return call both arrive after minute 15 is refunded, not served ([docs/payments/stripe.md](../payments/stripe.md)).
- The QA verdict was PASS with open wishlist items ([QA report](../qa/QA-SF-P4-REFUNDSWEEP/SF-P4-REFUNDSWEEP-00-Report.md)). Hardening is in progress.
- Tests: [backend/tests/Feature/Orders/SweepLatePaymentsTest.php](../../backend/tests/Feature/Orders/SweepLatePaymentsTest.php).
