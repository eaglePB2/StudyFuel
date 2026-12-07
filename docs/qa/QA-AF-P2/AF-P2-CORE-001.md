---
issue_id: "AF-P2-CORE-001"
name: Placeholder text fails contrast
type: Bug
status: Closed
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

> [!check] 2026-12-07 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** AdminPanelProvider.php:28-35 registers a `PanelsRenderHook::HEAD_END` style block: `.fi-ta-placeholder,.fi-in-placeholder{color:var(--gray-600)}` and `.dark .fi-ta-placeholder,.dark .fi-in-placeholder{color:var(--gray-400)}`. Checked on the running stack (localhost:8102): the block is in the /admin/login head (line 111, after the Filament stylesheet links, before `</head>`), so it is on every panel page. Selectors match Filament's real class names in public/css/filament/filament/app.css (`.fi-ta-cell .fi-ta-placeholder`, `.fi-in-entry .fi-in-placeholder`, and their dark variants). Filament's rules sit inside `@layer components`, and the hook's block is unlayered, so it wins whatever the specificity (Filament's light rule is 0,2,0 against the hook's 0,1,0). The rendered `--gray-600` is oklch(0.439) and `--gray-400` oklch(0.709), i.e. #525252 (7.8:1 on white) and #a1a1a1 (5.4:1 on #2a2a2a), both over 4.5:1. All Catalogue placeholders use these two classes (ShopResource.php:115,125-129,133; FoodResource.php:107,110,111; ReviewResource.php:49,84,85); no other `->placeholder()` exists in app/ (AdminResource.php:60 uses real text). Pest: PanelAccessTest and CsvExportTest 30 passed. Not checked in a browser or axe run (no spec covers the Catalogue screens, see AF-P2-CORE-007).
> - **Sign-off:** 
