# AF-P4 impeccable audit: AdminFuel Dashboard

Date 2026-12-10. Scope: the Dashboard at `/admin` (window switcher, six headline cards, Sales over time chart, Sales by stall table); Today, 7, 30 and 90 days, light and dark at 1280px, plus 7 days at phone width. Evidence: `e2e/admin/screens/af4-dashboard-{today,7d,30d,90d}-{light,dark}.png` and `af4-dashboard-mobile-7d.png` (viewed: today-light, 7d-light, 90d-dark, mobile-7d; the others were not opened and are judged from the same code), strict axe clean in both themes for all four windows (from the P4 e2e run, not re-run), and the source (`Dashboard.php`, `HeadlineCards.php`, `SalesChart.php`, `StallsTable.php`, `window-switcher.blade.php`). `impeccable detect` was not run. Operate surface: Filament defaults plus the AF-P1 brand tokens. Read-only: no app code was changed. Method and scoring as in `af-p3-impeccable-audit.md` (5 dimensions, 0-4 each). Not checked: touch-target pixel sizes, keyboard tooltip behaviour of the chart, the CSV file itself, the empty-platform state.

## Audit Health Score

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Strict axe clean in light and dark across 4 windows. The chart has a spoken summary (`SalesChart.php:76`) and the stall table holds the exact numbers. Gaps: the two chart lines differ only by dash and one hue, and trend colour contradicts meaning for Refunds |
| 2 | Performance | 3 | Grouped SQL, fixed query count, no polling. Each of the 3 widgets builds its own `PlatformSales` and runs its own queries on every window switch (campus scale) |
| 3 | Theming | 3 | Brand tokens, gray scale and dark mode all hold; success/danger colours stay readable in dark. The chart keeps Filament's default blue |
| 4 | Responsive | 3 | Cards go 3 across at 1280 (no clipping after the fix), 1 column on phone, chart scales. The table's last column is cut off at 1280 and on phone; stacked cards push the chart far down on phone |
| 5 | Implementation integrity | 3 | Reuses Filament widgets, no decoration, no placeholder dashes, "No sales in this period yet" empty state. One verified semantic error: refund trends use good/bad colours the wrong way round |
| **Total** | | **15/20** | **Good** |

## Implementation Integrity verdict
Pass. It reads as the same panel as AF-P1 to AF-P3: sentence case, text plus arrow for every change, no invented profit or fee figure, zero-filled chart buckets, idle stalls shown with 0. The only finding in this dimension is the colour meaning on the Refunds card (P2 below).

## Is there a P1?
No P0 and no P1. Strict axe is clean, every figure is in text, and the exact numbers are reachable without the chart.

## Findings

No P0 or P1 findings.

- **[P2] Refund trends are coloured as if more refunds were good.** Location: `HeadlineCards.php:47-51` (shared `match`), applied to Refunds at `HeadlineCards.php:38`. In `af4-dashboard-90d-dark.png` the Refunds card shows "+1100% vs previous 90 days" in green with an up arrow; in `af4-dashboard-7d-light.png` "-40%" is red with a down arrow, though fewer refunds is the better outcome. The text and arrow still say it (so not a WCAG failure), but the colour tells an admin the opposite. Impact: a glanced-at dashboard shows refunds rising as healthy. Fix: pass an "up is bad" flag for Refunds so up is danger and down is success, or make Refunds neutral gray. Suggested command: `/impeccable polish`.
- **[P2] Stall table's last column (Rating) is clipped at 1280px with the sidebar, and Refunds is clipped on phone.** Location: `StallsTable.php:72-82` (8 columns). `af4-dashboard-7d-light.png` shows "Rating" cut at the card edge and "No rat..." truncated; `af4-dashboard-mobile-7d.png` shows only Shop, Status and Orders. Impact: the scroll is easy to miss, so Rating (and on phone Sales, Average order, Share, Refunds) can look absent. Fix: drop or merge a low-value column (Share and Average order duplicate Sales for a glance), narrow the Refunds cell ("0 (RM 0.00)" is wide), and make Sales visible first on phone via `visibleFrom` on the rest. Suggested command: `/impeccable adapt`.
- **[P2] Chart axes have no titles or units.** Location: `SalesChart.php:68-70` (`getOptions`). Left axis is RM and right axis is orders, but only the legend at the bottom says which line is which. Impact: two unlabelled numeric scales on one plot are easy to misread (RM 600 next to 25). Fix: axis titles "Sales (RM)" and "Orders" (Chart.js `title`), and colour the ticks to match the series. Suggested command: `/impeccable clarify`.
- **[P2] The two chart series are the same blue, told apart only by a dash.** Location: `SalesChart.php:62-63`. Visible in all light and dark screenshots; at 90 days (`af4-dashboard-90d-dark.png`) the lines overlap and the dashes blur. Impact: low-vision and colour-blind users, and anyone reading a dense 90-day plot, cannot follow Orders versus Sales. Fix: give Orders a distinct hue (gray or the brand green with a dark outline for light mode) and hide point markers above 30 days (`pointRadius` 0). Suggested command: `/impeccable polish`.
- **[P2] Shop names look like plain text, not links.** Location: `StallsTable.php:73` (`url(...)` on the `name` column). No colour or underline shows that the name opens AF-P2 Shops (the spec requires the link). Impact: the drill-down is undiscoverable. Fix: link colour and underline on hover/focus (Filament `->color('primary')`). Suggested command: `/impeccable polish`.
- **[P2] The Refunds value wraps mid-figure at wider windows.** Location: `HeadlineCards.php:38` builds "48 (RM 1,052.00)". In `af4-dashboard-90d-dark.png` it breaks after "(RM" and the card grows taller than its row neighbours. Impact: ragged row heights and a figure split across lines. Fix: show the count as the value and put the RM amount in the description line, or `whitespace-nowrap` with a smaller value size. Suggested command: `/impeccable layout`.
- **[P3] Six equal cards, no lead figure.** Location: `HeadlineCards.php:37-39`. Sales is the question the page answers but has the same weight as Active stalls. Fix: make Sales span wider, or order the cards so the two money figures come first. Suggested command: `/impeccable layout`.
- **[P3] Window switcher buttons are `size="sm"`.** Location: `window-switcher.blade.php:15`. About 32px tall in `af4-dashboard-mobile-7d.png` (not measured). Meets WCAG 2.2 AA (24px) but is below the 44px target in the audit rubric on phone. Fix: use `md` below the `sm` breakpoint. Suggested command: `/impeccable adapt`.
- **[P3] Phone: six single-column cards before the chart.** Location: `HeadlineCards.php:19` (`'default' => 1`). The chart starts roughly 1,200px down. Fix: 2 columns from the smallest width, or let the cards scroll in a row. Suggested command: `/impeccable adapt`.

## Patterns and systemic issues
- Colour carries a meaning (good/bad) that the data does not always have. The same `match` colours every card, so it is only right where up is good.
- Information density is higher than the width allows in two places: the table (8 columns) and the chart at 90 days. Both fit on the first screen only in the narrowest-information case.

## Positive findings
- Every change is written out ("+24% vs previous 7 days", "No change", "No refunds yesterday") with an arrow, never colour alone, and the zero-previous case has words instead of dashes or infinity.
- Today compares with yesterday up to the same time, and says "vs yesterday", not "vs previous 1 days".
- The chart has a spoken summary (total and peak day) and zero-filled buckets; the dashed Orders line keeps it readable without colour.
- The window switcher exposes pressed state and a group label, the choice lives in the URL, and an unknown value falls back to 7 days.
- Light and dark both pass strict axe in all four windows; the success/danger text is readable on the dark cards.
- The table includes idle and hidden shops with their status, so a zero is visible instead of missing.

## Recommended actions
1. **[P2] `/impeccable polish`**: refund trend colours (`HeadlineCards.php:47-51`), distinct series colours and fewer markers at 90 days (`SalesChart.php:62-63`), link styling on shop names (`StallsTable.php:73`).
2. **[P2] `/impeccable adapt`**: fit or trim the stall table columns at 1280 and on phone (`StallsTable.php:72-82`).
3. **[P2] `/impeccable clarify`**: axis titles on the chart (`SalesChart.php:68-70`).
4. **[P2] `/impeccable layout`**: stop the Refunds value wrapping (`HeadlineCards.php:38`).
5. **[P3] `/impeccable layout` and `/impeccable adapt`**: lead card for Sales; phone card grid and switcher size.

No P1s. Findings are reported only. Re-run `/impeccable audit` after fixes.
