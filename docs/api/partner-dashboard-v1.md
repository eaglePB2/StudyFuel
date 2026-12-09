# Partner Dashboard API v1 (PF-P4)

The contract between `backend/` and `app/` for phase PF-P4 Dashboard: a stall sees its own sales. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions are in `auth-v1.md`. Access is as in `partner-orders-v1.md`; order statuses are in `orders-v1.md`; ratings and the `reviewer` rule are in `orders-v1.md`.

## Decisions (agreed 2026-12-03)
- **Ranges**: Today, 7 days, 30 days. No custom range.
- **Chart**: revenue bars, hourly for Today and daily for 7 and 30 days.
- **Placement**: a new **Sales** tab. The merchant shell becomes Orders, Menu, Sales, Store, Profile.
- **Extras**: busiest hours, recent reviews, comparison with the previous period, and CSV export.
- The legacy merchant dashboard showed sample numbers only, so nothing is carried over from it.

## Access
`auth:sanctum`, active, verified, role **merchant** (the `merchant` middleware; a merchant with no shop gets 403 `forbidden`). Everything is scoped to `auth()->user()->merchant`. There is no `{id}` in any path. A deactivated shop still sees its own sales.

## Definitions
- **A sale** is an order of this shop with `paid_at` set and status `paid`, `preparing`, `ready` or `collected`. Never-paid orders never count. A refunded order (`refunded`, set by an admin in AF-P3) is not a sale: it counts in neither orders, revenue, items, top foods nor the CSV, in the window it was paid or any other.
- **Time zone**: everything is bucketed by `paid_at` in `config('studyfuel.timezone')`.
- **Windows** (`now` in that time zone):
  | `range` | Current window | Previous window |
  |---|---|---|
  | `today` | local midnight today → now | the same window shifted back 1 day (yesterday, midnight → the same time of day) |
  | `7d` | local midnight 6 days ago → now | shifted back 7 days |
  | `30d` | local midnight 29 days ago → now | shifted back 30 days |

  One rule covers all three: the previous window is the current one shifted back by its number of days, so "today so far" is compared with "yesterday up to the same time", not with a whole day.
- **Money** is integer sen everywhere in JSON. Averages are rounded half up to whole sen.
- **Ratings** belong to the shop when their food does, including soft-deleted foods (`withTrashed`). Hidden ratings (`hidden_at` set, by an admin in AF-P2) never count in any stat, average or `recent_reviews`. They **are** listed by `GET /partner/reviews`, marked as hidden (changed in AF-P2; it used to leave them out).

## Data model
| Table | Change |
|---|---|
| `orders` | add index `(merchant_id, paid_at)`. No new columns. |

## Endpoints

### `GET /partner/dashboard?range=today|7d|30d`
`range` is required; anything else is 422 on `range`.
**200**
```json
{
  "data": {
    "range": "7d",
    "window": { "from": "2026-11-27T00:00:00+08:00", "to": "2026-12-03T14:05:00+08:00" },
    "stats": {
      "revenue_sen":       { "current": 184500, "previous": 162000 },
      "orders":            { "current": 214,    "previous": 190 },
      "items_sold":        { "current": 301,    "previous": 266 },
      "average_order_sen": { "current": 862,    "previous": 853 }
    },
    "series": {
      "unit": "day",
      "points": [ { "start": "2026-11-27T00:00:00+08:00", "orders": 31, "revenue_sen": 26800 } ]
    },
    "by_hour": [0, 0, 0, 0, 0, 0, 0, 2, 18, 25, 14, 30, 61, 40, 9, 6, 4, 3, 2, 0, 0, 0, 0, 0],
    "top_foods": [ { "food_id": 41, "name": "Nasi Lemak Ayam", "quantity": 88, "revenue_sen": 74800, "is_deleted": false } ],
    "rating": {
      "range":    { "average": 4.4, "count": 12, "previous_average": 4.1, "previous_count": 9 },
      "all_time": { "average": 4.3, "count": 140 }
    },
    "recent_reviews": [ PartnerReview ]
  }
}
```
- `stats`: `items_sold` is the sum of line quantities. `average_order_sen` is `revenue / orders`, or `null` when there are no orders.
- `series`:
  - `today`: `unit` `hour`, exactly 24 points from 00:00 to 23:00, including hours still to come (they are zero).
  - `7d` / `30d`: `unit` `day`, exactly 7 or 30 points, oldest first, including empty days.
  - Every point is present, so the app never fills gaps.
- `by_hour`: 24 order counts by hour of day (0–23) over the current window.
- `top_foods`: up to 5, by quantity desc, then revenue desc, then name. Grouped by `food_id`. `name` is the food's current name (`withTrashed`), and `is_deleted` is true for a soft-deleted food.
- `rating`:
  - `range` counts ratings whose `created_at` is in the current window (previous window for `previous_*`).
  - `average` is rounded to 1 decimal, or `null` when `count` is 0.
- `recent_reviews`: the 3 newest, as in `GET /partner/reviews`, regardless of `range`.

### `GET /partner/reviews?page=N`
The shop's ratings, hidden ones included, newest first by `updated_at`, then `id`. 20 per page, Laravel paginator `{data, meta, links}`.
```json
{ "id": 77, "stars": 5, "comment": "Sambal was great", "reviewer": "Aina R.", "food_name": "Nasi Lemak Ayam", "hidden": null, "updated_at": "2026-12-03T12:40:00+08:00" }
```
This is a **PartnerReview**. `reviewer` uses the existing `reviewerName()`; never the email or phone. `comment` may be `null`. `hidden` is `null`, or `{ "reason": "Abusive" }` when an admin hid the review; the app shows a "Hidden by admin" badge with the reason and dims the text. A hidden review never counts and is not in `recent_reviews`.

### `GET /partner/dashboard/export?range=today|7d|30d`, throttled 10/min per user
**200** `text/csv; charset=UTF-8`, with a UTF-8 BOM so Excel reads it correctly, and `Content-Disposition: attachment; filename="studyfuel-sales-{range}-{YYYY-MM-DD}.csv"`.
- One row per order line of every sale in the current window, ordered by `paid_at`, then line order.
- Header and columns: `order_code,paid_at,status,customer,food,quantity,unit_price_rm,line_total_rm`.
  - `paid_at`: local time as `YYYY-MM-DD HH:MM`.
  - `customer`: `reviewerName()`.
  - Money as decimal ringgit with 2 places (`8.50`), never floats in the computation: format from sen.
- **CSV injection**: a cell starting with `=`, `+`, `-`, `@`, tab or carriage return is prefixed with `'`.
- A window with no sales returns the header row only.
- **422** on a bad `range`.

## Dev-only demo data
`PartnerSalesDemoSeeder`, run by hand (`php artisan db:seed --class=PartnerSalesDemoSeeder`), **not** called from `DatabaseSeeder`, and refusing to run unless `APP_ENV` is `local` or `testing`.
- Uses one fictional account, `sales-demo-student@studyfuel.test` (name "Demo Shopper", verified), created if missing.
- **Idempotent**: first deletes that account's ratings, then its orders (their lines cascade), then creates about 35 days of `collected` orders at the seeded Kopi Corner (demo) shop, using its visible foods with copied prices, at believable campus hours (busy 8–9, 12–14). Uses a fixed random seed so reruns give the same numbers.
- Adds about 15 ratings on some lines, with plainly fictional comments.
- Creates no payment rows and changes no stock, like `/dev/partner/demo-order`.

## Error codes added
None. Failures are field validation, 403 `forbidden`, or 429.

## App notes
- **Merchant shell**: five tabs, Orders, Menu, **Sales**, Store, Profile.
- **Sales tab**:
  - A range control at the top: Today, 7 days, 30 days. The last choice is kept for the session only.
  - **Stat tiles** (2×2): Revenue, Orders, Average order, Items sold. Each shows the comparison:
    - "+12% vs yesterday" / "vs previous 7 days" / "vs previous 30 days", with an up or down arrow;
    - previous 0 and current above 0: "New";
    - both 0: "No change".
    - Percentages are whole numbers. Colour must never be the only signal: always the arrow and text.
  - **Revenue chart**: `fl_chart` bars from `series`. Hour labels every 3 hours for Today, day labels for 7 days, and every 5th day for 30 days. Tapping a bar shows its revenue and orders. The chart has a `Semantics` text summary for TalkBack (total, best day or hour).
  - **Busiest hours**: a compact bar strip from `by_hour`, labelled with the top hour ("Busiest 12:00–13:00"). Hidden for Today, where the chart already is hourly.
  - **Top foods**: up to 5 rows with quantity and revenue; a deleted food is marked "Removed from menu".
  - **Rating card**: the range average with stars and count, the comparison, and the all-time average underneath.
  - **Recent reviews**: up to 3, then "See all reviews", which opens a paginated reviews screen (infinite scroll).
  - **Empty state** when the range has no sales: a calm message, not zeros everywhere.
- **Export**: an app-bar action "Export CSV" for the selected range. The app downloads the file with the bearer token, saves it to a temporary file (`path_provider`), and opens the system share sheet (`share_plus`), so no storage permission is needed.
- **Refresh**: on open, on range change and on pull-to-refresh. No polling.
- **Money** is formatted from sen as `RM 1,845.00`, never via floats.

## Out of scope for PF-P4
Custom date ranges, payouts and fees, per-food detail charts, replying to reviews, push digests, admin-wide sales (AF).
