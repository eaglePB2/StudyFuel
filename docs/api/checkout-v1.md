# Checkout API v1 (SF-P4)

The contract between `backend/` and `app/` for phase SF-P4 Cart & Checkout. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions (JSON, bearer token, error format) are the ones in `auth-v1.md`; resources reused from `browse-v1.md`.

## Decisions (agreed 2026-11-30)
- **One stall per cart, one stall per order.** One order = one pickup = one QR code (P5).
- **The cart lives on the phone.** There is no cart table. The app sends `food_id` + `quantity`; the server prices everything and computes the total. A price the app shows is only a hint until `quote` returns.
- **Pickup is ASAP by default.** The order is ready from `paid_at + prep_minutes`. Optional 15-minute pickup slots (SF-P7) are in `pickup-slots-v1.md`: the quote gains `slots`, `POST /orders` gains `pickup_at`, capture gains `422 slot_unavailable`.
- **Payment is server-side only**, behind a `PaymentGateway` interface. No payment secret ever reaches the app.

## Access
Every endpoint needs `auth:sanctum`, an active account, a verified email, and role **student** (403 `forbidden` otherwise). A student only ever sees their own orders; another student's order is 404 `not_found`.

## Data model
| Table | Columns | Notes |
|---|---|---|
| `orders` | `id`, `code` (unique, e.g. `SF-7K3Q9P`), `user_id`, `merchant_id`, `status`, `total_sen` (int), `expires_at`, `paid_at` (nullable), timestamps | `code` is what students and stalls read out; 6 chars from an alphabet without 0/O/1/I. |
| `order_items` | `id`, `order_id`, `food_id`, `name`, `unit_price_sen`, `quantity`, `line_total_sen` | `name` and `unit_price_sen` are **copied** at order time; later menu edits never change an old order. |
| `payments` | `id`, `order_id`, `driver` (`paypal`/`stripe`/`fake`), `provider_order_id` (unique), `status` (`created`/`captured`/`refunded`), `amount_sen`, `captured_at`, `capture_id`, `refund_id`, `refund_status`, `refunded_at`, `payload` (json, provider response), timestamps | Unique `provider_order_id` makes capture idempotent; unique `order_id` allows one payment per order. |

`orders.status`: `pending_payment`, `paid`, `failed`, `expired`, `cancelled` here; `preparing`, `ready`, `collected` and `refunded` come after `paid` (see [orders-v1.md](orders-v1.md)).

- Money is integer sen (MYR). `total_sen` = sum of `line_total_sen`; no fees, tax or service charge.
- A `pending_payment` order whose `expires_at` (created + 15 min) has passed **is** expired: every read and write treats it as `expired` and saves that status when it touches the row. The `orders:expire` command (scheduled every minute by the `scheduler` compose service) sweeps them too; the lazy check is the backstop. **Exception: an order whose payment already has a `capture_id` (charged) never expires and is never cancelled** (not by reads, cancel or a new order); the capture retry finishes it `paid`.
- Creating a new order sets the student's other `pending_payment` orders to `cancelled`. Order creation is serialised per student (the student row is locked inside the transaction).

## Order rules
Checked by `quote`, again by `POST /orders`, and stock again at capture.
| Rule | Fails as |
|---|---|
| Merchant visible (`is_active`) | `merchant_unavailable` |
| Merchant has an opening-hours row for now (today open, outside its break) | `merchant_closed` |
| Merchant is not paused (`is_paused`, [partner-store-v1.md](partner-store-v1.md)) | `merchant_paused` |
| Not within `order_cutoff_minutes` (30) of `closes_at` or `break_starts_at` | `closing_soon` |
| Every `food_id` belongs to `merchant_id` and is visible | line problem `unavailable` |
| `stock > 0` | line problem `sold_out` |
| `quantity <= stock` | line problem `insufficient_stock` (with `stock`) |
| 1–20 lines, each `quantity` 1–20, no duplicate `food_id` | 422 field validation |

`order_cutoff_minutes` and `prep_minutes` (30) live in `config/studyfuel.php`.

## Request body (quote and create)
```json
{ "merchant_id": 3, "pickup_at": null, "items": [ { "food_id": 41, "quantity": 2 }, { "food_id": 44, "quantity": 1 } ] }
```
`pickup_at` is optional (`null` = ASAP); only `POST /orders` uses it, see [pickup-slots-v1.md](pickup-slots-v1.md). `merchant_id` and `food_id` are positive integers; `items` has 1-20 lines with distinct `food_id`.

## Resources
**Quote**
```json
{
  "merchant": { "id": 3, "name": "Kopi Corner (demo)", "image_url": null, "tags": ["coffee"], "is_open_now": true, "is_paused": false, "paused_until": null },
  "lines": [
    { "food_id": 41, "name": "Nasi Lemak Ayam", "unit_price_sen": 850, "quantity": 2, "line_total_sen": 1700, "stock": 12, "problem": null },
    { "food_id": 44, "name": "Teh Tarik", "unit_price_sen": 250, "quantity": 1, "line_total_sen": 250, "stock": 0, "problem": "sold_out" }
  ],
  "total_sen": 1700,
  "blocking": null,
  "can_order": false,
  "prep_minutes": 30,
  "slots": { ... }
}
```
- `slots`: the pickup-slot listing of [pickup-slots-v1.md](pickup-slots-v1.md).
- `problem`: `null`, `unavailable`, `sold_out`, `insufficient_stock`. For `unavailable`, `name`/`unit_price_sen` are `null` and `line_total_sen` is 0.
- `total_sen` counts only lines with no problem.
- `blocking`: `null`, `merchant_unavailable`, `merchant_closed`, `merchant_paused`, `closing_soon` (first failing rule, in that order).
- `can_order` = `blocking == null` and no line has a problem.
- **Price changes are detected by the app**: it compares its cached price with `unit_price_sen` and marks the line "Price updated". The server does not know what the app showed.

**Order**
```json
{
  "id": 501, "code": "SF-7K3Q9P", "status": "paid",
  "merchant": { "id": 3, "name": "Kopi Corner (demo)" },
  "items": [ { "id": 9, "food_id": 41, "name": "Nasi Lemak Ayam", "unit_price_sen": 850, "quantity": 2, "line_total_sen": 1700, "rating": null } ],
  "total_sen": 1700,
  "created_at": "2026-11-30T09:00:00+08:00", "expires_at": "2026-11-30T09:15:00+08:00",
  "paid_at": "2026-11-30T09:01:10+08:00", "pickup_at": null, "ready_at": "2026-11-30T09:31:10+08:00",
  "pickup_token": "...", "status_times": { ... }, "can_rate": false, "refund": null
}
```
Without a pickup slot, `ready_at` = `paid_at + prep_minutes`, `null` until paid; with one it is the slot time. Times are ISO 8601 in `config('studyfuel.timezone')`. The fields added after P4 (`pickup_token`, `status_times`, `can_rate`, `refund`, item `rating`) are explained in [orders-v1.md](orders-v1.md).

## Endpoints

### `POST /checkout/quote`
Prices a cart. Never writes. **200** `{ "data": Quote }` even when `can_order` is false (problems are data, not errors). **404** `not_found` if `merchant_id` doesn't exist. **422** field validation for a malformed body.

### `POST /orders`, throttled 10/min per user
Runs the same rules, creates the order (`pending_payment`) and the gateway order, in one transaction.
**201**
```json
{ "data": Order, "payment": { "approve_url": "https://www.sandbox.paypal.com/checkoutnow?token=... (PayPal) or https://checkout.stripe.com/c/pay/cs_test_... (Stripe)", "return_url": "http://10.0.2.2:8000/payments/return?order=501", "cancel_url": "http://10.0.2.2:8000/payments/cancel?order=501" } }
```
- The app opens `approve_url` in an in-app web view and watches navigation: a URL starting with `return_url` means approved (call capture); one starting with `cancel_url` means the student backed out (call cancel). The app never builds these URLs itself.
- `return_url`/`cancel_url` and the fake driver's `approve_url` use the **request's** host, so they work from the emulator (`10.0.2.2`). `GET /payments/return` and `/payments/cancel` (web routes) render a plain "You can close this page" page in case a browser does load them.
- **422** `{message, code: "cart_invalid", quote: Quote}` when any rule fails; the app shows the quote's problems.
- **422** `{message, code: "amount_too_small", minimum_sen, quote}` when the total is below the gateway's smallest charge (`PaymentGateway::minimumAmountSen()`: Stripe = `STRIPE_MIN_AMOUNT_SEN`, default 200 = MYR 2.00, per Stripe's minimum-charge table at https://docs.stripe.com/currencies#minimum-and-maximum-charge-amounts; PayPal and fake: none). Checked before anything is cancelled or created, so the student's pending order survives. The app needs `minimum_sen` from this body: it shows "below the minimum of RM x.xx" with the server's figure (never a hard-coded one) and a Back to cart button (`CheckoutMessages.belowMinimum`, `checkout_body.dart`).
- **502** `{message, code: "payment_gateway_error"}` if the gateway can't create its order; nothing is saved.

### `POST /orders/{id}/capture`
Collects the payment (`App\Services\OrderCapture`, shared with the Stripe webhook) in three steps. (1) One DB transaction: lock the order and its foods (`FOR UPDATE`), re-check stock and visibility. (2) The gateway's capture; on success the payment is saved as `captured` (with `capture_id`) in its own commit. (3) One DB transaction: decrement stock (never below 0), set `paid` / `paid_at`. Once a capture id is stored, a retry skips steps 1 and 2: no stock, visibility or expiry check, no second charge; it only finishes `paid` (so a charged order is never `failed`, whatever stock did meanwhile).
- **200** `{ "data": Order }` when paid. **Idempotent**: an already-paid order returns 200 with no second capture.
- **422** `order_expired` past `expires_at`; `order_not_payable` if `cancelled`/`failed`.
- **422** `out_of_stock`: stock dropped below a quantity before capture. The gateway capture is **not** called, the order becomes `failed`, the student is not charged.
- **422** `payment_refunded` (**Stripe only**): the order could not be paid any more (`order_expired`, `order_not_payable`, `out_of_stock` or `slot_unavailable` above) **and Stripe says the student had already paid**, so the server refunded it in full and wrote a System audit entry (`order.refunded_automatically`, `admin_id` null). The order keeps its terminal status (`expired`/`cancelled`/`failed`), its payment becomes `refunded` (`refund_id`, `refunded_at`). The app maps `payment_refunded` to its own copy (`CheckoutMessages`). Calling capture again (or the webhook arriving) answers the same, with no second refund. If the refund itself fails the original error code is answered, the failure is logged, and the next capture call or webhook retry tries again.
- **422** `slot_unavailable` (order with a pickup slot): the slot passed or filled up before the money moved. The order becomes `failed`; body `{message, code}` without a quote. See [pickup-slots-v1.md](pickup-slots-v1.md).
- **422** `payment_declined`: the gateway says the payment wasn't approved or was declined. The order stays `pending_payment` so the student can retry before expiry.
- **502** `payment_gateway_error`: gateway unreachable. Nothing changes; retry is safe (the provider's idempotency key is the order `code`).

### `POST /orders/{id}/cancel`
Student backed out of payment. `pending_payment` → `cancelled`, **200** `{ "data": Order }`. Already cancelled: 200. Any other status, or a charged order (capture id stored, not yet `paid`): 422 `order_not_payable`.

### `GET /orders/{id}`
**200** `{ "data": Order }`. The list endpoint `GET /orders` is in [orders-v1.md](orders-v1.md).

## Payment gateway
`App\Payments\PaymentGateway` with `createOrder(Order): GatewayOrder{providerOrderId, approveUrl}` and `capture(Payment): CaptureResult{captured|declined, payload, captureId}`, `refund(Payment, reason): RefundResult`; transport failures throw `PaymentGatewayException` (→ 502).
- **`paypal`**: Orders v2 REST (`intent: CAPTURE`, currency `MYR`), OAuth client-credentials token cached until expiry, `Http` client with timeouts. Base URL from `PAYPAL_MODE` (`sandbox` → `api-m.sandbox.paypal.com`, `live` → `api-m.paypal.com`). Keys from `PAYPAL_CLIENT_ID` / `PAYPAL_CLIENT_SECRET` via `config/services.php`, **only** in `backend/.env` (gitignored); `.env.example` lists the names with empty values.
- **`fake`**: no network. `approve_url` is a dev-only page `GET /dev/fake-paypal/{providerOrderId}` (a neutral "Card payment (demo)" page, ids `DEMO-...`, shown as "Demo" in the admin) with "Pay" and "Cancel" links that redirect to the order's return/cancel URL. Capture succeeds after Pay, returns `declined` otherwise. The route exists only when the fake driver is active and `APP_ENV` is `local` or `testing` (`FakeGateway::devPageEnabled()`).
- Driver from `PAYMENT_DRIVER`, **no default** (fail closed): `fake` is accepted only when `APP_ENV` is `local` or `testing`; any other environment needs `PAYMENT_DRIVER=stripe` or `paypal`, otherwise checkout and capture answer 502 `payment_gateway_error` and the server logs the config error (no secrets), never falling back to fake. Pest and the emulator integration tests use `fake`. The real sandbox check sets `PAYMENT_DRIVER=paypal` and restarts `app` (`docker compose up -d --force-recreate app`). `queue` needs no restart: it only sends queued notification mail and never resolves the gateway.
- **`paypal` capture answer**: sent with `Prefer: return=representation` (PayPal's default answer is minimal, without capture details). A `COMPLETED` order whose answer has no `purchase_units.0.payments.captures.0` is never read as declined: the gateway GETs the order and decides from that, and if the details are still missing it answers 502 (retry is safe: same `PayPal-Request-Id`, an already captured order is looked up). A capture that is not `COMPLETED` (e.g. `PENDING`) is still `payment_declined` (no status for "received, not settled" exists yet).
- **`stripe`**: Stripe Checkout, the hosted page (`mode=payment`, currency `myr`, one line item of the server's `total_sen`). `provider_order_id` is the Checkout Session id (`cs_...`); `approve_url` is the session url; success/cancel URLs are the same `return_url`/`cancel_url` as above, so the app needs no change. The student pays on Stripe's page *before* capture, so capture only confirms: it retrieves the session server-side and counts it paid only on `payment_status = paid` (amount, currency and order id must match, else 502). `capture_id` is the PaymentIntent id (`pi_...`), which a refund needs. Idempotency key: `order-{code}` on create, `refund-{code}` on refund. Key from `STRIPE_SECRET` (config `services.stripe`). Setup and the optional webhook: `docs/payments/stripe.md`.
- **Webhook** `POST /webhooks/stripe` (Stripe only; no auth, no CSRF, throttled 120/min): `checkout.session.completed` and `checkout.session.async_payment_succeeded` run the same `OrderCapture` as the capture call, so webhook and capture in either order give one payment. A bad, stale or missing `Stripe-Signature`, or an empty `STRIPE_WEBHOOK_SECRET`, answers 400 and changes nothing. If Stripe cannot be asked it answers 503 (Stripe retries). PayPal has no webhook: capture-on-return plus idempotent capture covers it.
- **Stripe pays before capture** (`PaymentGateway::paysBeforeCapture()`): the money is taken before the capture checks run, and a Checkout Session lives 31 minutes (Stripe's minimum is 30) against the order's 15, so a student can pay for an order that is already `expired`/`cancelled` (or replaced by a newer one). Whenever capture, from the student or the webhook, finds such an order, `OrderCapture::refundIfPaid` asks Stripe, and if the session is paid, refunds it automatically (idempotency key `refund-{code}`, serialised on the order row) and answers `payment_refunded`. Order status is *not* set to `refunded`: that status is the admin refund of a paid order (stall queue, sales and restock rules); the payment row carries the refund. PayPal never takes money before capture, so it is unaffected.

## Error codes added
| Status | `code` |
|---|---|
| 403 | `forbidden` (non-student) |
| 422 | `cart_invalid` (with `quote`), `order_expired`, `order_not_payable`, `out_of_stock`, `payment_declined`, `payment_refunded`, `amount_too_small`, `slot_unavailable` (SF-P7, `pickup-slots-v1.md`) |
| 502 | `payment_gateway_error` |

## Seed data
`BrowseDemoSeeder` already gives four demo stalls with stock. Add nothing real; any demo order data must be clearly fictional.

## Out of scope for P4
Order list, kitchen and pickup states, QR pickup, rating (P5). Refunds, webhooks, live PayPal. Merchant views (PF).
