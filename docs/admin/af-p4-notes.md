# AF-P4 Dashboard: implementation notes

How the Dashboard slice is built. The behaviour is in `af-p4-dashboard.md`. There is no app change in this phase.

## Run it
```
docker compose exec app php artisan migrate     # 2026_12_10_100000_add_dashboard_order_indexes: orders(paid_at) partial, orders(refunded_at)
docker compose exec app php artisan db:seed --class=DashboardDemoSeeder   # local and testing only; run by hand
```
Tests: `docker compose exec app php -d memory_limit=1G vendor/bin/pest --compact tests/Feature/Admin/DashboardTest.php tests/Feature/Admin/DashboardDemoSeederTest.php tests/Feature/Partner/DashboardTest.php`.

## Demo data
`DashboardDemoSeeder` needs nothing else. It makes five fictional shops ("... (demo)", owners `dash-demo-*@studyfuel.test`) and 14 students (`dash-demo-student-N@studyfuel.test`), with about 100 days of collected orders, about 1 in 40 of them refunded:
- Noodle House and Rice Bowl: listed, sell every day; Tea Stand: listed, sells for the last 45 days;
- Quiet Corner: listed, never sold (shows 0);
- Old Kitchen: hidden by an admin, sold 55 to 99 days ago (shows in the 90-day window only).

Idempotent: it deletes the demo students' orders and rebuilds them from a fixed random seed, and finds shops and foods by name. It refuses to run outside `local` and `testing`, and `DatabaseSeeder` does not call it. No payments, no stock changes. Log in with any admin (`php artisan studyfuel:make-admin`, or the `admin@studyfuel.test` of `db:seed`).

## How it fits together
- **`App\Services\SalesWindow`** is the one query core: whole campus days, closed `[from, to]`, the UTC conversion, the sale definition (`sales($orders)`: `paid_at` set, status in `OrderStatus::chain()`, `paid_at` inside the window), the campus-time bucket (`bucketed()`) and `previous()` (shifted back whole days). `PartnerSales` and `PlatformSales` both use it; PF-P4 behaviour and tests are unchanged.
- **`App\Services\PlatformSales`**: `headline()` (current and previous figures + shops listed), `compare()` (text and trend; previous 0 says "No sales in the previous 7 days", never a percentage), `series()` (zero-filled buckets; Today stops at the current hour), `stalls()` (one query with two grouped sub-selects joined to `merchants`, plus the partner eager-load), `salesSen()` (the share denominator). Refunds are `status = refunded` with `refunded_at` in the window. Unknown window means `7d`.
- **Panel**: `App\Filament\Pages\Dashboard` is the home page (`/admin`), registered with `->pages()`; there is no account widget. The window is a `#[Url]` property (`?window=`) passed to the three widgets (`HeadlineCards`, `SalesChart`, `StallsTable`) as a `#[Reactive]` prop, so switching is one Livewire round trip and the URL follows. The switcher is `resources/views/filament/pages/window-switcher.blade.php` (a button group with `aria-pressed`). No caching.
- **Table**: the status reuses `ShopResource::status()` and adds Paused; the rating uses the new `Merchant::withRatingAverage()` scope, which `ShopResource` now uses too (same SQL as before). The shop name links to Shops searched by name, like the Orders screen. The CSV is `AccountActions::exportCsv('dashboard', ...)` with a new optional filename: `studyfuel-sales-<window>-<date>.csv`; audit entry `export.dashboard`.
- **Chart**: Filament `ChartWidget` (line, sales on the left axis, orders on the right). `getChartAssistiveContent()` carries the summary sentence; the empty-platform sentence is the widget description.

## Decisions and deviations
- **Active stalls card** carries "of N listed" in its label ("Active stalls (of 3 listed)"), so the value stays a plain number.
- **Today's chart** has one point per hour from 00:00 to the current hour, not 24 (the rest of the day has not happened).
- **Rating column** is the AF-P2 average of visible ratings over all time, not just the window.
- **Share of sales** is the shop's sales over the platform's sales in the window, one decimal; sorting by it sorts by sales.
- **Table is not paginated** (campus-sized); see the `shortcut:` comment in `StallsTable`.
- **Refunds card value** is "count (RM x.xx)".
- The widgets are not lazy: the page renders them in one request.

## InviteTest flake (Livewire asset injection)
`InviteTest` "gives the same answer for a bad token and an unknown email" compared whole pages and failed in full runs while passing alone.
- **First fix:** normalising the CSRF token. It was not enough; the merged-main full run still failed.
- **Real cause:** Livewire auto-injects its `<style>` and `<script>` tags, and its "already injected" state leaks between tests. In a run of `tests/Feature/Admin` one response got the assets and another didn't, every time.
- **Fix:** the test now compares only the page's `<main>`, which is the answer the user sees. Old version: fails in the Admin folder run. New version: 184/184.
