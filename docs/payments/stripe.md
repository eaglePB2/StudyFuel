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
3. Restart so the key is read: `docker compose up -d --force-recreate app queue`.

The currency is MYR. Stripe's minimum charge in MYR is RM 2.00, so a cheaper order makes Stripe refuse the session (the API answers 502 `payment_gateway_error`).

## Pay with a test card
Place an order in the app and pay on Stripe's page with card `4242 4242 4242 4242`, any future expiry, any CVC, any name/postcode. The page then redirects to `.../payments/return?order=ID`; the app sees it and calls capture, which asks Stripe whether the session is paid. Other test cards (declines, 3-D Secure): Stripe docs, "Testing".

## The webhook is optional locally
Confirm-on-return works with no webhook. The webhook only matters when the student pays but the app never reaches the return URL (phone died, tab closed): Stripe then tells the server and the order is still paid.

To try it locally you need a public URL to `POST /webhooks/stripe` (a tunnel, or the Stripe CLI's `stripe listen --forward-to localhost:8000/webhooks/stripe`, which this repo does not install). Take the signing secret it prints (`whsec_...`), put it in `STRIPE_WEBHOOK_SECRET`, restart. In production: Developers > Webhooks > add endpoint `https://<host>/webhooks/stripe`, events `checkout.session.completed` (and `checkout.session.async_payment_succeeded` for delayed methods).

An empty `STRIPE_WEBHOOK_SECRET` makes the endpoint refuse everything (400). That is intended.

## Refunds
Admin full refund (AF-P3) calls Stripe `refunds.create` on the PaymentIntent with idempotency key `refund-{order code}`; Stripe `succeeded` is stored as `COMPLETED`, `pending` as `PENDING`.

## Known gap
Stripe takes the money on its page before the server checks slot capacity and stock. An order that fails those checks after the student paid is left `failed` and the payment stays on Stripe until refunded by hand in the dashboard (the webhook logs a warning naming the order). Follow-up: refund such sessions automatically.
