---
issue_id: "AF-P1-CORE-013"
name: Table placeholder text fails contrast
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### The new '-' placeholder on the Admins table is Filament's `.fi-ta-placeholder`, grey-400 in light mode and grey-500 in dark mode, both under 4.5:1 with the new grey scale.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Accessibility, WCAG 1.4.3 (color-contrast, serious)
> - **Observation:** AdminResource.php:56 and :59 add `->placeholder('-')`. Filament renders it as `<p class="fi-ta-placeholder">` (vendor/filament/tables/src/Columns/TextColumn.php:332) coloured `var(--gray-400)` light and `var(--gray-500)` dark (backend/public/css/filament/filament/app.css; source vendor/filament/tables/resources/css/cell.css:68). With AdminPanelProvider.php:57: light, #a1a1a1 on white is 2.58:1 (on #f9f9f9 2.45:1); dark, #6b6b6b on #2a2a2a is 2.69:1 (on #18181b 3.32:1). The other values from the brief pass: #a1a1a1 on #2a2a2a 5.56, on #18181b 6.86; #6b6b6b on white 5.33, #f9f9f9 5.06, #f1f1f1 4.72; #525252 on white 7.81.
> - **Evidence:** Static, computed with the WCAG relative-luminance formula (node one-liner). Not run in a browser (test DB in use by another run). e2e/admin/a11y-violations.json (13:36, before the 14:03 commit) shows no violations, so it does not cover this change; the next axe run on /admin/admins (test 4, light and dark) should flag `color-contrast` on the '-' cells if rows with a blank Super admin or Last active exist, which the seeded data has.
> - **Root Cause:** The grey scale was tuned for Filament's primary text shades (400 on dark, 500/600 on light) but the placeholder uses the opposite pairing (400 on light, 500 on dark). One shade per step cannot serve both.
> - **Impact:** Muted '-' is hard to read for low-vision users; and if axe flags it, test 4 now fails (it asserts), so the commit's "axe tests now assert" would be red.
> - **Action Items:**
>   - [ ] `Backend`: Override `.fi-ta-placeholder` colour in the panel theme/CSS (light >= #767676 on white, dark >= #a1a1a1), or colour the placeholder via `->extraAttributes`/`->color('gray')` so it uses 500/600 light and 400 dark.
>   - [ ] `Frontend`: Re-run e2e test 4 and confirm admins-light and admins-dark have no color-contrast.

> [!check] 2026-12-06 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** AdminResource.php:56-57 now returns 'No' for non-super admins and AdminResource.php:59-63 returns 'Never' or a formatted date, so no null state and no `.fi-ta-placeholder` is rendered. Computed (WCAG): "Never" is a normal text item, gray-950 on white (light) and white on dark surface, both far above 4.5:1. "No" and "Super admin" are a primary badge: light text shade is picked by Filament for 4.5:1 on primary-50 (BadgeComponent.php:21), i.e. 500 #2f69d1 on #eef4ff = 4.68:1; dark text falls back to shade 200 #bcd1ff on the 10% primary-400 tint over #2a2a2a/#1f1f1f (#2f343e/#252a34) = 8.15 to 9.39:1. Spec af-p1-accounts.spec.ts:404-408 asserts the "Never" cell is visible and `.fi-ta-placeholder` count is 0, and axe now asserts all impacts (:137-141). Pest tests/Feature/Admin: 116 passed. The Playwright suite was not re-run by this audit (reported 5 passed by the builder). Margin on the light badge is thin (4.68 vs 4.5).
> - **Sign-off:** 
