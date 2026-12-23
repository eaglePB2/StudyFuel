# Orders API v1 (SF-P5)

The contract between `backend/` and `app/` for phase SF-P5 Orders. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions (JSON, bearer token, error format) are in `auth-v1.md`; the Order resource and access rules extend `checkout-v1.md`.

## Decisions (agreed 2026-12-01)
- **The student shows a QR, the stall scans it** (in PartnerFuel). The QR carries a per-order pickup token, not the order code.
- **Ratings are per food line, 1–5 stars plus an optional comment**, after the order is collected; editable.
- **Status updates by polling** while a screen is open. No push notifications (no Firebase).
- **Only the stall moves an order forward** (`preparing`, `ready`, `collected`), in the PF phase. P5 ships a dev-only command for that so the student side can be built and tested now.

## Access
As `checkout-v1.md`: `auth:sanctum`, active, verified, role **student** (403 `forbidden`). Another student's order or order item is 404 `not_found`. `GET /foods/{id}/reviews` is open to any verified active user (any role), like the rest of Browse.

## Order status
Full lifecycle (P4 values unchanged, P5 adds three; `refunded` is added by AF-P3):

```
pending_payment ──capture──▶ paid ──stall──▶ preparing ──stall──▶ ready ──stall scans QR──▶ collected
       │
       ├─▶ expired    (unpaid past expires_at)
       ├─▶ cancelled  (student backed out of payment)
       └─▶ failed     (out of stock at capture)
```
- `refunded` is a final status set only by an admin refund of a paid order (AF-P3); it is not part of the forward chain above.
- **Active** = `paid`, `preparing`, `ready`. **History** = `collected` and `refunded`. Orders that were never paid (`pending_payment`, `expired`, `cancelled`, `failed`) never appear in either list; they remain reachable by id for the P4 flow only.
- Stall-side refusal of a paid order is out of scope; the refund is an admin action (AF-P3).
- Each step sets its timestamp (`preparing_at`, `marked_ready_at`, `collected_at`; see Data model).

## Data model changes
| Table | Change | Notes |
|---|---|---|
| `orders` | add `pickup_token` (string 43, unique, nullable), `preparing_at`, `marked_ready_at`, `collected_at` (nullable timestamps); extend `status` with `preparing`, `ready`, `collected` | `pickup_token` = 32 random bytes, base64url, set in the same transaction that marks the order `paid`. Backfill existing paid orders in the migration. |
| `food_ratings` (new) | `id`, `order_item_id` (unique, FK), `user_id`, `food_id`, `stars` (smallint, CHECK 1–5), `comment` (text, nullable, max 500 chars), `hidden_at` (nullable), timestamps | One rating per order line. `hidden_at` is set by admins in the AF phase; hidden ratings are excluded from averages and reviews. |

- `foods.rating_average` / `rating_count` are **recomputed** from visible `food_ratings` (`AVG(stars)` rounded to 2 dp, `COUNT`) in the same transaction as every rating write. Never incremented by hand.
- Order lines keep their P4 copies (`name`, `unit_price_sen`); a rating is tied to the line, and to `food_id` for the average.

## Resources
**OrderSummary** (list rows)
```json
{
  "id": 501, "code": "SF-7K3Q9P", "status": "ready",
  "merchant": { "id": 3, "name": "Kopi Corner (demo)" },
  "items_summary": "2× Nasi Lemak Ayam, 1× Teh Tarik",
  "item_count": 3, "total_sen": 1950,
  "paid_at": "2026-12-01T09:01:10+08:00", "pickup_at": null, "ready_at": "2026-12-01T09:31:10+08:00",
  "collected_at": null, "refund": null
}
```
`items_summary`: lines in order, `"{quantity}× {name}"` joined by `", "`, cut to the first 3 lines plus `" +N more"`. `item_count` = sum of quantities.

**Order** (detail) = the P4 Order resource plus:
```json
{
  "pickup_token": "q3Jx…43 chars…",
  "status_times": { "paid": "…", "preparing": "…", "ready": "…", "collected": null },
  "items": [
    { "id": 9001, "food_id": 41, "name": "Nasi Lemak Ayam", "unit_price_sen": 850, "quantity": 2, "line_total_sen": 1700,
      "rating": { "stars": 4, "comment": "Sambal was great", "updated_at": "…" } }
  ],
  "can_rate": false,
  "refund": null
}
```
- `items[].id` is the order item id (new; needed to rate). `items[].rating` is `null` until rated.
- `pickup_token` is present only while the order is **active**; `null` otherwise (so never on a refunded order).
- `refund` (AF-P3): `null`, or `{ "at": ISO, "reason": "…" }` when an admin refunded the order (`status: "refunded"`). `OrderSummary` has the same field.
- SF-P7: every order resource also has `pickup_at` (ISO time or `null` = ASAP). For a paid-or-later slotted order `ready_at` is `pickup_at`; the app shows "Pickup at 12:30" (`pickup-slots-v1.md`).
- `ready_at` (P4, the estimate `paid_at + prep_minutes`) stays as is, **including on a refunded order** (kept so existing app builds still parse it): the app must not show it for `status: "refunded"`; show the `refund` notice instead (AF-P3-ORDR-004). `status_times` gives the actual times; `null` for steps not reached.
- `can_rate` = status `collected`; `false` when refunded (an existing rating stays on the order).

**Review**
```json
{ "id": 77, "stars": 5, "comment": "Crispy and hot", "reviewer": "Aina R.", "created_at": "…", "updated_at": "…" }
```
`reviewer` = first word of `users.name` + first letter of its last word + `.` (single-word name: just that word). Never the email or full name.

## QR payload
`studyfuel:pickup:{pickup_token}`. The app renders it with `qr_flutter` and shows `code` beneath as a typed fallback. The PF scanner (later) resolves it with a merchant endpoint scoped to that stall; nothing in P5 consumes it.

## Endpoints

### `GET /orders?scope=active|history&page=N`
`scope` required (422 otherwise). 15 per page, Laravel paginator `{data: OrderSummary[], meta, links}` as in `browse-v1.md` foods.
- `active`: `paid`, `preparing`, `ready`, ordered by `paid_at` asc (oldest first: what to collect next).
- `history`: `collected` and `refunded`, newest first by `refunded_at` (else `collected_at`).

### `GET /orders/{id}`
**200** `{ "data": Order }` (detail shape above). Unchanged rules from P4.

### `PUT /order-items/{id}/rating`, throttled 20/min per user
Body `{ "stars": 4, "comment": "optional, ≤500 chars" }`. `comment` trimmed; empty → `null`. Plain text only.
- **200** `{ "data": { "stars": 4, "comment": "…", "updated_at": "…" } }`. Creates or replaces the line's rating, recomputes the food's average in one transaction.
- **404** `not_found`: not the student's order item.
- **422** `order_not_collected`: the order isn't `collected`.
- **422** field validation: `stars` integer 1–5, `comment` ≤ 500.

### `GET /foods/{id}/reviews?page=N`
Visible ratings **with a comment** for that food, newest `updated_at` first, 10 per page, `{data: Review[], meta, links}`. Stars-only ratings count in the average but aren't listed. **404** if the food is missing or invisible (browse-v1 rules).

## Dev-only command
`php artisan orders:dev-advance {code} {status}`: moves an order forward one or more steps along `paid → preparing → ready → collected`, setting the matching timestamps. Refuses backwards moves and any order not yet `paid`. Registered only when `APP_ENV` is `local` or `testing`. It is a stand-in for the PF stall actions and is removed or kept dev-only when PF lands.

### Dev-only HTTP hook
`POST /dev/orders/{code}/advance` with JSON `{"status": "preparing" | "ready" | "collected"}`: same transition rules as the command (forward only, `paid` or later, skipped steps get their timestamps), for the app's integration tests. A web route outside `/api/v1`: no auth, no session, CSRF-exempt. Registered only when `APP_ENV` is `local` or `testing`; absent (404) otherwise. `{code}` must match the order-code format, else 404.
- 200 `{"data": {"code": "SF-7K3Q9P", "status": "ready"}}` (the new status).
- 404 `not_found` for an unknown code.
- 422 `invalid_transition` for a same or backwards move, an order not yet paid (`pending_payment`, `expired`, `cancelled`, `failed`), or a missing or invalid `status`.
- Errors use the usual `{message, code}` JSON whether or not `Accept: application/json` is sent.

`DELETE /dev/orders/{code}` (same routing rules): deletes the order with its lines, payments and ratings, so an integration test can remove its own data. 200 `{"data": {"code": "SF-7K3Q9P"}}`, 404 `not_found` for an unknown code.

## Error codes added
| Status | `code` |
|---|---|
| 422 | `order_not_collected` |
| 422 | `invalid_transition` (dev hook only) |

## App notes
- The app's `OrderStatus` token enum (`app/lib/core/tokens/order_status.dart`) must use the server values above for the statuses it displays: `paid` (label "Order received", pending colour), `preparing`, `ready`, `collected`. Unpaid statuses are not displayed in lists.
- Polling: order details every 15 s while visible and active; the orders list every 30 s while visible. Stop when the app is paused or the order is no longer active.

## Out of scope for P5
Stall actions and the QR scanner (PF), stall cancellation, push notifications, review moderation UI (AF). Pickup slots are in [pickup-slots-v1.md](pickup-slots-v1.md), refunds are an admin action (AF-P3).
