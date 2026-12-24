# 0005. Server-side payments behind a PaymentGateway interface

- Status: Accepted
- Date: 2026-11-28 for server-side payments behind an interface with a fake driver (first commit of [CLAUDE.md](../../CLAUDE.md), `382b66f`); 2026-12-16 for the Stripe driver (merge `b28cc4e`); 2026-12-23 for "Stripe in use, PayPal sandbox driver kept" (`ac27698`)
- Scope: how a student's money is collected and refunded. Late-payment refunds are in [0007](0007-late-payment-refund-sweep.md).

## Context

In the 2023-24 app, PayPal ran inside the Flutter app and its client id and secret were in the app's own payment code ([case study](../case-study.md), comparison table and the note under it). The order total also lived in the app ([legacy reference](../reference/legacy-fyp/README.md), "Known flaws").

## Decision

All payment calls run on the server, behind one interface. The server computes totals. No payment secret goes into the app ([CLAUDE.md](../../CLAUDE.md), Stack decisions, "Payment").

- **Interface.** [backend/app/Payments/PaymentGateway.php](../../backend/app/Payments/PaymentGateway.php) has `createOrder`, `capture`, `refund`, `paysBeforeCapture` and `minimumAmountSen`.
- **Driver choice by configuration.** `PAYMENT_DRIVER` selects the driver ([backend/config/services.php](../../backend/config/services.php); binding in [backend/app/Providers/PaymentServiceProvider.php](../../backend/app/Providers/PaymentServiceProvider.php)). It has no default, so an unset or unknown value is refused.
- **Three drivers.** `stripe` (test mode, the driver in use), `paypal` (sandbox driver kept) and `fake` (no network; accepted only in `local` and `testing`, otherwise refused, "fail closed") ([checkout-v1.md](../api/checkout-v1.md), gateway section). Classes: [StripeGateway](../../backend/app/Payments/StripeGateway.php), [PayPalGateway](../../backend/app/Payments/PayPalGateway.php), [FakeGateway](../../backend/app/Payments/FakeGateway.php).
- **Same app flow for every driver.** The server returns an `approve_url`; the app opens it and watches the return and cancel URLs, so the app does not change per provider ([docs/payments/stripe.md](../payments/stripe.md)).
- **Shared capture path.** Both the student's capture call and the Stripe webhook run through one service, `OrderCapture`, so either order of arrival gives one payment ([backend/app/Services/OrderCapture.php](../../backend/app/Services/OrderCapture.php)::capture; [Stripe QA report](../qa/QA-SF-P4-STRIPE/SF-P4-STRIPE-00-Report.md)).
- **Secrets stay on the server.** Keys come from the backend's own, untracked `.env` file through `config/services.php`; [backend/.env.example](../../backend/.env.example) lists names with empty values and `PAYMENT_DRIVER=fake`.
- **Stripe specifics.** Hosted Checkout, currency MYR, one line item of the server's total, idempotency keys per order and per refund. The student pays before capture, so capture only confirms (`paysBeforeCapture`) ([checkout-v1.md](../api/checkout-v1.md)). Stripe's minimum charge of MYR 2.00 is checked up front ([docs/payments/stripe.md](../payments/stripe.md), "Minimum charge").

## Alternatives rejected

- **Payment inside the app (the legacy design).** Excluded by "No payment secret ever goes into the app" and listed as a flaw to fix.
- **Remove the PayPal driver once Stripe worked.** The product owner decided on 2026-12-23 that the PayPal driver stays ([QA item SF-P1-CORE-154](../qa/QA-SF-P1-DOCSWISH/SF-P1-CORE-154.md)). The documents say it stays "until the driver code is removed"; no reason is written there.
- **Tests against a real provider.** The `fake` driver exists so tests and demos make no network calls ([architecture README](../architecture/README.md), payment section).

Why Stripe was added beside PayPal is not written in the commit message or the docs I checked. One related fact is recorded: PayPal pending-payment handling is deferred "until a working sandbox is available" ([case study](../case-study.md); [SF-P4-CHKO-001](../qa/QA-SF-P4-API/SF-P4-CHKO-001.md)). The sources do not link that to the Stripe decision.

## Consequences

- Inference: swapping or adding a provider touches a driver class and the provider binding, not the app. The Stripe change did extract `OrderCapture` from the controller and add a migration for `payments.driver` (commit `1b5bc37`), and the app needed only neutral label fixes ([SF-P4-CHKO-118](../qa/QA-SF-P4-STRIPE/SF-P4-CHKO-118.md)).
- PayPal returns no pending state: a `PENDING` capture is answered as `payment_declined` and handling it is deferred ([SF-P4-CHKO-001](../qa/QA-SF-P4-API/SF-P4-CHKO-001.md); [checkout-v1.md](../api/checkout-v1.md)).
- Stripe takes money before the server checks stock, slot and expiry, so a paid order can no longer be payable. That is handled by an automatic refund ([0007](0007-late-payment-refund-sweep.md)).
- PayPal has no webhook; capture on return plus idempotent capture covers it ([checkout-v1.md](../api/checkout-v1.md)).
- The Stripe webhook is optional locally and refuses everything while `STRIPE_WEBHOOK_SECRET` is empty ([docs/payments/stripe.md](../payments/stripe.md)).
