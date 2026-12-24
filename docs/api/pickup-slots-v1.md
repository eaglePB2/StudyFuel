# Pickup slots API v1 (SF-P7 / PF-P5 / AF-P5, module SLOT)

The contract between `backend/`, `app/` (student and partner roles) and the admin panel for pickup time slots. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions are in `auth-v1.md`; checkout in `checkout-v1.md`, orders in `orders-v1.md`, the stall settings in `partner-store-v1.md`.

## Decisions (agreed 2026-12-13)
- **15-minute slots, today only**, in `config('studyfuel.timezone')` (`+08:00`). No booking for another day.
- **ASAP stays the default.** `pickup_at` is `null` and everything behaves as before: ready estimate `paid_at + prep_minutes`.
- **ASAP does not count against slot capacity** (manager decision). ASAP is uncapped, so nothing that works today can start failing. A stall that gets many ASAP orders is not blocked from selling slots, and slotted orders never block ASAP.
- **Capacity per stall**: `merchants.slot_capacity`, default 10, range 1–50, edited by the partner in Store settings.
- **The server decides everything**: the slot list, availability and the capacity check. The app only displays.

## Slot list
For a stall, `now` (server time) and today's `merchant_hours` row (weekday in the app time zone):
1. No slots when the stall is not orderable: inactive, closed now, paused, no hours today, or `closing_soon` (the quote's `blocking` is not `null`).
2. The **first slot** is the first 15-minute boundary (`:00 :15 :30 :45`, seconds zero) at or after `now + prep_minutes`.
3. The **last slot** starts at or before `closes_at`. A slot starting exactly at `closes_at` is allowed.
4. A slot whose start is inside the break (`break_starts_at <= start < break_ends_at`) is skipped. A slot at exactly `break_ends_at` is allowed.
5. Only today (same local date as `now`); the grid never crosses midnight.

## Capacity
An order **occupies** one place in its slot (`orders.pickup_at` equals the slot start) when its status is:
- `pending_payment` and (not past `expires_at` **or** its payment has a `capture_id`), or
- `paid`, `preparing`, `ready`.

`refunded`, `failed`, `expired`, `cancelled` (and an uncaptured `pending_payment` past `expires_at`) free their place. `collected` does not count (the slot's time is over by then). A slot is **full** when occupied places `>= slot_capacity`. A full slot is still listed, with `available: false`. Lowering `slot_capacity` below the current occupancy never cancels anything: the slot is simply full.

## Data model
| Table | Change |
|---|---|
| `orders` | add `pickup_at` (nullable timestamp, UTC in the DB). Index `(merchant_id, pickup_at)`. `null` = ASAP. |
| `merchants` | add `slot_capacity` (unsigned small int, default 10, `CHECK 1..50`). |

One migration adds both.

## Locking
Capacity is checked under a lock on the **merchant row**, taken only when the order has a `pickup_at`:
- `POST /orders`: `FOR NO KEY UPDATE` (the transaction also covers the gateway call, and `FOR UPDATE` would block the `FOR KEY SHARE` every order insert for the stall takes through the foreign key, ASAP included; slotted checkouts of one stall still queue behind each other). Taken after the student row lock and after the student's other pending orders were cancelled (so a replaced order frees its place).
- `POST /orders/{id}/capture`: `FOR UPDATE` (no network call, so the lock lasts milliseconds, and it conflicts with both modes, so create and capture still exclude each other). Taken at step 1, after the order lock and **before** the foods lock and the gateway call. Lock order everywhere: user → order → merchant → foods (no cycles).

## Quote gains `slots`
`POST /checkout/quote` (no new endpoint) returns, next to `prep_minutes`:
```json
"slots": [
  { "pickup_at": "2026-12-13T12:30:00+08:00", "available": true },
  { "pickup_at": "2026-12-13T12:45:00+08:00", "available": false }
]
```
- Ascending, empty when the stall has no slots (see the grid rules). Computed server-side from the grid and capacity above. Never writes.
- `available: false` means full. No counts are exposed to students.
- The app re-quotes to refresh (it already does so on entering checkout).

## `POST /orders` gains `pickup_at`
Optional, `null` or absent = ASAP. Otherwise an ISO 8601 timestamp that must equal the `pickup_at` of a slot in the current grid (any offset; compared as an instant), else:
- **422** `slot_unavailable` — not a slot of this stall right now (not on the grid, in the past, in the break, stall closed/paused), or the slot is full. Nothing is created. The response carries `quote` (a fresh Quote with the current `slots`) like `cart_invalid`.
- Malformed value (not a date): **422** field validation on `pickup_at`.

`ready_at` of the created order for a slotted order is `null` until paid (as for ASAP).

## `POST /orders/{id}/capture`
For an order with `pickup_at` and **no `capture_id` yet**, step 1 additionally checks, after the merchant lock and before the foods lock and the gateway:
- the slot has not passed (`pickup_at > now`), and
- the other occupying orders of the slot (this order excluded) are fewer than `slot_capacity`.

If not: **422** `slot_unavailable`, the order becomes `failed`, **the gateway capture is not called**, the student is not charged. The app returns the student to checkout with the cart (the cart lives on the phone) to pick another slot.
- An order with a `capture_id` skips all checks (sweep 2 rule, `Order::isCaptured`): it is never failed, expired or cancelled, and the retry finishes it `paid`, whatever the slot did meanwhile.
- A `slot_unavailable` capture response has no `quote` (the app re-quotes itself).

## Order resources
All order resources (student `Order` and `OrderSummary`, partner order, admin) gain:
- `pickup_at`: ISO 8601 in the app time zone, or `null` (ASAP).
- `ready_at` for a **paid-or-later slotted** order is `pickup_at` (the slot time); for ASAP it stays `paid_at + prep_minutes`; `null` until paid. As before, the app does not show it for `refunded`.

Student apps show "Pickup at 12:30" when `pickup_at` is set, else "Ready around …" from `ready_at`.

## Partner
- `StoreResource` (`GET /partner/store` and every Store response) gains `slot_capacity` (int).
- `PATCH /partner/store` accepts `slot_capacity`: integer 1–50, else 422 `slot_capacity`. Validated as an int first (`bail`), as the other fields.
- **Incoming queue** (`GET /partner/orders?scope=active`) sorts by the order's **effective ready time** ascending, then `id`: `coalesce(pickup_at, paid_at + prep_minutes)`. Slotted orders therefore sit by their slot, ASAP orders by their estimate. `history` is unchanged. The partner order resource has `pickup_at`; the app shows "Pickup 12:30" on the card for a slotted order and "ASAP" otherwise.

## Admin (Filament, AF-P5)
- Orders table: a `Pickup` column (campus-time `d M H:i`, or `ASAP`), sortable.
- Order detail (infolist, Order section): `Pickup` entry, same text.
- Orders CSV: a `Pickup at` column after `Paid at` (ISO local time, empty for ASAP). Existing column order otherwise unchanged.

## Error codes added
| Status | `code` | Where |
|---|---|---|
| 422 | `slot_unavailable` | `POST /orders` (with `quote`), `POST /orders/{id}/capture` |

## Dev seed
The dev seeder creates some paid, preparing and ready demo orders with slots (fictional names), plus one full slot.

## Out of scope
Another day, rescheduling a paid order, per-slot capacity, ASAP capacity, slot reminders, partner refusal of a slot.
