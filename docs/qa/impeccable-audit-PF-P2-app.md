# Impeccable audit: PF-P2 Menu (app), native Android Flutter

## Re-audit (2026-12-03, after the P1 round)

Code-level re-audit against the uncommitted worktree (`impeccable context` launcher absent again; PRODUCT.md and tokens read directly). Re-ran `food_form_test.dart` and `menu_list_test.dart`: 80 tests pass.

### Score: 16 / 20 (Good), up from 15

| # | Dimension | First | Now | Why |
|---|-----------|-------|-----|-----|
| 1 | Accessibility | 3 | 3 | Chip delete target now proven (P1-2 closed). Still P2s: one-line names at large text, ambiguous switch label |
| 2 | Performance | 3 | 3 | Unchanged: thumbnails still decoded at full size |
| 3 | Appearance & Theming | 3 | 3 | Unchanged: `pending` token reuse, magic sizes |
| 4 | Platform Conformance | 3 | 4 | The one conformance defect (dead pull-to-refresh) was a false positive; nothing else off-platform |
| 5 | Adaptivity | 3 | 3 | Unchanged: no list max width on tablets, Save bar crowding |
| | **Total** | **15** | **16** | |

Remaining P0: none. Remaining P1: none. P2 and P3 items below are unchanged (code not touched), so they are not re-litigated.

### What changed

- **P1-1 withdrawn as a FALSE POSITIVE (my error).** A `ListView` with no controller under a `Scaffold` is the primary scroll view and already defaults to `AlwaysScrollableScrollPhysics`, so pull-to-refresh worked on short and empty lists. The first audit wrongly read the missing explicit physics as a defect. The explicit `physics: const AlwaysScrollableScrollPhysics()` now at `merchant_menu_screen.dart:164` and `:169` is redundant but harmless. Tests `menu_list_test.dart:67` (short list) and `:77` (empty list) cover refresh; the reported check with the physics lines removed still refreshed (list-call count 1 to 2), which I did not repeat. Platform Conformance goes 3 to 4 for this reason alone, not because of a fix.
- **P1-2 fixed and verified in code.** `food_tag_input.dart:116-138`: `deleteIconBoxConstraints` `minWidth: 48, minHeight: 32` (`:121-124`), the icon wrapped in a `SizedBox(width: 48)` with `Semantics(label: 'Remove tag {name}', button: true)` (`:125-133`), tooltip `Remove tag {name}` (`:119`). Test `food_form_test.dart:343-356` asserts width >= 48 and taps 22 dp below the icon centre.
  - **Caveat:** the 48 dp **width** is explicit in the widget. The 48 dp **height** holds only through the chip's padded tap target, which comes from the theme (`sf_theme.dart:80`, `MaterialTapTargetSize.padded`; the chip is 32 dp tall, padded to 48). If this widget is reused under a theme with `shrinkWrap`, the height drops to 32 dp. The test runs under the app theme, so it proves the shipped behaviour, not the widget in isolation. To make it self-contained, set `materialTapTargetSize: MaterialTapTargetSize.padded` on the `InputChip` itself (one line). This is a P3 robustness note, not a defect today.
- P3 "tag chips `runSpacing` 4 dp" (`food_tag_input.dart:113`) still stands; with the padded 48 dp target the chips' hit areas sit adjacent rather than overlapping, so it is cosmetic only.

### Open items after the re-audit
- P0: none.
- P1: none.
- P2 (7, unchanged): thumbnails full size; one-line food name at large text; no list max width on tablets; stock warning borrows `pending` token; Save bar crowding; switch label wording; banner ink not clipped.
- P3 (3 plus the robustness note above).

---

## First audit (superseded where noted above)

Date 2026-12-03. Command: `impeccable audit` (native variant, `reference/audit.native.md` + `android.md`). Mode: Operate (stall owner between orders). Code-level audit only: no emulator, no goldens exist for these screens, `impeccable context` launcher not present in the worktree (read PRODUCT.md, the shape brief and tokens directly).

## Score: 15 / 20 (Good: address the weak dimensions)

| # | Dimension | Score | Key finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Row/switch/overflow semantics, 48 dp and 2.0x text are covered by tests; tag-chip delete target is unproven and likely under 48 dp |
| 2 | Performance | 3 | Virtualised list, debounced search; thumbnails decoded at full size |
| 3 | Appearance & Theming | 3 | Tokens throughout, no raw hex; "pending" order-status token reused for stock warnings, magic sizes |
| 4 | Platform Conformance | 3 | M3 FAB / chips / sheets / dialogs / predictive back all right; pull-to-refresh is dead on short and empty lists |
| 5 | Adaptivity | 3 | Form capped at 600 dp, shell has a rail at 600 dp; list rows stretch on tablets, keyboard + bottom bar squeezes the form |
| | **Total** | **15/20** | Good |

## Findings summary

- P0: none.
- P1 (2):
  1. Pull-to-refresh never fires when the list is shorter than the screen or empty: `merchant_menu_screen.dart:159-182` (no `AlwaysScrollableScrollPhysics`; the offline banner at `:106` tells the user to "pull down to retry").
  2. Tag chip delete (x) target probably under 48 dp and untested: `food_tag_input.dart:713-720`.
- P2 (7): thumbnails decoded full size (`menu_food_row.dart:286-292`, `food_photo_field.dart:548-563`); food name forced to 1 line, truncated at large text (`menu_food_row.dart:335-340`); menu list has no max content width on tablets (`merchant_menu_screen.dart:167-181`); warning/Low styling borrows the order-status `pending` token (`sf_stock_line.dart:40`, `sf_inline_banner.dart:292-296`); Save bar + error banner + keyboard leave little form height at large text (`food_form.dart:326-344`); switch label reads ambiguously (`menu_food_row.dart:377-385`); low-stock banner ripple is not clipped to the banner shape (`merchant_menu_screen.dart:222`).
- P3 (3): no `ValueKey` on list rows (`merchant_menu_screen.dart:173`); magic numbers 96/72/56/160 outside tokens; tag chips `runSpacing` 4 dp (`food_tag_input.dart:710`).

## Platform Conformance verdict: PASS (reads as native Android)

Material 3 throughout: extended FAB for the single primary action (`merchant_menu_screen.dart:71`), `FilterChip` with check mark and padded 48 dp target (`sf_chip.dart:365-374`), `Switch`, `PopupMenuButton` with tooltip, modal bottom sheets with drag handle, `AlertDialog`, snackbars for transient feedback, predictive-back page transitions (`sf_theme.dart:81-85`) and `enableOnBackInvokedCallback="true"` in the manifest, edge-to-edge (`main.dart:13`), `PopScope` that only intercepts back when the form is dirty (`food_form.dart:319-323`). No iOS controls, no hover affordances. The one platform defect is the dead pull-to-refresh (P1-1).

## Detailed findings

### [P1] Pull-to-refresh does nothing on short or empty lists
- Location: `app/lib/features/merchant_menu/merchant_menu_screen.dart:159-182` (empty branch `:162-166`, list `:167-181`); copy at `:106`.
- Category: Conformance / Accessibility of recovery
- Impact: `RefreshIndicator` needs a scroll that overscrolls. A `ListView` whose content fits the viewport uses Android clamping physics and refuses the drag, so with a handful of foods (a small stall: typical), an empty menu, or an empty filter result, pull-down does nothing. After a failed refresh the banner says "Offline, pull down to retry" and there is no other retry control once rows are shown. The existing test (`menu_list_test.dart:82-91`) drags a list that is long enough to scroll, so it does not catch this. Other screens in the repo already set the physics (`home_screen.dart:36`, `paged_list_view.dart:61`).
- Guideline: Material pull-to-refresh must work wherever it is offered.
- Recommendation: `physics: const AlwaysScrollableScrollPhysics()` on both the `ListView.builder` and the empty-state `ListView`; add a test with 2 rows and one with an empty list.
- Command: `/impeccable harden`

### [P1] Tag chip delete target likely under 48 dp, untested
- Location: `app/lib/features/merchant_menu/food_tag_input.dart:713-720` (`InputChip` `onDeleted`).
- Category: Accessibility
- Impact: Material's chip delete icon is about 18 dp with small padding; the global `MaterialTapTargetSize.padded` enlarges the chip's height, not the delete icon's width. A stall owner removing a tag one-handed can hit the chip body (which does nothing) or miss. PRODUCT.md sets 48 dp; `menu_list_test.dart:425` proves it for switch, overflow and stepper only.
- Guideline: Material and WCAG 2.2 (2.5.8, 24 dp absolute floor; project floor 48 dp).
- Recommendation: measure the delete target in a widget test (`tester.getSize` on the delete button semantics node); if short, replace with a chip plus a 48x48 trailing `IconButton`, or make the whole chip tappable to remove with a "Remove tag X" semantics action. Not verified on device.
- Command: `/impeccable adapt` or `/impeccable polish`

### [P2] Thumbnails decoded at full resolution
- Location: `menu_food_row.dart:286-292` (56 dp thumb via `Image.network`), `food_photo_field.dart:548-563` (`Image.file` of a camera photo, `Image.network`).
- Category: Performance
- Impact: a 500-food list of server images, and a 12 MP camera file, are decoded at native size for a 56 or 160 dp box: avoidable memory and scroll jank on low-end stall phones.
- Recommendation: `cacheWidth`/`cacheHeight` (physical pixels = size * devicePixelRatio); consider `ResizeImage`.
- Command: `/impeccable optimize`

### [P2] Food name is one line and ellipsised at large text
- Location: `menu_food_row.dart:335-340`.
- Category: Accessibility
- Impact: at 200% the visible name column is about 140 dp, so "Nasi Lemak Ayam Berempah" shows as two words. The brief asked for ellipsis (names up to 80 chars), and the spoken label has the full name, but the sighted large-text user cannot tell similar foods apart.
- Recommendation: allow 2 lines when `MediaQuery.textScalerOf(context)` > 1.3 (row already has `minHeight: 72`, not fixed height).
- Command: `/impeccable adapt`

### [P2] Menu list has no max content width
- Location: `merchant_menu_screen.dart:167-181` (the form is capped at `SfSizes.maxContentWidth`, `food_form.dart:351-354`; the list is not).
- Category: Adaptivity
- Impact: PRODUCT.md says merchants use a tablet at the counter. With the rail at 600 dp+, a row is 800+ dp wide: name far from the switch, long eye travel.
- Recommendation: centre and cap the list and filter row at 600 to 720 dp, or use a 2-column grid at `expandedBreakpoint`. Not verified on a tablet.
- Command: `/impeccable adapt`

### [P2] Stock warning borrows the order-status "pending" colours
- Location: `sf_stock_line.dart:40`, `sf_inline_banner.dart:292-296`.
- Category: Theming
- Impact: Low stock and "pending order" share one token; if order-status colours are ever re-tuned, stock warnings change silently. Contrast itself is fine (amber fill with dark `onAmber`, both themes, icon plus text so never colour alone).
- Recommendation: add a `warning` role to `SfColors` aliasing the same values.
- Command: `/impeccable extract`

### [P2] Save bar, banner and keyboard crowd the form
- Location: `food_form.dart:326-344` (bottomNavigationBar holds banner + 56 dp button), body `:345-448`.
- Category: Adaptivity
- Impact: with the IME open (Scaffold resizes), at 200% text or in landscape, the pinned bar plus a multi-line error banner can leave only a few text-field rows visible. `keyboardDismissBehavior.onDrag` helps. The 2.0x test (`food_form_test.dart:624`) only asserts no overflow exception.
- Recommendation: move the error banner into the scroll body above Save, keep Save alone in the bar; check landscape on device.
- Command: `/impeccable adapt`

### [P2] Switch label reads ambiguously
- Location: `menu_food_row.dart:377-385` (`label: 'On the menu: ${food.name}'`).
- Category: Accessibility
- Impact: TalkBack says "On the menu: Nasi Lemak, switch, off", which contradicts itself. The row itself already says on/off the menu.
- Recommendation: label "Show Nasi Lemak on menu" (state comes from the switch). Update `menu_list_test.dart:395-423` accordingly.
- Command: `/impeccable clarify`

### [P2] Low-stock banner ink not clipped
- Location: `merchant_menu_screen.dart:222-230`.
- Category: Conformance
- Impact: the ripple is a square over a rounded banner; no visible focus/pressed shape for keyboard/switch-access users.
- Recommendation: `InkWell(borderRadius: SfRadius.mdAll)` (or `Material` + `InkWell` clip).
- Command: `/impeccable polish`

### [P3] Minor
- No `ValueKey(food.id)` on `MenuFoodRow` in the builder (`merchant_menu_screen.dart:173`): switch animation/state can bleed across rows when a filter swaps the list.
- Hard-coded sizes outside tokens: list bottom padding 96 (`:169`), row min height 72 (`menu_food_row.dart:324`), skeleton 72 (`:143`), photo 160 (`food_photo_field.dart:536`), thumbnail 56 (`menu_food_row.dart:266`), Low badge icon 16 / padding 2 (`sf_stock_line.dart:56-65`).
- Tag chips `runSpacing: SfSpacing.xs` (4 dp) (`food_tag_input.dart:710`): padded hit areas overlap; Material wants 8 dp between targets.

## Patterns and systemic issues
- Test coverage is behavioural, not visual: no goldens or contrast assertions exist for any PF-P2 screen, so dark-mode and large-text correctness rest on "renders without exception" smoke tests (`menu_list_test.dart:446-460`, `food_form_test.dart:624`, `:653`, `sf_photo_sheet_test.dart:141`).
- Touch-target proof is partial: switch, overflow and stepper are asserted at 48 dp; chips, delete icons and the `InkWell` banner are not.
- Magic numbers for layout sizes recur across files (see P3).

## Positive findings
- State is never colour alone: Low = icon + text, Sold out = icon + text, Off menu = pill with icon + text, selected filter has a check mark (`sf_stock_line.dart`, `sf_chip.dart:371`).
- Row semantics follow the brief exactly: one spoken sentence, switch and overflow separate, long-press mirrored as a semantics action (`menu_food_row.dart:269-274`, `:312-318`); photo preview excluded to avoid a duplicate button (`food_photo_field.dart:573`).
- Green is used as fill only; red only for errors (Sold out, error borders, Remove photo, error banner); off-menu dimming uses the AA `textSecondary` token instead of opacity on text (`menu_food_row.dart:301-302`). Estimated contrast from tokens: error red `#BA1A1A` on the near-white card about 6:1, `#595959` secondary text about 7:1 (calculated, not measured on device).
- Forms: validation on blur then live, focus moves to the first invalid field (`auth_field.dart:65-70`, `food_form.dart:237-242`), server 422 errors land under their fields and on tag chip N, partial-success photo failure keeps the form on the saved id, discard prompt only when dirty, delete is a far-away text button with a confirm dialog naming the food.
- Money handled in integer sen, decimal keyboard with a character filter; stock digits only, 4 chars, clamped.
- Quick-stock sheet accounts for IME insets (`quick_stock_sheet.dart:523-528`), shows errors inline and keeps the sheet open.
- Loading skeleton is labelled, errors are live regions, offline state keeps rows.
- `SfPhotoSheet` is a clean shared component (busy state disables actions, progress bar, inline error).

## What could not be verified
- 200% text on device: only no-overflow smoke tests exist; truncation and bar crowding judged from code.
- Dark-mode contrast: computed from palette tokens, not measured; no dark goldens.
- TalkBack traversal order and announcements; chip delete target size; tablet and landscape layout; real scroll performance with 500 rows and real images; Dynamic Color is not used (static scheme), which is a product choice, not a defect.

## Recommended actions (priority order)
1. [P1] `/impeccable harden`: always-scrollable physics on the Menu list and empty state, plus short-list and empty-list pull-to-refresh tests.
2. [P1] `/impeccable adapt`: prove or enlarge the tag chip delete target to 48 dp.
3. [P2] `/impeccable optimize`: `cacheWidth` on thumbnails and the form photo.
4. [P2] `/impeccable adapt`: 2-line names at large text, max width on tablets, banner out of the Save bar.
5. [P2] `/impeccable clarify`: switch label wording.
6. [P2] `/impeccable extract`: a `warning` colour role.
7. [P3] `/impeccable polish`: banner ink radius, row keys, magic numbers into tokens, chip run spacing.

Re-run `/impeccable audit` after fixes to see the score improve.
