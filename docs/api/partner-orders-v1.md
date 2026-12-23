# Partner Orders API v1 (PF-P1)

The contract between `backend/` and `app/` for phase PF-P1 Orders, the stall side of `orders-v1.md`. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions (JSON, bearer token, error format) are in `auth-v1.md`; order statuses and the pickup token are in `orders-v1.md`.

## Decisions (agreed 2026-12-02)
- **The stall moves an order forward**: `paid → preparing → ready`, and marks it `collected` at handover. This replaces the dev-only advance command for real use.
- **Handover**: the stall scans the student's pickup QR (`studyfuel:pickup:{token}`), or types the order code as a fallback.
- **No refusal or refund** of a paid order in PF.
- **New-order alert** by polling while the app is open: sound plus vibration. No push.

## Access
`auth:sanctum`, active, verified, role **merchant**: a new `merchant` middleware, the twin of `student`, gives 403 `forbidden` otherwise. A merchant account owns exactly one shop (`merchants.user_id`, unique). A merchant user with no shop row gets 403 `forbidden`. Another shop's order is 404 `not_found`. All queries are scoped to `auth()->user()->merchant`.

## Resource: PartnerOrder
```json
{
  "id": 501, "code": "SF-7K3Q9P", "status": "preparing",
  "customer": "Aina R.",
  "items": [ { "name": "Nasi Lemak Ayam", "quantity": 2 }, { "name": "Teh Tarik", "quantity": 1 } ],
  "item_count": 3, "total_sen": 1950,
  "paid_at": "2026-12-02T09:01:10+08:00", "pickup_at": null, "ready_at": "2026-12-02T09:31:10+08:00", "refunded_at": null,
  "status_times": { "paid": "…", "preparing": "…", "ready": null, "collected": null }
}
```
- `customer` uses the same rule as `reviewer` in `orders-v1.md`: the first word of the name, plus the first letter of the last word, plus `.`. Never the email or phone.
- `items` are the order lines' copied names and quantities, in line order.
- SF-P7: the order has `pickup_at` (ISO time or `null` = ASAP) and, for a slotted order, `ready_at` is the slot time. `active` is sorted by `coalesce(pickup_at, paid_at + prep_minutes)` ascending, then `id` (see `pickup-slots-v1.md`).
- `ready_at` is the estimate (`paid_at + prep_minutes`, or the slot time for a slotted order). It is still sent for a refunded order; the app must not show it there (AF-P3-ORDR-004). `status_times` holds the actual times.
- The pickup token is **never** returned to the stall.

## Endpoints

### `GET /partner/orders?scope=active|history&page=N`
`scope` is required (422 otherwise). 20 per page, Laravel paginator `{data: PartnerOrder[], meta, links}`.
- `active`: `paid`, `preparing`, `ready`, ordered by effective ready time ascending (slot time, or `paid_at + prep_minutes` for ASAP), then `id`: what to cook next. (Before SF-P7: `paid_at`.)
- `history`: `collected` and `refunded` (AF-P3), newest first by `refunded_at` (else `collected_at`). A refunded order has `status: "refunded"` and `refunded_at` (ISO; `null` on every other order). The active queue never shows one.
- Never-paid orders (`pending_payment`, `expired`, `cancelled`, `failed`) never appear.

### `GET /partner/orders/{id}`
**200** `{ "data": PartnerOrder }`. **404** `not_found` if it isn't this shop's order or was never paid. A refunded order can be read here (history detail) but never advanced or handed over.

### `POST /partner/orders/{id}/advance`, throttled 60/min per user
Body `{ "status": "preparing" | "ready" }`. Forward only along `paid → preparing → ready`. A skipped step gets the same timestamp, as the dev command does. Runs under `lockForUpdate` on the order.
- **200** `{ "data": PartnerOrder }`.
- **422** `invalid_transition`: same-step or backwards move, the status `collected` (use handover), an invalid value, or an order that isn't active.
- **404** `not_found`: not this shop's order, never paid, or refunded (a refunded order can be read but never advanced).

### `POST /partner/handover`, throttled 30/min per user
Body: exactly one of `{ "pickup_token": "…" }` (the part after `studyfuel:pickup:`) or `{ "code": "SF-7K3Q9P" }`. `code` is case-insensitive and trimmed; the app may send it without the `SF-` prefix, and the server adds it.
- Looks the order up **only among this shop's orders**.
- Any active status (`paid`, `preparing`, `ready`) → `collected`, under `lockForUpdate`. Skipped steps get the same timestamp (a stall may hand over without tapping Ready first).
- **200** `{ "data": PartnerOrder }`: the app shows the code, customer and items as "Handed over".
- **422** `already_collected` with `{ message, code, order: PartnerOrder }`, so the stall can see when it was handed over.
- **404** `not_found`: unknown token or code, another shop's order, a never-paid order, or a refunded order. These all get the same response, so the endpoint never confirms that someone else's order exists.
- **422** field validation: neither or both fields, or a malformed value.

## Dev-only helper (for integration tests)
`POST /dev/partner/demo-order` (web route, CSRF-exempt, no auth, registered only when `APP_ENV` is `local` or `testing`, as `/dev/orders/{code}/advance`). Body `{ "merchant_email": "merchant@studyfuel.test" }`.
- Creates a `paid` order at that merchant's shop for a fixed demo student account (`demo-student@studyfuel.test`, created if missing, verified). It uses 1–2 of the shop's visible foods, copies prices as checkout does, sets `pickup_token` and `paid_at`, and creates **no** payment row and no stock change.
- **201** `{ "data": { "id", "code", "pickup_token" } }`. The token is returned so the integration test can submit it as if scanned.
- **404** if the merchant or shop is unknown, **422** if the shop has no visible food.

## Error codes added
| Status | `code` |
|---|---|
| 422 | `already_collected` (with `order`) |

`invalid_transition` (from `orders-v1.md`) is now used by a real endpoint too.

## App notes
- **Merchant shell tabs** (`merchant_shell.dart`): Orders, Menu, Sales, Store, Profile. Profile reuses the SF-P6 screens (edit profile, change password, photo, appearance) and hides the student-only stats line and the student FAQ.
- **Orders screen**:
  - Two segments, Active and History.
  - Active cards: code, customer, items, an age since paid, and one primary action per status (`paid` → "Start preparing", `preparing` → "Mark ready", `ready` → "Hand over").
  - A Scan button in the app bar, always visible.
- **Polling**: the active list every 15 s while the screen is visible and the app is resumed; history on open and on pull-to-refresh.
- **New-order alert**:
  - A `paid` order id that wasn't in the previous poll plays a short sound, vibrates, and shows a banner.
  - The first load after opening the screen never alerts.
  - A mute toggle in the Orders app bar, saved on the phone.
  - The sound is a bundled asset made for this project (CC0 or generated). No copyrighted sounds.
- **Scanner**:
  - `mobile_scanner` full-screen camera, with the Android camera permission and a rationale.
  - It accepts only payloads starting with `studyfuel:pickup:`; anything else shows "Not a StudyFuel pickup code".
  - "Type code instead" opens a field for the six characters after `SF-`.
  - On 200, a success sheet with the code, customer and items. On `already_collected`, a warning sheet with the time. On 404, "No order with that code at your stall".
  - After a result, the scanner stops; the stall taps to scan again.
- **Advancing**: the card's button calls `advance`. On 422 `invalid_transition`, refresh the list. The button shows progress and blocks double taps.

## Out of scope for PF-P1
Menu and stock editing (PF-P2), store hours and pause toggle (PF-P3), sales dashboard (PF-P4), refusal and refunds (AF), push notifications.
