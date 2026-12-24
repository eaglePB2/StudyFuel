# Stripe payments (SF-P4-CHKO)

Stripe sits **beside** PayPal behind `PaymentGateway`. Pick one with `PAYMENT_DRIVER=stripe|paypal|fake` in `backend/.env`. The app is unchanged: it opens the `approve_url` the server returns and watches for the same return/cancel URLs. Contract: `docs/api/checkout-v1.md`.

## Set the test keys
1. Stripe dashboard, **test mode** on. Developers > API keys: copy the **Secret key** (`sk_test_...`).
2. In your own `backend/.env` (never committed):
   ```
   PAYMENT_DRIVER=stripe
   STRIPE_SECRET=sk_test_...
   STRIPE_WEBHOOK_SECRET=
   ```
3. Restart so the key is read: `docker compose up -d --force-recreate app`. The `queue` worker needs no restart: it only sends queued notification mail and never resolves the payment gateway.

The currency is MYR. Stripe's minimum charge in MYR is RM 2.00, so a cheaper order makes Stripe refuse the session (the API answers 502 `payment_gateway_error`).

## Pay with a test card
Place an order in the app and pay on Stripe's page with card `4242 4242 4242 4242`, any future expiry, any CVC, any name/postcode. The page then redirects to `.../payments/return?order=ID`; the app sees it and calls capture, which asks Stripe whether the session is paid. Other test cards (declines, 3-D Secure): Stripe docs, "Testing".

## The webhook is optional locally
Confirm-on-return works with no webhook. The webhook only matters when the student pays but the app never reaches the return URL (phone died, tab closed): Stripe then tells the server and the order is still paid.

To try it locally you need a public URL to `POST /webhooks/stripe` (a tunnel, or the Stripe CLI's `stripe listen --forward-to localhost:8000/webhooks/stripe`, which this repo does not install). Take the signing secret it prints (`whsec_...`), put it in `STRIPE_WEBHOOK_SECRET`, restart. In production: Developers > Webhooks > add endpoint `https://<host>/webhooks/stripe`, events `checkout.session.completed` (and `checkout.session.async_payment_succeeded` for delayed methods).

An empty `STRIPE_WEBHOOK_SECRET` makes the endpoint refuse everything (400). That is intended.

## Minimum charge
Stripe cannot charge less than MYR 2.00 ([minimum charge table](https://docs.stripe.com/currencies#minimum-and-maximum-charge-amounts)). `POST /orders` answers 422 `amount_too_small` with `minimum_sen` below that. Config `services.stripe.min_amount_sen` / env `STRIPE_MIN_AMOUNT_SEN` (default 200), so a different settlement currency needs no code change.

## Refunds
Admin full refund (AF-P3) calls Stripe `refunds.create` on the PaymentIntent with idempotency key `refund-{order code}`; Stripe `succeeded` is stored as `COMPLETED`, `pending` as `PENDING`.

## Paid but no longer payable (automatic refund)
Stripe takes the money on its page before the server checks slot capacity, stock and expiry. When capture (the student's call or the webhook) finds the order cannot be paid any more, it asks Stripe and, if the session is paid, refunds it at once (idempotency key `refund-{code}`) and answers `payment_refunded`. The order stays `expired`/`cancelled`/`failed`; the payment becomes `refunded`. Details: `docs/api/checkout-v1.md`.

**Sweep (no webhook needed).** The scheduler runs `php artisan payments:sweep-late` every 5 minutes (`withoutOverlapping`). It looks at up to 100 orders that are `expired`, `failed` or `cancelled`, were created in the last 3 days, and whose Stripe payment is not `refunded` and whose stored session is not already `expired` at Stripe. For each it calls the same `OrderCapture::refundIfPaid` as the capture call and the webhook: the order row is locked and its status re-checked, Stripe is asked whether the session is paid, and a paid one is refunded with idempotency key `refund-{code}`. So two runs, or a run racing a capture call or the webhook, refund once. Orders are taken least recently looked at first (`payments.updated_at`, which the sweep touches after every look that did not refund), so orders that never resolve rotate through the batch instead of starving newer late payments. If Stripe answers `charge_already_refunded` (staff refunded it by hand in the dashboard), the payment is recorded as `refunded` with no refund id and leaves the set. Any other Stripe error or a refused refund is logged (`warning` / `error`), counted in the summary line ("N error(s)") and the command exits 1; the order stays `captured` and eligible for the next run. `schedule:run` reports the non-zero exit as a failed task (so it is also logged every run while an order stays stuck, up to 3 days) but still runs the other events and the next sweep, and the overlap lock is released; the lock is `withoutOverlapping(10)` (Laravel's default is 1440 minutes, so a killed run would block the sweep for a day) and only an optimisation, since the row lock and idempotency key make a concurrent run harmless. An automatic refund writes one audit entry (`order.refunded_automatically`, no admin, shown as "System") in the refund's transaction, is recorded on the payment row (`refunded`, `refund_id`, `refunded_at`) and in the log, and the order keeps its terminal status. The admin refund also accepts `charge_already_refunded`: it records the order and payment as refunded with no refund id and tells the admin so. **Deploy order:** run `php artisan migrate` before the new code serves traffic or runs the sweep: the audit entry has a null `admin_id`, which older schemas reject (the insert would roll the refund back, to be retried after migrating). Rolling that migration back is refused while System entries exist. This closes SF-P4-CHKO-131: the webhook is now only a faster path, not required for the refund. PayPal never takes money before capture, so it is not swept.

Why the gap exists at all: a Checkout Session cannot expire sooner than 30 minutes after creation, and we use 31; the order expires after 15 (`order_ttl_minutes`). They cannot be aligned. The webhook logs what happened: `info` for an automatic refund or an unpaid session, `warning` only when the student is charged and the automatic refund failed (the webhook then answers 503 so Stripe retries with backoff; the student's next capture call also retries; if it keeps failing, refund in the dashboard).

Limit: a student who pays at minute 14 but whose webhook and return call both arrive after minute 15 is refunded, not served. Rare, and the student keeps the money.
