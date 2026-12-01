# Impeccable audit (native Android / Flutter): SF-P5 Orders screens and components

**History:** first pass 17/20 (0 P0, 0 P1, 2 P2, 6 P3) -> re-audit **18/20** (0 P0, 0 P1, 0 P2, 7 P3), against the uncommitted working tree on top of `37f2bdc`. The first-pass audit is kept below under "First pass (history)".

## Re-audit

Evidence: diffs and full source of `order_item_rating_line`, `order_details_body` (header and pickup region), `order_pickup_panel`, `orders_format`, `sf_rating_input`, `sf_button`, and the new tests in `order_details_screen_test.dart`, `sf_rating_input_test.dart`, `orders_format_test.dart`. The rest of `features/orders/` is unchanged since the first pass (`git diff --stat` shows no edits to `orders_screen`, `order_details_screen`, `order_status_timeline`, `paged_list_view`, `review_tile`, `food_reviews_*`), so its first-pass status stands. Android rubric applied as before.

**What was run:** `flutter test test/features/orders test/core/components` in `app/`: **341 tests passed**.

**Unverified:** no emulator, device, TalkBack, dark-theme, landscape or real-scanner pass. Announcements and focus come from source plus widget tests. `SemanticsService.sendAnnouncement` is only checked as a message on the accessibility channel (mock), and the Edit focus as Flutter input focus (`hasPrimaryFocus`), not TalkBack focus. The changed integration tests (`orders_flow_test`, `advance_order`) were not run. The impeccable context launcher was not found at the project path, so PRODUCT.md rules (android, 48dp, WCAG 2.2 AA) are taken from the first pass.

### Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Per-item names on stars group, comment, Save, Edit; save announced and focus moved to Edit; Save has a disabled hint; order code spelled out. Still: Edit-to-form drops focus, individual star buttons are unnamed per item, nothing verified with TalkBack |
| 2 | Performance | 4 | Unchanged: virtualised lists, guarded load-more, polling pauses |
| 3 | Appearance & Theming | 4 | Unchanged; no dark-theme test for orders |
| 4 | Platform Conformance | 4 | Unchanged; QR does not raise brightness |
| 5 | Adaptivity | 3 | Unchanged; no landscape test, QR plus code taller than a landscape phone |
| | **Total** | **18/20** | **Excellent** (18-20), with the device-verification caveat |

### Status of the two first-pass P2s

| First-pass finding | Status | Evidence |
|---|---|---|
| P2 Per-item rating controls carry no item name | **Closed** (TalkBack unverified) | `OrderItemRatingLine.itemName` is required (`order_item_rating_line.dart:16-23`) and passed from `order_details_body.dart:177`. Rating group reads "Rate <food>, N of 5 stars" (`sf_rating_input.dart:77-79`), saved state "<food>: Rated N out of 5" (`:84-86`), comment label "Comment for <food> (optional)", "Save rating for <food>", "Edit rating for <food>". Tests: `rating controls are named with the food` (label, comment, Save semantics incl. hint) and `itemName prefixes the semantics labels`. |
| P2 Saving a rating is silent and drops focus | **Closed** (TalkBack unverified) | `_announceSaved` (`order_item_rating_line.dart:97-108`) sends "Rating saved for <food>" and requests focus on the Edit button after the frame. Disabled Save carries hint "Choose a star rating first". Test `save announces and moves focus to Edit` (message on the accessibility channel, `hasPrimaryFocus` on the Edit `TextButton`). |

The first-pass P3 "Order code is read as text" is also closed: `spokenCode` (`orders_format.dart:22-28`) feeds `Semantics` in the header (`order_details_body.dart:79-85`) and the pickup panel (`order_pickup_panel.dart:32-34`); unit test covers `SF-7K3Q9P`.

### Checks for problems introduced by the fixes
- **SfButton semantics** (`sf_button.dart:100-111`): a `semanticLabel` rebuilds the node (`excludeSemantics`, button, enabled, tap), so the visible "Edit" no longer reaches the tree, but the spoken name contains it, so voice access still works. Loading appends ", loading" to the custom name. Callers without `semanticLabel` behave as before apart from `focusNode` passthrough. OK.
- **Announcement plus focus move:** both fire, so TalkBack may read "Rating saved for X" then "Edit rating for X, button" back to back. Acceptable, mildly chatty; unverified.
- **Saving state:** while saving, `SfRatingInput` takes its read-only branch (`onChanged == null`), so the group briefly reads "<food>: Rated N out of 5" instead of "Rate ...". Harmless.
- **Order code `Semantics`** uses `excludeSemantics` over a `SelectableText`, hiding select/copy from TalkBack. P3 below.
- The code is spelled in two places (header and pickup panel); intentional.

### Executive Summary
- Audit Health Score: **18/20 (Excellent)**
- Issues: **0 P0, 0 P1, 0 P2, 7 P3** (5 carried, 2 new; 1 first-pass P3 closed)
- Both first-pass P2s are closed in source and covered by passing tests. The fixes introduced no P0-P2 problem.
- Top remaining: QR brightness and landscape fit; Edit still drops focus into the form; "Ready" announced twice.
- Next steps: one emulator pass (TalkBack through order, rate, save, edit; QR light/dark and landscape; 1.3x font), then the P3 polish.

### Detailed Findings by Severity

**P0, P1, P2:** None.

**P3**
- **[P3] QR does not request screen brightness; landscape needs scrolling** (`order_pickup_panel.dart:25-28`, `sf_qr_panel.dart`): carried. `/impeccable adapt`
- **[P3] "Ready" is announced twice** (`order_details_body.dart:89-96`, `:107-112`): status live region plus the success banner live region on the same poll. Carried. `/impeccable clarify`
- **[P3] No dark-theme or landscape test for any SF-P5 screen** (`test/features/orders`): carried. `/impeccable audit` after the emulator pass
- **[P3] Literal sizes outside the tokens** (`order_details_screen.dart:92-96`, `paged_list_view.dart:131-135`, `order_item_rating_line.dart` star size 20, `review_tile.dart:26`): carried. `/impeccable polish`
- **[P3] "View order" flow on the success screen** (`payment_success_view.dart:88-99`): menu flash during the push unverified on device. Carried. `/impeccable polish`
- **[P3] NEW: Edit drops focus the way Save used to** (`order_item_rating_line.dart`, `_edit`): tapping Edit swaps the Edit button for the form with no focus target or announcement, the mirror of the fixed save case. Move focus to the first star or announce "Editing rating for <food>". `/impeccable harden`
- **[P3] NEW: smaller semantics gaps** (`sf_rating_input.dart:46-73`, `order_details_body.dart:79-85`): each star button is still "N stars" without the food (only the group label names it); `excludeSemantics` over `SelectableText` hides copy. Prefix star labels with `itemName`; use a `Semantics(label:)` that keeps copy. `/impeccable harden`

### Patterns & Systemic Issues
- **Device verification still lags code verification** (SF-P1 to P5): the announcement and focus fixes are proven only as channel messages and Flutter focus.
- **Semantics tests assert strings and flags, not the TalkBack experience** (carried).
- Repeated-item semantics are now handled at the rating line; check the same pattern on any future per-line control.

### Positive Findings
- Item-named controls, a save announcement, focus handed to the replacement control, a reason for the disabled Save, and a spelled-out code, in one small test-backed change.
- `SfButton` gained `semanticLabel`, `semanticHint`, `focusNode` as opt-in additions; existing callers unchanged.
- First-pass positives stand (timeline not colour-only, correct polling, real QR with typed fallback, `PagedListView`, star contrast).

### Recommended Actions
1. **[P3] `/impeccable harden`**: focus or announcement on Edit; item name on each star; keep copy on the code.
2. **[P3] `/impeccable adapt`**: landscape pickup panel, brightness while QR shown, landscape and dark tests.
3. **[P3] `/impeccable clarify`**: single "Ready" announcement. Then `/impeccable polish` (tokens).
4. One emulator pass, then re-run `/impeccable audit`.

---

# First pass (history): 17/20


First pass of SF-P5 (no earlier SF-P5 audit to compare with). Format and scoring follow `impeccable-audit-SF-P4-app.md`.

Evidence: source read in full for `orders_screen`, `order_details_screen`, `order_details_body`, `order_status_timeline`, `order_pickup_panel`, `order_item_rating_line`, `food_reviews_section`, `food_reviews_screen`, `review_tile`, `paged_list_view`, `sf_qr_panel`, `sf_rating_input`, plus the diffs of `payment_success_view`, `food_details_body`, `order_status`, `sf_status_badge` and the router. Context: `PRODUCT.md` (platform android, 48dp targets, WCAG 2.2 AA, brand green as fill only). There is no `DESIGN.md`. The Android rubric (`audit.native.md`, `android.md`) was applied.

**What was run:** `flutter test test/features/orders test/core/components test/features/checkout test/features/browse` in `app/`: **595 tests passed**.

**Unverified:** no emulator, device, TalkBack, dark-theme, Android 14 back-gesture or real-scanner pass. No screenshots were taken and Widgetbook was not opened. Everything about announcements, focus and layout comes from source and widget tests. Orders tests cover 2.0x text scale (`order_details_screen_test.dart:128`, `:428`) but have **no landscape and no dark-theme test** (grep of `test/features/orders` finds neither). The QR is covered by `sf_qr_panel_test.dart` (light and dark modes) but was not scanned by a real reader.

### Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 2 | Live region on status, 48dp rows, state not colour-only in the timeline; but each item's rating controls have no item name in their labels, and saving a rating drops focus with no confirmation; nothing verified with TalkBack |
| 2 | Performance | 4 | Virtualised `ListView.separated`, load-more guarded by status, polling pauses when hidden/not resumed and stops on collected; no images in the new screens |
| 3 | Appearance & Theming | 4 | Tokens and theme roles throughout; QR deliberately fixed black on white; star contrast handled with an outline; no dark-theme test for orders |
| 4 | Platform Conformance | 4 | Material `SegmentedButton`, `RefreshIndicator`, `AppBar`, standard Back (custom `BackButton` still uses `pop`), shell tab kept alive; QR does not raise screen brightness |
| 5 | Adaptivity | 3 | Content capped at `maxContentWidth`, scrolls, 2.0x tested; no landscape test, QR plus code is taller than a landscape phone |
| | **Total** | **17/20** | **Good** (14-17): fix the per-item rating semantics, then device-verify |

### Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** Orders is a tab in the existing navigation bar shell; the detail page is a pushed route with the system Back honoured (`order_details_screen.dart:28-31` falls back to the Orders tab on a deep link). Active/History is a Material `SegmentedButton` (48dp minimum set explicitly), pull-to-refresh is a `RefreshIndicator`, errors and empty states use the shared components. The one payment success change keeps `PopScope(canPop: false)` from SF-P4 (accepted there). Missing Android touches (screen brightness for the QR) are P3.

### Executive Summary
- Audit Health Score: **17/20 (Good)**
- Issues: **0 P0, 0 P1, 2 P2, 6 P3**
- Top issues:
  1. [P2] Rating controls on a collected order are read without the item they belong to, once per line.
  2. [P2] Saving a rating swaps the form for a read-only display with no announcement, and the focused Save button disappears.
  3. [P3] The pickup QR does not ask for a brighter screen, and in landscape the QR plus code needs scrolling.
- Next steps: one emulator pass (TalkBack through an order with 2+ items to rating, QR in light and dark, landscape, 1.3x font), then the P2 fixes.

### Detailed Findings by Severity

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

### Patterns & Systemic Issues
- **Device verification still lags code verification** (carried from SF-P1 to P4): TalkBack, dark, landscape and a real scanner were not run for the order flow, whose most important moment is holding a phone up at a counter.
- **Semantics are good at the container level but weak at the repeated-item level.** Single-instance screens are labelled well (status, timeline rows merge to one node, review tiles merge); anything repeated per order line loses its subject.
- **Semantics tests assert that a live region exists, not what it says** (carried).

### Positive Findings
- The timeline never relies on colour: icon plus time or "Not yet", merged to one node per step, 48dp rows, current step bold.
- Polling is correct for a phone: pauses off-screen via `TickerMode`, stops once collected, refreshes on return, and the live region sits on the status badge only so TalkBack does not re-read the page.
- The QR is real, fixed high-contrast, clamped, labelled with the order, and has a typed fallback code; unpaid and cancelled orders never reach the screen.
- `PagedListView` gives every list a single skeleton, error-with-retry, empty and load-more-error pattern; the food page reviews load and fail on their own and never blank the food page.
- Star ratings pass non-text contrast with an outline and expose stars as selectable buttons with 48dp targets.
- Tokens, `Sf*` components, tabular figures and shared empty/error states used throughout; 2.0x text scale tested on the order page.

### Recommended Actions
1. **[P2] `/impeccable harden`**: item-named rating semantics; announce save and keep focus; hint for disabled Save; spell out the order code.
2. **[P3] `/impeccable adapt`**: landscape layout for the pickup panel (QR beside the code), brightness boost while the QR is shown, landscape tests.
3. **[P3] `/impeccable clarify`**: remove the double "Ready" announcement.
4. Run one emulator pass (TalkBack from the success screen through View order to rating, QR in light and dark with a real scanner, landscape, 1.3x font, Android 14 Back), then re-run `/impeccable audit`. End with `/impeccable polish` (tokens for literal sizes).
