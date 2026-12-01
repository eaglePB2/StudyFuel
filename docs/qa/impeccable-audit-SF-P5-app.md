# Impeccable audit (native Android / Flutter): SF-P5 Orders screens and components

First pass of SF-P5 (no earlier SF-P5 audit to compare with). Format and scoring follow `impeccable-audit-SF-P4-app.md`.

Evidence: source read in full for `orders_screen`, `order_details_screen`, `order_details_body`, `order_status_timeline`, `order_pickup_panel`, `order_item_rating_line`, `food_reviews_section`, `food_reviews_screen`, `review_tile`, `paged_list_view`, `sf_qr_panel`, `sf_rating_input`, plus the diffs of `payment_success_view`, `food_details_body`, `order_status`, `sf_status_badge` and the router. Context: `PRODUCT.md` (platform android, 48dp targets, WCAG 2.2 AA, brand green as fill only). There is no `DESIGN.md`. The Android rubric (`audit.native.md`, `android.md`) was applied.

**What was run:** `flutter test test/features/orders test/core/components test/features/checkout test/features/browse` in `app/`: **595 tests passed**.

**Unverified:** no emulator, device, TalkBack, dark-theme, Android 14 back-gesture or real-scanner pass. No screenshots were taken and Widgetbook was not opened. Everything about announcements, focus and layout comes from source and widget tests. Orders tests cover 2.0x text scale (`order_details_screen_test.dart:128`, `:428`) but have **no landscape and no dark-theme test** (grep of `test/features/orders` finds neither). The QR is covered by `sf_qr_panel_test.dart` (light and dark modes) but was not scanned by a real reader.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 2 | Live region on status, 48dp rows, state not colour-only in the timeline; but each item's rating controls have no item name in their labels, and saving a rating drops focus with no confirmation; nothing verified with TalkBack |
| 2 | Performance | 4 | Virtualised `ListView.separated`, load-more guarded by status, polling pauses when hidden/not resumed and stops on collected; no images in the new screens |
| 3 | Appearance & Theming | 4 | Tokens and theme roles throughout; QR deliberately fixed black on white; star contrast handled with an outline; no dark-theme test for orders |
| 4 | Platform Conformance | 4 | Material `SegmentedButton`, `RefreshIndicator`, `AppBar`, standard Back (custom `BackButton` still uses `pop`), shell tab kept alive; QR does not raise screen brightness |
| 5 | Adaptivity | 3 | Content capped at `maxContentWidth`, scrolls, 2.0x tested; no landscape test, QR plus code is taller than a landscape phone |
| | **Total** | **17/20** | **Good** (14-17): fix the per-item rating semantics, then device-verify |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** Orders is a tab in the existing navigation bar shell; the detail page is a pushed route with the system Back honoured (`order_details_screen.dart:28-31` falls back to the Orders tab on a deep link). Active/History is a Material `SegmentedButton` (48dp minimum set explicitly), pull-to-refresh is a `RefreshIndicator`, errors and empty states use the shared components. The one payment success change keeps `PopScope(canPop: false)` from SF-P4 (accepted there). Missing Android touches (screen brightness for the QR) are P3.

## Executive Summary
- Audit Health Score: **17/20 (Good)**
- Issues: **0 P0, 0 P1, 2 P2, 6 P3**
- Top issues:
  1. [P2] Rating controls on a collected order are read without the item they belong to, once per line.
  2. [P2] Saving a rating swaps the form for a read-only display with no announcement, and the focused Save button disappears.
  3. [P3] The pickup QR does not ask for a brighter screen, and in landscape the QR plus code needs scrolling.
- Next steps: one emulator pass (TalkBack through an order with 2+ items to rating, QR in light and dark, landscape, 1.3x font), then the P2 fixes.

## Detailed Findings by Severity

### P0, P1
None.

### P2
**[P2] Per-item rating controls carry no item name** (`order_details_body.dart:164-178`, `order_item_rating_line.dart:97-123`, `core/components/sf_rating_input.dart:46-73`)
- Category: Accessibility
- Impact: with three collected items TalkBack reads "Rate this item", "Rating, 0 of 5", "1 star ... 5 stars", "Comment (optional)", "Save rating" three times with nothing saying which food each belongs to; in the saved state, three identical "Edit" buttons. A screen-reader user cannot tell which line they are rating, and a wrong rating is submitted for a real merchant item.
- Guideline: Material accessibility (every control's name must make sense out of context; grouped controls get a group label).
- Recommendation: wrap each `OrderItemRatingLine` in a container `Semantics(label: 'Rating for <item name>')`, or pass the item name so the labels read "Rate Chicken rice, 3 stars", "Save rating for Chicken rice", "Edit rating for Chicken rice". Widgetbook states can stay as they are.
- Suggested command: `/impeccable harden`

**[P2] Saving a rating is silent and drops focus** (`order_item_rating_line.dart:78-81`, `:93`, `:119-123`)
- Category: Accessibility
- Impact: on success `_editing` flips and the whole form (including the focused Save button) is replaced by the saved display. TalkBack focus is lost and nothing announces that the rating was saved; sighted users see the stars change, screen-reader users get no confirmation. The inline error banner does announce (`SfInlineBanner` is a live region), so success and failure are not symmetric. Also "Save rating" is disabled with no stated reason while no star is chosen (`:122`).
- Guideline: Material accessibility (state changes announced; focus kept somewhere sensible after a control disappears).
- Recommendation: wrap the saved display in a live region ("Rating saved, 4 stars") or call `SemanticsService.sendAnnouncement`, and move focus to the Edit button after saving; add a hint to the disabled Save ("Choose a star rating first").
- Suggested command: `/impeccable harden`

### P3
**[P3] Order code is read as text, not spelled out** (`order_details_body.dart:79-84`, `order_pickup_panel.dart:31-36`): carried from SF-P4 (`payment_success_view.dart`). The code is what the student reads out at the stall ("Or read out this code") and is a plain `SelectableText`. Give it a spelled-out `Semantics(label:)`. `/impeccable harden`

**[P3] QR does not request screen brightness; landscape needs scrolling** (`order_pickup_panel.dart:25-28`, `sf_qr_panel.dart`): the panel is correctly fixed dark-on-white and clamped to 320dp, but Android passes and ticket screens commonly raise brightness while a code is shown, and a dim screen at a stall counter is the realistic failure. In a 360dp-high landscape window the QR (up to 320 plus quiet zone) and the code do not fit together; the list scrolls, so it is reachable but the student must scroll to show the code. No landscape test exists. `/impeccable adapt`

**[P3] "Ready" is announced twice** (`order_details_body.dart:85-92`, `:103-108`): the status live region says "Order status: Ready" and the success `SfInlineBanner` (also a live region) says "Ready! Show this code at ...", both on the same poll. Keep one (the banner carries more). `/impeccable clarify`

**[P3] No dark-theme or landscape test for any SF-P5 screen** (`test/features/orders`): colours come from theme roles and the QR is fixed, so breakage is unlikely, but contrast of the status badge, timeline muted rows and star outline in dark is unproven. `/impeccable audit` after the emulator pass

**[P3] Literal sizes outside the tokens** (`order_details_screen.dart:92-96` skeleton 200/120/28/160; `paged_list_view.dart:131-135` 120; `order_item_rating_line.dart:135` star size 20, `review_tile.dart:26` 20; carried `payment_success_view.dart:111` 48): move to `SfSizes`. `/impeccable polish`

**[P3] "View order" competes with the code on the success screen** (`payment_success_view.dart:88-99`): the change is correct (primary "View order", outlined "Back to menu", Orders tab placed under the pushed page so Back lands on Orders). Only note: it runs `go` then `push` then `reset()`, so the success view is replaced while the push is in flight; unverified on device that there is no flash of the menu. `/impeccable polish`

## Patterns & Systemic Issues
- **Device verification still lags code verification** (carried from SF-P1 to P4): TalkBack, dark, landscape and a real scanner were not run for the order flow, whose most important moment is holding a phone up at a counter.
- **Semantics are good at the container level but weak at the repeated-item level.** Single-instance screens are labelled well (status, timeline rows merge to one node, review tiles merge); anything repeated per order line loses its subject.
- **Semantics tests assert that a live region exists, not what it says** (carried).

## Positive Findings
- The timeline never relies on colour: icon plus time or "Not yet", merged to one node per step, 48dp rows, current step bold.
- Polling is correct for a phone: pauses off-screen via `TickerMode`, stops once collected, refreshes on return, and the live region sits on the status badge only so TalkBack does not re-read the page.
- The QR is real, fixed high-contrast, clamped, labelled with the order, and has a typed fallback code; unpaid and cancelled orders never reach the screen.
- `PagedListView` gives every list a single skeleton, error-with-retry, empty and load-more-error pattern; the food page reviews load and fail on their own and never blank the food page.
- Star ratings pass non-text contrast with an outline and expose stars as selectable buttons with 48dp targets.
- Tokens, `Sf*` components, tabular figures and shared empty/error states used throughout; 2.0x text scale tested on the order page.

## Recommended Actions
1. **[P2] `/impeccable harden`**: item-named rating semantics; announce save and keep focus; hint for disabled Save; spell out the order code.
2. **[P3] `/impeccable adapt`**: landscape layout for the pickup panel (QR beside the code), brightness boost while the QR is shown, landscape tests.
3. **[P3] `/impeccable clarify`**: remove the double "Ready" announcement.
4. Run one emulator pass (TalkBack from the success screen through View order to rating, QR in light and dark with a real scanner, landscape, 1.3x font, Android 14 Back), then re-run `/impeccable audit`. End with `/impeccable polish` (tokens for literal sizes).
