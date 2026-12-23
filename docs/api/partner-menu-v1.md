# Partner Menu API v1 (PF-P2)

The contract between `backend/` and `app/` for phase PF-P2 Menu: a stall manages its own food. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions are in `auth-v1.md`; the Food and tag model is in `browse-v1.md`; access rules are as in `partner-orders-v1.md`.

## Decisions (agreed 2026-12-02)
- **Tags: pick or create, normalised.** A stall picks existing tags or types a new one, which is created in a normalised form. Tags stay global, as in `browse-v1.md`. Unused tags drop out of Browse on their own, because merchant tags and popular tags are derived from visible foods. Admin cleanup is AF.
- **New food is on the menu by default**: the form's "Show on menu" switch defaults to on; turning it off saves a draft.
- **Delete is a soft delete.** Order lines and ratings point at foods with `restrictOnDelete`, and old orders must keep working.
- **Food images** are uploaded by the stall, then center-cropped, EXIF-rotated and re-encoded by the server, like avatars in `profile-v1.md`.
- **Low stock** means `stock <= config('studyfuel.low_stock_threshold')`, which defaults to 5. A per-stall threshold is not in scope.

## Access
`auth:sanctum`, active, verified, role **merchant** (the `merchant` middleware from PF-P1; a merchant with no shop gets 403 `forbidden`). Everything is scoped to `auth()->user()->merchant`. Another shop's food, or a deleted food, is 404 `not_found`. A deactivated shop can still edit its menu; it just isn't shown to students.

## Data model
| Table | Change |
|---|---|
| `foods` | add `deleted_at` (soft deletes). `image_path` now holds `foods/{uuid}.jpg` on the `local` disk. |

- `Food` uses `SoftDeletes`. The global scope hides deleted foods from Browse, search, popular tags and merchant tags automatically.
- **Paths that must still see deleted foods** use `withTrashed()`:
  - the P4 capture lock and stock decrement. Capture behaviour is unchanged: a food deleted while an order waits for payment is still captured if there is stock.
  - the P5 rating write and average recompute, so rating a collected line whose food was later deleted still works;
  - any order or rating query that loads the food.

  The reviews list (`GET /foods/{id}/reviews`) of a deleted food is 404, as for any invisible food.
- Name is unique per shop among non-deleted foods, case-insensitive (422 field error on `name`). This is enforced in validation; no DB index is needed.

## Images (shared with PF-P3)
- Upload rules are the same as avatars (`profile-v1.md`): JPEG, PNG or WebP, at most 5 MB, at least **256×256**, decoded with GD, EXIF orientation applied. The output differs: a square **800×800** JPEG at quality 85, with no metadata.
- **Extract the avatar pipeline** into one image service that takes the output size, and use it from both places. Don't duplicate it.
- Served by a new web route `GET /media/{dir}/{uuid}.jpg`, with `dir` limited to `foods` and `merchants` (the shop image of PF-P3). It reads from the `local` disk and sends `Cache-Control: public, max-age=31536000, immutable`. No auth: the UUID is the access control. Anything else returns 404.
- `MerchantBrowse::imageUrl()` builds the URL from the **request host** (as `avatar_url` does), never from `APP_URL` or `Storage::url`. Every `image_url` in Browse, the cart and order responses then works from the emulator. Existing seeds have `null` images, so no data changes.

## Tag normalisation
Input: an array of up to **5** strings. For each one: trim, collapse inner whitespace, lowercase. It must then match `^[a-z0-9]+( [a-z0-9]+)*$` and be 2–24 characters long, else it is a 422 on `tags.N`. `slug = Str::slug(name)`. A tag with the same slug is reused (`firstOrCreate` on slug); otherwise a new one is created. Duplicates after normalisation are dropped. `[]` clears all tags.

## Resource: PartnerFood
```json
{
  "id": 41, "name": "Nasi Lemak Ayam", "description": "Coconut rice, sambal, fried chicken",
  "price_sen": 850, "stock": 3, "is_active": true, "admin_hidden": null, "low_stock": true,
  "image_url": "http://10.0.2.2:8000/media/foods/9f1c…e2.jpg",
  "tags": ["rice", "spicy"],
  "rating_average": 4.25, "rating_count": 8,
  "updated_at": "2026-12-02T10:00:00+08:00"
}
```
`low_stock` = `stock <= threshold` (so `stock` 0 counts as well; the app shows 0 as "Sold out").

`admin_hidden` (AF-P2) is `null`, or `{ "at": "2026-12-05T09:30:00+08:00", "reason": "Misleading photo" }` while an admin has hidden the food (`docs/admin/af-p2-catalogue.md`).
- Students do not see an admin-hidden food, whatever `is_active` says. The stall can still edit it and change its stock and `is_active` (the app keeps the switch usable), but turning `is_active` on does not make it visible until an admin restores it. `is_active` keeps meaning the stall's own on/off switch.
- It counts under **off** (`counts.off`, `filter=off`), never under **on**: `on` means on the menu and visible to students.

## Endpoints

### `GET /partner/foods?filter=all|on|off|low_stock&q=…`
The shop's non-deleted foods, ordered by name, not paginated (capped at 500). `filter` defaults to `all`. `q` is a case-insensitive substring match on the name (max 100 characters, valid UTF-8, no control characters, else 422). An unknown `filter` is 422.
**200**
```json
{ "data": [PartnerFood], "meta": { "counts": { "all": 24, "on": 21, "off": 3, "low_stock": 4 }, "low_stock_threshold": 5 } }
```
`counts` ignore `q` and `filter`, so the app's filter chips always show totals. `on` = `is_active` and not admin-hidden; `off` = everything else (the stall's own switch off, or hidden by an admin).

### `GET /partner/foods/{id}`
**200** `{ "data": PartnerFood }`.

### `POST /partner/foods`, throttled 60/min per user
```json
{ "name": "Nasi Lemak Ayam", "description": "…", "price_sen": 850, "stock": 12, "is_active": true, "tags": ["rice", "Spicy "] }
```
| Field | Rule |
|---|---|
| `name` | required, trimmed, 2–80, unique per shop (see Data model); NUL and other control characters (including newlines) are rejected with 422 |
| `description` | nullable, trimmed, max 500; empty becomes `null`; NUL and control characters other than tab / newline are rejected with 422 |
| `price_sen` | required integer, 10–100000 (RM 0.10–RM 1000.00) |
| `stock` | required integer, 0–9999 |
| `is_active` | boolean, defaults to `true` |
| `tags` | array, max 5, normalised as above, defaults to `[]` |

**201** `{ "data": PartnerFood }`. **422** field validation.

### `PATCH /partner/foods/{id}`, throttled 60/min per user
Any subset of the create fields, with the same rules. The list uses it for quick edits (`{"is_active": false}`, `{"stock": 20}`). `stock` is an absolute value; the stall sets what's on the shelf. Inference: a concurrent capture decrement can be overwritten. That is accepted, because the stall's count is the truth at the counter.
**200** `{ "data": PartnerFood }`. Price changes only affect new orders; old order lines keep their copied price (`checkout-v1.md`).

### `DELETE /partner/foods/{id}`, throttled 60/min per user
Soft-deletes the food, detaches nothing, and deletes its image file. **204**. There is no restore.

### `POST /partner/foods/{id}/image`, throttled 20/min per user
`multipart/form-data`, field `image`, rules as above. Replaces the old file, which is deleted after the new one is saved. **200** `{ "data": PartnerFood }`. **422** field validation.

### `DELETE /partner/foods/{id}/image`
**200** `{ "data": PartnerFood }`. No image: **200**, no-op.

### `GET /partner/tags?q=…`
Tag suggestions for the tag input: tags whose name starts with `q` (normalised as above; empty `q` = all), ordered by the number of visible foods using them, then by name. Max 10.
**200** `{ "data": [ { "name": "rice", "slug": "rice", "food_count": 7 } ] }`.

## Error codes added
None. Failures are field validation, 403 `forbidden`, or 404 `not_found`.

## App notes
- **Menu tab** (replaces the placeholder):
  - Search field and filter chips All, On menu, Off menu, Low stock, with counts from `meta.counts`.
  - A banner "N foods low on stock" when `counts.low_stock > 0`; tapping it selects that filter.
  - Each row: image thumbnail (placeholder when null), name, price, a stock line ("12 left", "3 left" with a Low badge, or "Sold out"), and an on/off switch (optimistic, rolled back on error).
  - Tapping a row opens Edit; a FAB opens Add.
- **Add/Edit form**:
  - Image area: pick from the gallery or camera with `image_picker` at maxWidth/maxHeight 1600; the server crops. Remove photo.
  - Fields: name; price in RM with 2 decimals (converted to sen, never floats in the request); stock with a −/+ stepper and a typed value; description; tag chips with suggestions from `/partner/tags` (typing a new tag shows "Create 'xyz'"; max 5); and a "Show on menu" switch defaulting to on.
  - Save sends `POST` or `PATCH`, then uploads the image when one was picked. A new food's image goes up right after its create returns an id.
  - Edit also has Delete, with a confirm dialog naming the food.
- **Quick stock**: long-press a row, or use its overflow menu, to open a small sheet with the stepper → `PATCH {stock}`.
- Field errors from 422 show under their fields, including `tags.N` on the chip.
- Polling is not needed; refresh on open, on return from the form, and on pull-to-refresh.

## Out of scope for PF-P2
Food categories, options and add-ons, a per-stall low-stock threshold, restoring deleted food, admin tag management (AF), store hours, shop image and the pause toggle (PF-P3).
