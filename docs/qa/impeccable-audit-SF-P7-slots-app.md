# Impeccable audit: SF-P7 pickup slots (app), native Android Flutter

Date 2026-12-15. Command: `impeccable audit` (code-level; no emulator, no goldens; existing widget tests read, not run). Scope: the screens and components changed by SF-P7 in `git diff main...HEAD -- app/lib`:
1. Checkout Pickup section and pay bar: `checkout_body.dart` (`_Pickup`), `checkout_pay_bar.dart`, `providers/pickup_choice_notifier.dart` (and the slot-taken banner path in `payment_notifier.dart`).
2. `SfSlotGrid`, `SfSlotTile`, `SfSlotOption` (`core/components/sf_slot_*.dart`) and the `disabled` set on `SfRangeControl`.
3. Student orders list and details pickup text (`orders_screen.dart`, `order_details_body.dart`, `orders_format.dart`).
4. Partner order card pickup pill (`sf_partner_order_card.dart`, `merchant_orders_screen.dart`).
5. Partner Store settings `slot_capacity` field (`store_form.dart`, `store_validators.dart`).

Judged against PRODUCT.md (Operate mode; students one-handed and hurried, bright sun; WCAG 2.2 AA, 48 dp, brand green never as text on light, red only for errors) and `docs/design/sf-p7-slot-picker-brief.md`. No DESIGN.md. Contrast ratios below are computed from the palette hex values; `surfaceContainerHighest` is seed-derived (not pinned in `SfPalette`), so its ratios are estimates (+/- 0.3). Nothing was fixed; this report is the only change.

## Score: 17 / 20 (Good)

| # | Dimension | Score | Why |
|---|-----------|-------|-----|
| 1 | Accessibility | 3 | Tiles are 48 dp buttons that announce "12:45, full", expose `selected`/`enabled`, and say "Full" in words. Gaps: the selected state is a green fill that is only 1.7:1 against the page, and a chosen time that is dropped by a re-quote disappears silently |
| 2 | Performance | 4 | At most ~50 tiles in a `Wrap` inside the page scroll, no inner scroller; one `indexWhere` over the slots per build; one `ref.listen` on the quote; no timers, no animation controllers |
| 3 | Appearance & Theming | 4 | Colours only from `ColorScheme` / `SfColors`, spacing, radius and sizes from tokens; green is only ever a fill with `onGreen` text (9.8:1); red only on the slot-taken error banner; full tiles are neutral, not red |
| 4 | Platform Conformance | 3 | Numeric keyboard with `digitsOnly`, standard `SegmentedButton`, live-region banner. Tiles are a custom single-choice group without radio-group semantics; slot times are always 24 h while neighbouring times follow the device setting |
| 5 | Adaptivity | 3 | 3 columns under 480 dp, 5 above; the 2.0x dark grid test passes at 360 dp. The Pickup section on the checkout screen has no 2.0x test, the "12:30" tile has ~8 dp of slack at 2.0x on 360 dp and none on 320 dp, and rows go ragged at larger scales |
| | **Total** | **17/20** | Good |

## Findings

- P0: none.
- P1: none.
- P2 (3)
  1. **Selected tile is told apart mainly by a green fill that fails 3:1 against the page.** `sf_slot_tile.dart:394-404`: selected = `tertiary` (#7ED957) fill, no border, vs page #FAFAFC = about 1.7:1 (WCAG 1.4.11 asks 3:1 for the visual cue of a control state). The only second cue is `FontWeight.w700` (`:425`). Unselected tiles carry a 4.6:1 outline, so the selected tile actually loses its edge. In dark mode it is fine (about 10:1). `SfChip` already solves this with a check mark ("colour is not the only signal"). Recommendation: add a `Icons.check` (iconSm) before the time on the selected tile, or a 2 dp `onSurface` border; keep the `onGreen` text.
  2. **A chosen time that disappears is not announced.** `pickup_choice_notifier.dart:278-288` clears `slot` when a re-quote (pull to refresh, or after a failed pay) no longer lists it as available; the tile quietly deselects and the pay bar hint flips to "Choose a time" (`checkout_pay_bar.dart:225-233`) with no live region, and the Pay button goes disabled. Sighted users see the hint; a TalkBack user hears nothing. The `slot_unavailable` path is fine (`SfInlineBanner` is a live region, `sf_inline_banner.dart:46`). Recommendation: wrap the pay bar hint in `Semantics(liveRegion: true, container: true)`, and when a quote drops the chosen slot, show the existing `CheckoutMessages.slotTaken` banner once instead of clearing silently.
  3. **Text-scale safety of the slot grid is asserted too weakly and the checkout screen is not covered.** `sf_slot_grid.dart:323-324` + `sf_slot_tile.dart:421-427`: tile inner width at 360 dp is (360 - 32 - 16) / 3 - 16 = 88 dp; "12:30" in `titleMedium` at 2.0x is roughly 80 dp (bold when selected), so about 8 dp of slack. At 320 dp (inner about 75 dp) the time would break mid-word ("12:3" / "0") because Flutter wraps an over-wide single word by character, and that raises no exception, so `sf_slot_grid_test.dart` "no overflow at 200% text" (`takeException isNull`, 360 dp) cannot catch it. `pickup_slots_test.dart` has no text-scale case, and the checkout 2.0x and landscape tests use fixtures with `slots: const []`, so the grid, the "Full" tile and the long no-slots sentence are never rendered at 2.0x inside the screen. Recommendation: drop to 2 columns when `MediaQuery.textScalerOf(context).scale(1) > 1.5` (same idea as `home_partners_section.dart:73`), and add tests that assert each time text is one line (`getSize(find.text('12:30')).height` equals one line height) at 2.0x on 320 and 360 dp, plus one `pickup_slots_test` case with slots at `textScale: 2`.
- P3 (8)
  1. Hardcoded layout numbers in the grid: `480`, `3`, `5` at `sf_slot_grid.dart:323-324`. Not tokens (no breakpoint exists in `SfSizes`); add one (for example `SfSizes.slotGridWideBreakpoint`) or reuse an existing content-width token.
  2. Rows go ragged at larger text scales: `sf_slot_grid.dart:333-341` fixes only width, so a Full tile (two text lines, `sf_slot_tile.dart:428-430`) is taller than its available neighbours once the scale passes about 1.2. Visual only; `IntrinsicHeight` per row is overkill, a fixed `minHeight` scaled by the text scaler is enough.
  3. "Full" caption is `labelSmall` (11 sp, `sf_slot_tile.dart:429`). Contrast passes (about 5.4:1 light, 7:1 dark) but it is the only word that explains a dimmed tile; use `labelMedium`.
  4. Tiles are a single-choice group but announce as plain buttons: add `inMutuallyExclusiveGroup: true` (and optionally `checked`) on `sf_slot_tile.dart:386-392` so TalkBack says "radio button, 1 of N" style semantics; the group node `sf_slot_grid.dart:325-327` already has a label.
  5. Mixed time formats on one screen: `slotTime` is always 24 h (`orders_format.dart:10-15`, brief decision "no AM/PM") while `clockLabel` follows the device (`orders_screen.dart:154`, "Collected ..., 1:05 PM"). The brief is followed; flagging because a student on a 12 h phone sees both styles in one list. Optionally honour `alwaysUse24HourFormat` and keep 24 h only for stall-facing screens.
  6. Order details show the slot only when `readyAt` is non-null (`order_details_body.dart:116-124`), while the list shows it without that check (`orders_screen.dart:157-158`). If the server ever sends a slotted order without a ready estimate, details would hide the time the list shows. Test `pickupAt != null` first.
  7. Pay bar hint reads bare "ASAP" next to "Pickup at 12:30" (`checkout_pay_bar.dart:225-230`), and is a separate node from the disabled Pay button. Use "Pickup: ASAP" and merge the hint into the button's semantics (or `Semantics(hint:)`) so the reason for a disabled button is spoken with it.
  8. Small leftovers: (a) the pickup pill is `labelMedium` 12 sp, same size as the status badge, for the one fact that decides what a cook makes next (`sf_partner_order_card.dart:98-99`; the card promises arm-length reading, the order code is 24 sp) and reuses `Icons.schedule` which is also the "Closed" pill icon; (b) Pickup controls stay tappable while `PaymentCreating`, so a slot tap during the create call changes the pay bar text for an order already created for the previous slot (`checkout_body.dart:151-174`); (c) the `slot_capacity` helper "Orders one pickup time can take" repeats its label and does not say a time is 15 minutes (`store_form.dart:294`); (d) `_Pickup` is a second widget class in `checkout_body.dart:103` (one widget per file; the repo has the same private-helper pattern, for example `_CheckoutSkeleton`, so low priority).

## What passed

- **Touch targets:** every tile `minHeight: SfSizes.minTouchTarget` (`sf_slot_tile.dart:409-411`), 8 dp gaps; range control segments 48 dp (`sf_range_control.dart:468-470`); Pay button via `SfButton`; the `slot_capacity` field is an `SfTextField` (field 48 dp test exists in `store_form_test.dart`); partner action stays 56 dp.
- **Contrast (AA):** selected `onGreen` #0A2000 on #7ED957 about 9.8:1; unselected time `onSurface` on page about 16:1, outline about 4.6:1 (above the 3:1 non-text bar); Full label `onSurfaceVariant` #595959 on `surfaceContainerHighest` about 5.4:1 (dark: #C4C6D0, about 7:1); pickup pill neutral tone about 5.4:1; pay bar hint `textSecondary` over `surface` about 7:1. Brand green is never used as text or icon colour on light.
- **Not colour alone:** a full slot says "Full" in words and is neutral grey, not red; the pickup pill has icon plus text; the slot-taken banner has an icon plus text.
- **Semantics:** tile `button`, `selected`, `enabled`, label "12:45, full" (covered by `sf_slot_grid_test.dart`), `onTap` removed when full; partner card spoken label includes "Pickup 12:30" or "ASAP" (covered by `pickup_queue_test.dart`); range control keeps its "Pickup time" group label; slot-taken and capacity errors land in live regions or the field error.
- **Red only for errors:** the only red here is `SfBannerVariant.error` for a slot that was genuinely taken; the capacity validator message sits in the standard field error.
- **Tokens and structure:** no hex or colour literals, no raw `TextStyle` colours; spacing, radius and sizes from `SfSpacing`, `SfRadius`, `SfSizes` (the two literals in finding P3.1 aside); `SfSlotGrid`, `SfSlotTile` and `SfSlotOption` are one widget per file with `const` constructors; Widgetbook entry added (`sf_slot_grid_component.dart`).
- **Reduce motion:** the grid reveal is instant, no custom animation anywhere in the diff; the existing card highlight still checks `disableAnimationsOf` (`sf_partner_order_card.dart:77-79`). The tile's colour change uses Material's default 200 ms, which the brief accepts as platform default.
- **Behaviour that helps the hurried student:** ASAP preselected at zero taps; nothing preselected under "Pick a time" and the pay button waits with a reason; the chosen slot survives an ASAP toggle; full slots stay visible; a disabled "Pick a time" explains itself ("No pickup times left today. Order ASAP or come back tomorrow."); the failed-capture copy says "You were not charged."
- **Performance:** no per-frame work, no polling, grid is part of the one page scroll; `pickupChoiceProvider` is `autoDispose` and its listener is registered once in `build`.

## Keep

- The `SfSlotTile` semantics pattern (`excludeSemantics` plus explicit label, `selected`, `enabled`, null `onTap` when full) and its test.
- Dark-on-green selected text and neutral (not red) Full tiles.
- The slot-taken banner in the Pickup section, backed by a live region, with the cart untouched.
