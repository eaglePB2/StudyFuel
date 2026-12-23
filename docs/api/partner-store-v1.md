# Partner Store API v1 (PF-P3)

The contract between `backend/` and `app/` for phase PF-P3 Store: a stall edits its own profile, photo and weekly hours, and can pause new orders. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions are in `auth-v1.md`. The hours model and `is_open_now` are defined in `browse-v1.md`. Access is as in `partner-orders-v1.md`, and images as in `partner-menu-v1.md`.

## Decisions (agreed 2026-12-03)
- **Pause with a duration**: 15 min, 30 min, 1 hour, or "until I reopen". Timed pauses end by themselves.
- **No closed dates** (holidays) in PF-P3; only weekly hours and the pause.
- **A pause stops new orders only.** Paid orders, advancing and handover are unaffected.
- **Students see "Paused"**, not "Closed", so they know the stall is open but busy.

## Access
`auth:sanctum`, active, verified, role **merchant** (the `merchant` middleware; a merchant with no shop gets 403 `forbidden`). Everything acts on `auth()->user()->merchant`. There is no `{id}` in any path, so there is nothing to guess. `is_active` stays admin-owned (AF) and is read-only here.

## Data model
| Table | Change |
|---|---|
| `merchants` | add `paused_at` and `paused_until` (nullable timestamps). `image_path` now holds `merchants/{uuid}.jpg` on the `local` disk. |
| `merchant_hours` | unchanged. The editor replaces all of a shop's rows. |

**Paused** = `paused_at IS NOT NULL AND (paused_until IS NULL OR paused_until > now())`. A timed pause that has run out needs no job: it simply stops counting. Resuming clears both columns.

## Effects on existing contracts
- **Browse** (`browse-v1.md`):
  - `MerchantSummary` gains `is_paused` (bool) and `paused_until` (ISO time or `null`; `null` while paused means "until reopened").
  - `is_open_now` becomes `hours say open AND NOT paused`, so the existing "open now first" ordering and every existing open/closed check stay correct without changes.
  - The app shows "Paused" when `is_paused`, else Open or Closed from `is_open_now`.
- **Checkout** (`checkout-v1.md`): quote and create gain the blocking code **`merchant_paused`**, checked after `merchant_closed` and before `closing_soon`. Capture is **unchanged**: a student who was already sent to PayPal before the pause can still pay, so at most one payment window of orders gets through.
- **Images**: `/media/{dir}/{uuid}.jpg` from `partner-menu-v1.md` adds `merchants` to its allowlist. Shop images use the same image service and output as foods: 800×800 JPEG, at least 256 px, EXIF orientation applied, no metadata.

## Resource: Store
```json
{
  "id": 3, "name": "Kopi Corner (demo)", "description": "Coffee and kaya toast",
  "address": "Block B, ground floor", "phone": "03-1234 5678", "email": "kopi@example.test",
  "image_url": "http://10.0.2.2:8000/media/merchants/4b2e…91.jpg",
  "slot_capacity": 10,
  "is_active": true, "admin_hidden": null, "is_open_now": false,
  "pause": { "paused": true, "paused_until": "2026-12-03T14:30:00+08:00" },
  "hours": [ { "weekday": 1, "opens_at": "08:00", "closes_at": "17:00", "break_starts_at": "13:00", "break_ends_at": "14:00" } ]
}
```
`admin_hidden` (AF-P2) is `null`, or `{ "reason": "Hygiene complaint" }` when the shop is hidden by an admin (`is_active` is false and `unlisted_reason` is set). The reason is also "Partner account deactivated": it is set when an admin deactivates the partner (`Accounts::DEACTIVATED_REASON`, `Accounts::deactivate`), and reactivating the account does not clear it, so the stall sees it (a deactivated partner cannot call the API: tokens are deleted, `403 account_deactivated`) until an admin lists the shop again. A shop an admin had already hidden keeps its own reason. The stall can still edit everything; only an admin lists it again.

`hours` lists open days only, ordered by weekday, in the same shape as `browse-v1.md`. `pause.paused_until` is `null` while not paused, and also while paused until reopened. The app tells these apart with `pause.paused`.

## Endpoints

### `GET /partner/store`
**200** `{ "data": Store }`.

### `PATCH /partner/store`, throttled 30/min per user
Any subset of the fields below:
| Field | Rule |
|---|---|
| `name` | trimmed, 2–80, unique among merchants (case-insensitive, other shops); NUL and other control characters (including newlines) are rejected with 422 |
| `description` | nullable, trimmed, max 500; empty becomes `null`; NUL and control characters other than tab / newline are rejected with 422 |
| `address` | nullable, trimmed, max 200; NUL and other control characters (including newlines) are rejected with 422 |
| `phone` | nullable. After trimming, only digits, spaces, `-` and a leading `+`, with 7–20 characters. Landlines are allowed, so this is not the student mobile rule. |
| `email` | nullable, valid email, max 120 |
| `slot_capacity` | (PF-P5) integer 1–50, how many orders one pickup slot takes (default 10); see `pickup-slots-v1.md` |

Unknown fields, including `is_active`, `paused_*` and `user_id`, are ignored. **200** `{ "data": Store }`. **422** field validation, with every field checked as a string first (`bail`), as in the PF-P2 fixes.

### `PUT /partner/store/hours`, throttled 30/min per user
Replaces the whole week in one transaction. A weekday not listed is closed.
```json
{ "hours": [ { "weekday": 1, "opens_at": "08:00", "closes_at": "17:00", "break_starts_at": null, "break_ends_at": null } ] }
```
Rules, with errors keyed `hours.N.field`:
- `weekday` 1–7, unique in the array;
- times are `HH:MM`, 24-hour;
- `opens_at < closes_at` (same day, no overnight);
- a break has both times or neither;
- with a break: `opens_at < break_starts_at < break_ends_at < closes_at`;
- at most 7 entries.

`[]` is allowed and means closed every day; the app warns before saving it. **200** `{ "data": Store }`.

### `POST /partner/store/image` / `DELETE /partner/store/image`
The same rules and responses as the food image endpoints, with field `image`; only `POST` is throttled (20/min per user). The old file is deleted after the new one is saved. **200** `{ "data": Store }`.

### `POST /partner/store/pause`, throttled 30/min per user
Body `{ "minutes": 15 | 30 | 60 | null }`, where `null` means until reopened. Sets `paused_at = now` and `paused_until = now + minutes`, or `null`. Pausing while already paused replaces the old pause. **200** `{ "data": Store }`. **422** for any other `minutes` value (an empty string `""` included: it is not `null`), or a missing key.

### `DELETE /partner/store/pause`
Resumes. Not paused: **200**, no-op. **200** `{ "data": Store }`.

## Error codes added
| Where | `code` |
|---|---|
| Checkout quote `blocking`, `POST /orders` `cart_invalid` quote | `merchant_paused` |

## App notes
- **Merchant shell**: five tabs, Orders, Menu, Sales, Store, Profile (`merchant_shell.dart`).
- **Pause control**:
  - The Orders app bar shows a status chip, "Taking orders" or "Paused · until 14:30" / "Paused". Tapping it opens the pause sheet.
  - The pause sheet offers 15 min, 30 min, 1 hour, "Until I reopen", and Resume when paused.
  - The Store tab shows the same control at the top.
  - A timed pause counts down on screen and refreshes the store when it ends. No extra polling: the local timer plus a refetch at `paused_until`.
- **Store tab**:
  - Shop photo: same shared photo sheet; the server crops.
  - Profile fields form: name, description, address, phone, email.
  - "Opening hours" row opens the hours editor.
  - `admin_hidden` set shows a banner at the top: "Your stall is hidden by an admin: {reason}". `is_active=false` with `admin_hidden: null` shows the plain notice "Your stall is hidden by an admin".
- **Hours editor**:
  - Seven rows, Monday to Sunday. Each has an Open switch, open and close time pickers, and an optional break with its own pickers.
  - "Copy to all weekdays" copies Monday to Tuesday–Friday.
  - Client-side checks mirror the server rules, and server `hours.N.field` errors show on the right row.
  - Saving `[]` asks for confirmation first.
- **Student side**:
  - Merchant cards, merchant detail and food detail show a "Paused" badge, with "back at 14:30" when `paused_until` is set.
  - Add to cart is disabled while paused, as it is while closed.
  - Cart and checkout show copy for `merchant_paused`: "This stall has paused new orders. Try again soon."

## Out of scope for PF-P3
Closed dates and holidays, overnight hours, a per-stall cut-off or prep time, admin activation (AF), sales dashboard (PF-P4). Pickup slots came later (`slot_capacity` above, [pickup-slots-v1.md](pickup-slots-v1.md)).
