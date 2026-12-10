# AdminFuel P4 Dashboard: spec v1

This is the spec for phase AF-P4 Dashboard. It makes a platform-wide dashboard the `/admin` home page. The dashboard shows:
- sales, orders, active stalls, active students and refunds for a chosen window, each compared with the previous window;
- a sales chart;
- a per-stall breakdown table with CSV export.

Everything comes from real data. This phase has no app changes.

Phase and module tables are in `CLAUDE.md` (AdminFuel). The panel rules (access, policies, audit log, CSV, look, no placeholder dashes) carry over from `docs/admin/af-p1-accounts.md`, `af-p2-catalogue.md` and `af-p3-orders.md`.

The legacy admin dashboard had all-time totals and week/month/year charts. Its "profit" was a hardcoded 5% of revenue, the members badge was a fixed number, and its "since last month" badges compared a rolling 30 days. It had no per-stall view and no filters. None of those fake figures come back.

## Decisions (agreed 2026-12-10)
- **Windows:** Today, 7 days, 30 days and 90 days. The default is 7 days.
  - Every headline figure shows the change against the **previous window of the same length**, meaning the same window shifted back by its own length.
  - **Today** runs from midnight to now in the campus timezone. It compares with yesterday from midnight to the same time of day, never with a full yesterday.
  - No custom date range.
- **What counts as a sale:** a sale is an order in `OrderStatus::chain()` (paid, preparing, ready, collected) with `paid_at` inside the window. This is the same rule `PartnerSales` uses, so refunded, pending, failed, expired and cancelled orders never count.
- **Active student:** a student with at least one sale in the window.
- **Active stall:** a shop with at least one sale in the window. The card also shows "of N listed" (shops with `is_active = true`).

  Active stall follows the same rule as active student; it is an inference from the active-student decision.
- **Refunds:** they never count in sales.
  - A separate Refunds card shows the count and the RM amount of orders refunded in the window, counted by `refunded_at`.
  - The per-stall table has a refunds column.
- No profit, fee or commission figure anywhere. The platform has no such concept.

## Data and queries
- **One query core.**
  - Extract the shared parts of `App\Services\PartnerSales` into one place, e.g. a `SalesWindow` value object plus a query scope:
    - the status chain;
    - the `paid_at` range converted to UTC;
    - bucketing with `paid_at AT TIME ZONE 'UTC' AT TIME ZONE ?`.
  - Add `App\Services\PlatformSales` on top of that core.
  - PF-P4 behaviour and its tests must stay unchanged. Don't copy the SQL.
- **Window bounds** are computed in `config('studyfuel.timezone')` and queried in UTC. Pest covers an order paid at 23:30 campus time landing in the right day and window.
- **Headline figures** for the current window and the previous one:
  - sales (RM from sen);
  - orders;
  - average order value;
  - active students;
  - active stalls (with "of N listed");
  - refunds (count, RM).
- **Change display:** "+12% vs previous 7 days".
  - When the previous value is 0, show "No sales in the previous 7 days" (or the matching wording). Never show a dash, `∞` or a division by zero.
  - Down and up both use text plus an arrow icon, not colour alone.
- **Chart:** sales (RM) and orders per bucket.
  - Buckets are hourly for Today and daily for 7, 30 and 90 days, in campus time.
  - Empty buckets are 0, never missing.
  - Use Filament's chart widget (Chart.js ships with Filament, and it's already in `public/js/filament`).
  - Give it a text alternative: a short visually hidden summary ("Sales over the last 7 days: RM x total, highest on {day} at RM y"). The table below holds the exact numbers.
- **Per-stall table:** one row per shop that is listed **or** had a sale or refund in the window. A hidden shop with history in the window still shows, with its status.
  - **Columns:**
    - shop (linked to the AF-P2 Shops screen);
    - status (Listed, Hidden by admin, Partner deactivated, Paused);
    - orders, sales, average order;
    - share of platform sales (%);
    - refunds (count and RM);
    - rating (the shop's average visible rating, as the AF-P2 Shops table shows it).
  - Sorted by sales, highest first, and sortable by any number column.
  - Listed shops with no sales show 0 rather than being left out, so idle stalls are visible.
  - **Performance:** the whole table comes from grouped SQL, a fixed number of queries whatever the number of shops. A Pest query-count test covers this, with the clock frozen by `freezeSecond()` before any request; the AF-P3 lesson is in `MenuCrudTest`.
  - CSV export of the table for the selected window. The filename includes the window and date, and it uses the AF-P1 `Csv` helper.
- **Indexes:** add an index on `orders(paid_at)` (partial, `WHERE paid_at IS NOT NULL`) for platform-wide range scans, and one on `orders(refunded_at)`. The existing `(merchant_id, paid_at)` index can't serve a range across all shops.
- **No caching.** The data is small. Revisit only if a query is slow on the demo data.

## Panel
- The dashboard is the panel's home page at `/admin`, replacing Filament's default dashboard and its account widget. It sits at the top of the navigation with the title **Dashboard**. All admins can use it; super admin is not required.
- **Window switcher:** a segmented control (Today, 7 days, 30 days, 90 days).
  - The choice is kept in the URL (`?window=30d`), so refresh and links keep it.
  - An unknown value falls back to 7 days.
- **Layout:**
  - the headline cards in one row (wrapping on narrow screens);
  - the chart;
  - the per-stall table.
- Empty platform (no sales at all): the cards show 0, the chart shows a flat line, and the table lists the listed shops with zeros. Add an empty-state sentence above the chart: "No sales in this period yet".
- Follow the AF-P1 look: brand tokens, the gray scale tuned for contrast, sentence case.

## Demo data
- Extend or add a seeder that only runs in local and testing, and that is run by hand like `PartnerSalesDemoSeeder`. It gives the dashboard at least 3 clearly fictional demo shops with about 100 days of order history, including:
  - a few refunded orders;
  - one listed shop with no sales;
  - one hidden shop with older sales.
- It must be idempotent. Document the command in `docs/admin/af-p4-notes.md`.
- Pest uses factories with fixed timestamps, never the demo seeder.

## Tests
- **Pest** (fixed clock via `freezeSecond()` / `travelTo`):
  - Each headline figure for each window, with exact numbers.
  - The comparison maths: up, down, and previous = 0.
  - Today compares with yesterday up to the same time of day.
  - The timezone boundary: an order at 23:30 campus time lands in the right day.
  - Refunded orders are left out of sales and counted by `refunded_at` on the Refunds card.
  - Pending, failed, expired and cancelled orders are left out.
  - The active student and active stall definitions, including "of N listed".
  - Chart buckets: hourly for Today, daily otherwise, with zero-filled gaps.
  - The per-stall table: zero-sale listed shops are included, a hidden shop with history is included, share percentages are correct, and sorting works.
  - Constant query count whatever the number of shops.
  - CSV columns and filename.
  - An unknown window falls back to 7 days.
  - Only admins can reach the dashboard.
  - The PF-P4 `PartnerSales` tests pass unchanged after the extraction.
- **Playwright** (`e2e-tester`, after QA PASS, on the seeded demo data):
  - the dashboard loads as `/admin` home;
  - switching windows updates the URL and the figures;
  - the per-stall table links to Shops;
  - the CSV downloads;
  - strict axe in light and dark mode, including the chart's text alternative and the window switcher's accessible names.

## Out of scope for AF-P4
- Custom date ranges.
- Forecasts.
- Profit, fees or commission.
- Platform-wide top foods.
- Live auto-refresh.
- Per-student analytics.
- Any app change.
