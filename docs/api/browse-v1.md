# Browse API v1 (SF-P3)

The contract between `backend/` and `app/` for phase SF-P3 Browse. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions (JSON, bearer token, error format) are the ones in `auth-v1.md`.

## Access
Every endpoint needs `auth:sanctum`, an active account and a verified email (403 `email_unverified` otherwise). Any role may read; the app only shows browse screens to students. Browse is read-only: partners edit their shop and food in the PF phase.

## Data model
| Table | Columns | Notes |
|---|---|---|
| `merchants` | `id`, `user_id` (unique, role merchant), `name` (shop name), `description`, `address`, `phone`, `email`, `image_path`, `is_active`, timestamps | One shop per merchant account. |
| `merchant_hours` | `merchant_id`, `weekday` (1 = Monday … 7 = Sunday), `opens_at`, `closes_at`, `break_starts_at`, `break_ends_at` (both nullable) | One row per **open** day; no row = closed that day. Replaces the old seven boolean columns. |
| `foods` | `id`, `merchant_id`, `name`, `description`, `price_sen` (int), `stock` (int), `image_path`, `is_active`, `rating_average` (decimal 3,2, default 0), `rating_count` (int, default 0), timestamps | Ratings are written in P5; P3 only reads them. |
| `tags` | `id`, `name` (unique, lowercase), `slug` | |
| `food_tag` | `food_id`, `tag_id` | |

- Money is integer sen (MYR). The app formats it.
- A merchant's tags are **derived**: the distinct tags of its active foods. There is no merchant tag table, so a shop's tags can never disagree with what it sells.
- `is_open_now` is false while the shop is paused (`is_paused`), and otherwise computed on the server in `config('studyfuel.timezone')` (default `Asia/Kuala_Lumpur`): today has a row, now is within `opens_at`–`closes_at`, and not within the break. The app never computes opening state. Boundaries: open from `opens_at` (inclusive) to `closes_at` (exclusive); closed from `break_starts_at` (inclusive), open again at `break_ends_at` (exclusive); same-day ranges only (no overnight hours), and a break with only one of its two times set is ignored.
- Visible = `merchants.is_active` and, for food, `foods.is_active` and not hidden by an admin (`foods.admin_hidden_at` is null). Invisible rows return 404 from detail endpoints and never appear in lists.
- `available` = visible and `stock > 0`. Sold-out food is listed (greyed in the app), not hidden.
- Image URLs are absolute, built from the **request host** (`url('/media/<dir>/<file>')`, so the emulator's `10.0.2.2` works; never `APP_URL`), or `null`; the app shows `SfImagePlaceholder` for `null`. Seed data has no images.

## Resources
**MerchantSummary**
```json
{ "id": 3, "name": "Kopi Corner (demo)", "image_url": null, "tags": ["coffee", "breakfast"], "is_open_now": true,
  "is_paused": false, "paused_until": null }
```
`is_paused` is true while the shop has paused orders (see [partner-store-v1.md](partner-store-v1.md)); `paused_until` is an ISO-8601 time in `config('studyfuel.timezone')`, or `null` for an open-ended pause or no pause.

**Merchant** = MerchantSummary plus
```json
{ "description": "...", "address": "Block B, ground floor", "phone": "+60312345678", "email": "kopi@example.test",
  "hours": [ { "weekday": 1, "opens_at": "08:00", "closes_at": "17:00", "break_starts_at": "13:00", "break_ends_at": "14:00" } ] }
```
`hours` lists open days only, ordered by weekday.

**FoodSummary**
```json
{ "id": 41, "name": "Nasi Lemak Ayam", "price_sen": 850, "image_url": null, "available": true,
  "rating": { "average": 4.5, "count": 12 }, "merchant": { "id": 3, "name": "Kopi Corner (demo)" } }
```
`rating` is `null` when `rating_count` is 0.

**Food** = FoodSummary plus `description`, `tags` (string array), `stock`, and `merchant` as a full MerchantSummary (so the app can show open/closed).

## Endpoints

### `GET /merchants`
Visible merchants, ordered by open now first, then name. Not paginated (one campus has tens of stalls). **200** `{ "data": MerchantSummary[] }`.

### `GET /merchants/{id}`
**200** `{ "data": Merchant }`. **404** `{message, code: "not_found"}` when missing or invisible.

### `GET /foods`
Query parameters, all optional and combinable:
| Param | Meaning |
|---|---|
| `q` | Case-insensitive substring match on food name or merchant name (trimmed; max 100 chars; tab, CR and LF are accepted and treated as spaces; NUL and other control characters are rejected with 422). |
| `tags[]` | Tag slugs. A food matches if it has **any** of them. Unknown slugs are ignored. |
| `merchant_id` | Only this merchant's foods. |
| `sort` | `popular` (default): `rating_average` desc, `rating_count` desc, name asc. `name`: name asc. `price`: `price_sen` asc. |
| `per_page` | 1–50, default 20. |

Only visible food of visible merchants. **200** Laravel pagination: `{ "data": FoodSummary[], "meta": {current_page, last_page, per_page, total}, "links": {...} }`.
Home "Popular foods" is `GET /foods?sort=popular&per_page=5`; the merchant page's food list is `GET /foods?merchant_id=3&sort=name&per_page=50`. No special home endpoint.

### `GET /foods/{id}`
**200** `{ "data": Food }`. **404** `not_found`.

### `GET /foods/{id}/reviews`
Commented, non-hidden ratings of a food the caller may see (same visibility rule as food detail), newest edit first (`updated_at` desc, then `id` desc), 10 per page (fixed). **200** Laravel pagination `{ "data": Review[], "meta": {...}, "links": {...} }` with `Review = { id, stars, comment, reviewer, created_at, updated_at }`. `reviewer` is shortened ("Aina R."), never the email. **404** `not_found` for a missing or invisible food. Ratings are written by [orders-v1.md](orders-v1.md).

### `GET /tags/popular`
The 10 tags used by the most visible foods, ties by name. **200** `{ "data": [ { "slug": "rice", "name": "rice", "food_count": 7 } ] }`.

## Seed data
A `BrowseDemoSeeder` (called from `DatabaseSeeder`) creates 4 fictional merchants with "(demo)" in the name, about 20 foods, 8–12 tags, varied hours (one closed today, one on break at lunch), one inactive merchant, one inactive food and one sold-out food, so every state is visible. The seeded merchant user owns one shop. No real stall names, no photos, no fake reviews: the seeder adds no ratings.

## Out of scope for P3
Cart and "Add to cart" (P4), ratings input (P5), partner editing of shop, hours, food and images (PF), image upload, banners.
