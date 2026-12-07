---
issue_id: "AF-P2-CORE-001"
name: Placeholder text fails contrast
type: Bug
status: Open
severity: Medium
module: "CORE"
---
### New table and view placeholders render Filament's grey-400/500 text, the same contrast failure AF-P1-CORE-013 fixed.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Accessibility, WCAG 1.4.3 (color-contrast, serious)
> - **Observation:** ShopResource.php:115 (`rating_average` ->placeholder('No ratings')) and ReviewResource.php:49 (`comment` ->placeholder('No comment')) are table cells; a null state renders `<p class="fi-ta-placeholder">`. The View modals add the same for entries: ShopResource.php:125-129,133, FoodResource.php:107,110,111, ReviewResource.php:84,85 (`.fi-in-placeholder`). The notes (af-p2-notes.md) say empty cells use words so the CORE-013 issue is avoided, but CORE-013 was about the placeholder class colour, not the dash.
> - **Evidence:** Static. backend/public/css/filament/filament/app.css: `.fi-ta-placeholder{color:var(--gray-400)}` dark `var(--gray-500)`; same for `.fi-in-placeholder`. With AdminPanelProvider.php:57 (gray 400 #a1a1a1, 500 #6b6b6b): light 2.58:1 on white, dark 2.69:1 on #2a2a2a, both under 4.5:1. Seeded shops without ratings and reviews without comment produce these cells. No axe spec covers the new screens yet, so nothing in the repo catches it. Not run in a browser.
> - **Root Cause:** The panel grey scale is tuned for text shades 500/600 light and 400 dark; Filament's placeholder uses the opposite pairing. CORE-013 fixed only the one Admins cell by returning real text, not the class.
> - **Impact:** Muted text on Shops (Rating), Reviews (Comment) and every View modal is hard to read for low-vision users; the planned axe run on the Catalogue screens will fail on color-contrast.
> - **Action Items:**
>   - [ ] `Backend`: Return the words as the column/entry state (`->state(fn $r => $r->rating_average ?? 'No ratings')`, `->default`-style) so no placeholder element renders, or override `.fi-ta-placeholder`/`.fi-in-placeholder` colours once in the panel theme (light >= #6b6b6b, dark >= #a1a1a1). Re-run axe on the Catalogue screens in light and dark.
>   - [ ] `Frontend`: None
