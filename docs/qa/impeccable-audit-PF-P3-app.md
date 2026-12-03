# Impeccable audit: PF-P3 Store (app), native Android Flutter

Date 2026-12-03. Command: `impeccable audit` (native variant, `reference/audit.native.md` + `android.md`). Mode: Operate (a stall owner glancing between orders at the counter; the student badge is a Browse-mode glance). Code-level audit of the uncommitted worktree only: no emulator, no device, no goldens, no code run. PRODUCT.md read for targets (WCAG 2.2 AA, 48 dp, brand green never as text on light). QA's report (`docs/qa/QA-PF-P3-APP/PF-P3-APP-100-Report.md`, items PF-P3-STOR-101 to 113) is not repeated; where an item overlaps it is referenced by ID.

Scope read: `pause_chip.dart`, `pause_sheet.dart`, `pause_card.dart`, `pause_label.dart`, `store_form.dart`, `hours_editor.dart`, `hours_day_card.dart`, `sf_time_range_row.dart`, `sf_status_pill.dart` (+ tone), `merchant_status.dart`, `sf_merchant_card.dart`, `add_to_cart_bar.dart`, `cart_stall_header.dart`, and the Orders app bar in `merchant_orders_screen.dart`.

## Score: 16 / 20 (Good: address the weak dimensions)

| # | Dimension | Score | Key finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Chip, switches, time fields and sheet rows have spoken names and proven 48 dp or 56 dp targets; the chip's failed state is visually silent and the pause sheet does not mark the active choice |
| 2 | Performance | 4 | Nothing heavy: one 1-per-tick timer for the whole pause, `select` on the store form, 7 plain cards in the hours editor (deliberate) |
| 3 | Appearance & Theming | 3 | Tokens throughout, no raw hex; warning tone reuses the order-status `pending` colours (QA noted it as design); a few magic sizes |
| 4 | Platform Conformance | 3 | M3 sheet, switches, time picker, snackbars, discard dialog and predictive back all right; a status chip in `AppBar.bottom` is off-pattern, the picker forces 24 h against the system setting, Copy has no undo |
| 5 | Adaptivity | 3 | Store and hours capped at 600 dp, sheet scrolls, pill text wraps; landscape and tablet position of the chip unverified |
| | **Total** | **16/20** | Good |

## Findings summary

- P0: none.
- P1: none.
- P2 (3): "Copy to all weekdays" overwrites four days with no undo (`hours_editor.dart:46-57`, `hours_day_card.dart:132-140`); time fields show no "this opens a picker" affordance (`sf_time_range_row.dart:95-101`); the pause chip's failed/loading state looks the same and gives sighted users no retry cue (`pause_chip.dart:23-25`, `:35-42`).
- P3 (5): forced 24 h picker vs device-setting clock labels elsewhere (`hours_day_card.dart:30-37` vs `merchant_status.dart:9`); active pause not marked in the sheet and spinner has no semantics label (`pause_sheet.dart:62-74`); sheet rows abut with no gap and "Until I reopen" sits under "1 hour" (`pause_sheet.dart:93-98`, `:180-181`); time-range error not tied to its field (`sf_time_range_row.dart:60-63`); magic sizes (`pause_sheet.dart:65`, `sf_status_pill.dart` icon 16 and `sm + 2`).
- Cross-references to QA, not re-filed: stale student badge (STOR-101), chip row costs 48 dp of queue height (STOR-103, also the reason `AppBar.bottom` is mentioned below), `pending` reuse (STOR-111), debt ledger (STOR-104).

## Platform Conformance verdict: PASS (reads as native Android)

Material 3 controls throughout: modal bottom sheet with drag handle for the pause choice (`pause_sheet.dart:10-14`), `ListTile` rows with ripple, `Switch` and `SwitchListTile` for open and break, the system `showTimePicker` (`hours_day_card.dart:30`), `AlertDialog` for "Discard changes?" and "Close every day?", snackbars for "Store details saved", "Hours saved", "Copied Monday...", `PopScope` that intercepts Back only when the hours draft is dirty (`hours_editor.dart:175-179`), a tonal `SfButton` for the single secondary action on the pause card, filled Save in a bottom action bar. No iOS controls, no hover affordances, no web-shaped buttons, Material icons only. Three deviations, none blocking:

1. A status chip lives in `AppBar.bottom` (`merchant_orders_screen.dart:89-99`). That slot is meant for tabs and search; a stateful chip there works and is reachable, but it is a non-standard pattern and costs queue height (STOR-103). A "status" row at the top of the body, or the status as an app-bar action, is the Material-shaped alternative.
2. The time picker is forced to 24 h (`hours_day_card.dart:33-35`) while merchant and student clock labels follow the device (`orders_format.dart:4-8` via `merchant_status.dart:9`). On a 12 h phone the merchant types 14:30 and sees "2:30 pm" in the chip.
3. "Copy to all weekdays" mutates four cards at once with only a snackbar that has no Undo action. Material expects destructive bulk edits to be undoable.

## Detailed findings

### [P2] Copy Monday overwrites Tuesday to Friday with no undo
- Location: `app/lib/features/merchant_store/hours_editor.dart:46-57` (`_copyMonday`), button `app/lib/features/merchant_store/hours_day_card.dart:132-140`.
- Category: Conformance / Accessibility of recovery
- Impact: One tap replaces four days of hand-set hours (including per-day breaks). The snackbar names what happened but has no action, and there is no history, so recovering means retyping four cards or discarding the whole draft (and losing other edits). The label says "all weekdays", the snackbar says "Tuesday–Friday", Saturday and Sunday are untouched: acceptable, but the button promise is slightly broader than the effect.
- Guideline: Material: bulk or destructive edits get an Undo snackbar action or a confirmation.
- Recommendation: add `SnackBarAction(label: 'Undo', onPressed: () => setState(() => _days = previous))` capturing the pre-copy list; consider "Copy to Tuesday to Friday" as the label (the Monday card already sits above them).
- Command: `/impeccable harden`

### [P2] Time fields do not look like pickers
- Location: `app/lib/core/components/sf_time_range_row.dart:95-101` (`InkWell` around `InputDecorator`, no suffix icon).
- Category: Accessibility (discoverability) / Conformance
- Impact: Each field is an outlined text-field lookalike with a floating label and "08:00". With no clock icon or chevron, a sighted merchant expects to type, taps, and the keyboard does not appear (a dial picker does instead). Spoken semantics are correct ("Monday opens 08:00, button"), so TalkBack users are fine; this is a sighted-user cost. Material time inputs show a trailing clock icon.
- Recommendation: `InputDecoration(labelText: label, suffixIcon: const Icon(Icons.schedule))` (decorative, already inside an `excludeSemantics` node); the 48 dp minimum is unaffected.
- Command: `/impeccable polish`

### [P2] Pause chip: loading and failed states look identical to a sighted merchant
- Location: `app/lib/features/merchant_store/pause_chip.dart:23-25` (neutral "Order status" pill for both states), `:35-42` (tap retries when failed; spoken label says "unavailable. Tap to retry").
- Category: Accessibility / clarity
- Impact: TalkBack is told the status is unavailable and tapping retries. A sighted merchant sees a neutral grey "Order status" pill, the same as the loading state, with no sign that it failed or can be tapped. Operate mode makes this matter: the merchant believes the stall is taking orders (queue is arriving) while the real pause state is unknown, and the only recovery is a tap nothing hints at. It never blocks the queue, which is the right call.
- Guideline: Material: error states get an error affordance (icon, text), not only an accessibility label.
- Recommendation: when `failed`, use `Icons.refresh` and label "Status unavailable, tap to retry" in the pill (neutral tone is fine, not red: the queue still works); keep "Order status" for loading only. Update `pause_test.dart` accordingly.
- Command: `/impeccable clarify`

### [P3] Picker forced to 24 h against the system setting
- Location: `app/lib/features/merchant_store/hours_day_card.dart:30-37`, vs `app/lib/features/browse/merchant_status.dart:6-10` and `pause_label.dart:9-13` (device-setting `clockLabel`).
- Category: Conformance
- Impact: inconsistent clock formats within one app on 12 h phones; the forced 24 h is a deliberate product choice (the hours table shows 24 h), so this is a consistency note, not a defect.
- Recommendation: either drop the override and render `hm()` through the same device-aware formatter, or state in the brief that hours are always 24 h and leave it.
- Command: `/impeccable polish`

### [P3] Pause sheet: active choice not marked, spinner unlabeled, rows abut
- Location: `app/lib/features/merchant_store/pause_sheet.dart:62-74` (rows), `:68-71` (spinner), `:93-98` and `:180-181` (option list).
- Category: Accessibility / Conformance
- Impact: while paused, the sheet title changes to "Change pause" but nothing marks which duration is running (it is a duration from now, so the "active" option is not strictly comparable; the card's "x min left" covers it). The busy `CircularProgressIndicator` has no `semanticsLabel`, so TalkBack reads a dimmed row with no "applying". The four 56 dp rows have no gap, so the destructive-feeling "Until I reopen" is directly under "1 hour" in a rush; a mis-tap is reversible from the chip, and 56 dp rows are normal list rows.
- Recommendation: `semanticsLabel: 'Applying'` on the spinner; optionally a divider before "Until I reopen".
- Command: `/impeccable polish`

### [P3] Time-range error is not tied to its field
- Location: `app/lib/core/components/sf_time_range_row.dart:60-63` (`SfFieldError` under the pair).
- Category: Accessibility
- Impact: the error sits after both fields; a TalkBack user who lands on "Monday closes 08:00" is not told it is the field in error until they swipe on. Save also scrolls to the first bad row (`hours_editor.dart:96-100`) but does not move accessibility focus or announce.
- Recommendation: if `SfFieldError` is not a live region, make it one, or append the error to the `spoken` label of the offending field.
- Command: `/impeccable harden`

### [P3] Magic sizes outside the tokens
- Location: `pause_sheet.dart:65` (`minTileHeight: 56`, `SfSizes.primaryAction` already exists), `sf_status_pill.dart` (icon `16`, padding `SfSpacing.sm + 2`).
- Category: Theming
- Recommendation: use `SfSizes.primaryAction` for the row height; add a small `SfSizes.iconXs` for the pill icon.
- Command: `/impeccable extract`

## Patterns and systemic issues
- Test coverage proves behaviour and sizes (48 dp on chip, switches and fields; 200% text in light and dark without overflow; spoken names) but not look: no goldens, no contrast assertions, no landscape or tablet case for the new screens. The pill colours rest on the `pending` token whose contrast is fine by calculation (amber `#FFC107` with `#2B1E00`, roughly 10:1) but is unmeasured on device.
- State is conveyed by icon plus text everywhere on the new surfaces (pause_circle / check_circle, "Paused", "Taking orders"), never colour alone. The one gap is the failed-chip state above.

## Positive findings
- Spoken semantics are specific and non-contradictory: "Order status: Taking orders. Tap to change.", "Monday open", "Monday opens 08:00", "Monday break", merchant card "name, paused, back at 14:30" (`pause_chip.dart:38-47`, `hours_day_card.dart:82`, `sf_time_range_row.dart:67-68`, `sf_merchant_card.dart:34-45`).
- Each weekday card has a header node, so TalkBack heading navigation jumps day to day; closed days collapse so the screen stays short.
- Green is fill-only: "Taking orders" uses the dark-on-green ready token, the Paused pill dark-on-amber; no brand green as text on light.
- The pause check order is right and commented (`add_to_cart_bar.dart:40-43`): paused is tested before closed because `is_open_now` already folds the pause in; the disabled button names the reason and a helper line adds the return time.
- The pause chip is fail-soft: a failed load never blocks the queue, and the sheet applies in one tap, keeps itself open with a banner on failure and shows a per-row spinner.
- One shared sheet for the Orders chip and the Store card (`showPauseSheet`), shared `SfTimeRangeRow`, `SfStatusPill.paused` and `merchantStatusPill` for every student surface, so the badge cannot drift between the card, details, food page and cart.
- Hours editor: PopScope only when dirty, "Close every day?" confirm, server `hours.N.field` errors mapped back to the right weekday, and Scrollable.ensureVisible to the first error (rows deliberately non-lazy for that).
- Store and hours forms capped at `SfSizes.maxContentWidth` (600 dp), IME-safe via `Scaffold` resize and drag-to-dismiss.
- Performance posture is clean: one local timer per timed pause, no polling, `select` on the form.

## What could not be verified
- Anything on device: TalkBack traversal order and announcements, the chip's behaviour at 200% text on a 360 dp phone (the pill wraps via `Flexible`, and the 48 dp row grows via `ConstrainedBox(minHeight)` rather than clipping, so judged OK from code), landscape and tablet layout of the `AppBar.bottom` chip, real time-picker feel, dark-mode contrast (computed from tokens, not measured).
- Dynamic Color is not used (static scheme); a product choice, not a defect.

## Recommended actions (priority order)
1. [P2] `/impeccable harden`: Undo on "Copy Monday"; make the range error a live region / part of the field's spoken label.
2. [P2] `/impeccable clarify`: a visible retry state on the pause chip.
3. [P2] `/impeccable polish`: trailing clock icon on time fields; decide the 24 h vs device clock policy; spinner label and optional divider in the sheet.
4. [P3] `/impeccable extract`: replace `56` and pill icon / padding literals with tokens.
5. Final: `/impeccable polish`.

Re-run `/impeccable audit` after fixes to see the score improve.
