# Impeccable audit (native Android / Flutter): SF-P4 Cart & Checkout screens and components

Evidence: source read plus the test files and the QA report. I read in full: `cart_screen`, `cart_stall_header`, `add_to_cart_bar`, `new_cart_dialog`, `cart_line` (model), `checkout_screen`, `checkout_body`, `checkout_line_tile`, `checkout_pay_bar`, `checkout_messages`, `payment_screen`, `payment_web_view_page`, `payment_web_view`, `payment_progress_view`, `payment_failure_view`, `payment_success_view`, `food_details_body`, and the components `sf_bottom_action_bar` and `sf_cart_line`. I read the relevant parts of `sf_error_state`, `sf_button` and `sf_theme` (tap-target, snackbar and colour roles) and the AndroidManifest back flag. I read `cart_notifier` / `cart_state` only as far as the screens use them. I checked the widget tests under `app/test/features/cart` and `app/test/features/checkout` (test names and which stress cases they cover, not every assertion), and `docs/qa/QA-SF-P4-APP/SF-P4-APP-100-Report.md` (not re-litigated). **No emulator, device, TalkBack or Android 14 back-gesture pass was done, nothing was profiled, and no tests were run in this audit.** Statements about TalkBack, live-region announcement and the back preview come from reading framework behaviour and the tests, and are marked "unverified on device" where it matters. The impeccable context launcher was not run; PRODUCT.md was read directly (there is no DESIGN.md).

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Live regions on the confirming, failure and success states, labelled controls, 48dp targets; the TalkBack read of the order code and the live-region timing are unverified |
| 2 | Performance | 3 | Small screens, no unvirtualised long lists (cart is capped by the server, not the app); web view rebuilds on each progress tick |
| 3 | Appearance & Theming | 4 | Tokens and theme roles throughout, brand green only as a fill with dark text, status never colour alone; a few literal icon sizes, no dark-theme test, white web-view background in dark |
| 4 | Platform Conformance | 3 | Material components and system Back handled on every payment state; Back inside PayPal cancels the whole payment, snackbars cover the primary bar |
| 5 | Adaptivity | 2 | 2.0x text is tested on cart, checkout and the food bar; no landscape test on any new screen, pinned bars do not scroll, payment views have no stress test |
| **Total** | | **15/20** | **Good** (18 is Excellent) |

## Platform Conformance Verdict
**Pass with one gesture violation: reads as a native Material 3 Android app.** Top app bars with a leading close or back, `SnackBar` with Undo and View cart (no toasts), `AlertDialog` for the one decision that must interrupt (new cart), `RefreshIndicator` on checkout, Material icons only, a `LinearProgressIndicator` while PayPal loads, no hover affordances. System Back is handled deliberately on every payment state through `PopScope` (cancel on the PayPal page, reset on failure, home on success, blocked while confirming) and each is covered by a `handlePopRoute` test. Two things keep it from a clean pass:
- `PaymentWebViewPage` maps system Back, including the edge swipe, straight to "cancel payment" with no in-page history step and no confirmation (`payment_web_view_page.dart:19-23`). PayPal is a multi-step flow, so Back is the natural way to go one step back.
- The Undo and "Added to cart" snackbars are drawn over the pinned bottom bar (see P2 below), hiding the primary action while they show.

`canPop: false` on the payment screens also opts them out of the Android 14 back preview animation. That is a defensible trade for transactional screens, noted as P3.

## Executive Summary
- Audit Health Score: **15/20 (Good)**
- Issues: **0 P0, 1 P1, 3 P2, 5 P3**
- The glance and one-handed design holds: Pay is a single full-width 48dp button with the price in its label, totals and the order code use tabular figures, problems are icon plus text with the fix in the same row (Remove, "Set to N"), failure copy is human and has one retry plus one way out, and the result screens announce themselves.
- Top issues:
  1. [P1] System Back on the PayPal page cancels the payment outright: a stray edge swipe mid-login costs the student the order and a restart.
  2. [P2] Snackbars are drawn over the pinned bottom bars (Checkout, Add to cart), covering the primary action.
  3. [P2] The web view has no load-error handling: an offline or failed PayPal load leaves the system error page with only the close button.
  4. [P2] No landscape test, and the pinned bars plus the non-scrolling progress view are unproven in landscape at 2.0x.
- Next steps: fix the P1 and the three P2s, then run one emulator pass (TalkBack through pay-to-success, landscape, 2.0x, dark, Android 14 back gesture on the PayPal page).

## Detailed Findings by Severity

### P1
**[P1] Back on the PayPal page cancels the payment, with no step-back and no confirmation**
- Location: `app/lib/features/checkout/payment_web_view_page.dart:19-23` (`PopScope(canPop: false)` calling `notifier.cancel()`), `payment_web_view.dart:35-46` (no history handling)
- Category: Conformance
- Impact: PayPal login and approval run over several pages. Back (button or edge swipe) is how a one-handed user in a hurry corrects a step, and also how a thumb catches the screen edge by accident. Here either one cancels the PayPal order and the server order; the student returns to checkout and starts again ("Payment cancelled. Your cart is still here" is shown, so nothing is lost but time). This hits principle 1 (speed to a paid order). The tested behaviour (`payment_flow_test.dart:286`) is the intended one, so this is a design choice to revisit, not a bug against the spec.
- Guideline: Material / Android: system Back moves back one step inside the current context; it should not discard a flow in one gesture.
- Recommendation: on Back, ask the controller `canGoBack()` and `goBack()` first; only when there is no history, cancel. Keep the explicit close button as the one-tap cancel. Add a test using the fake web view for the history case.
- Suggested command: /impeccable harden

### P2
**[P2] Snackbars cover the pinned bottom action bar**
- Location: `cart_screen.dart:23-38` (Undo after remove), `add_to_cart_bar.dart:70-80` ("Added to cart" with View cart), theme `sf_theme.dart:201-203` (`SnackBarBehavior.floating`)
- Category: Conformance
- Impact: `SfBottomActionBar` sits in the Scaffold body, not in `bottomNavigationBar`, so a floating snackbar is laid over it. Removing a line hides Subtotal and Checkout for the Undo window; adding a food hides the stepper and the button. With TalkBack or switch access on, a snackbar that has an action stays until dismissed, so the cover can last. The user cannot see the total they are about to check out with. Unverified on device; follows from how Scaffold positions snackbars.
- Guideline: Material snackbars appear above bottom bars and FABs, not over the primary action.
- Recommendation: move the bar into `Scaffold.bottomNavigationBar` (floating snackbars then sit above it), or give the snackbar a bottom margin equal to the bar height. Add a test that the Checkout button stays tappable while the Undo snackbar is up.
- Suggested command: /impeccable layout

**[P2] The web view has no load-error handling and no dark background**
- Location: `payment_web_view.dart:35-46` (`NavigationDelegate` has `onNavigationRequest` and `onProgress` only; no `onWebResourceError`, no `setBackgroundColor`)
- Category: Conformance / Theming
- Impact: if PayPal cannot load (offline, DNS, gateway down), the user sees the platform error page inside the screen with only the close X, no "Try again", no copy in the app's voice, while the progress bar disappears at 100. In dark theme the view is white until the first paint. The failure path elsewhere in this phase is careful (every API error has copy and a retry); this one gap is on the payment step.
- Recommendation: handle `onWebResourceError` for the main frame by moving the payment to a failure state with the existing retry, or show `SfErrorState` with Reload over the view; set the controller background to `Theme.of(context).colorScheme.surface`. Related to QA SF-P4-CHKO-106 (web view hardening), which does not cover the error page.
- Suggested command: /impeccable harden

**[P2] No landscape coverage on the new screens; pinned bars and the progress view are unproven there**
- Location: tests `app/test/features/cart/*`, `app/test/features/checkout/*` (2.0x only; none uses landscape, and the payment views have no stress test at all); `sf_bottom_action_bar.dart:22-35`, `cart_screen.dart:108-137` (subtotal row plus button, never scrolls), `payment_progress_view.dart:15-39` (`Column(mainAxisSize.min)` in `Center`, not scrollable)
- Category: Adaptivity
- Impact: the cart bar is about 115dp at 1.0x (subtotal row, gap, 48dp button, 32dp padding) and grows with text. In phone landscape (about 360dp tall) with the app bar and the shell's bottom bar, that can leave the list one row or less at 1.5-2.0x. The progress view cannot scroll, so a two-line message at 2.0x in landscape may overflow. The success and failure views do scroll, so they are lower risk. Browse (P3) tested landscape; this phase did not carry it over.
- Guideline: Material adaptive: layouts must remain usable in landscape and at large font scale; pinned UI should not take most of the viewport.
- Recommendation: add landscape and landscape-plus-2.0x tests for cart, checkout and the four payment states; make the progress view scrollable; consider putting the subtotal into the bar's button label or letting the bar collapse its subtotal row in short windows.
- Suggested command: /impeccable adapt

### P3
**[P3] Back is swallowed silently while payment is confirming** (`payment_progress_view.dart:13-15`, `canPop: false` with no callback): the student pressing Back gets no feedback. It is correct to block (capture is in flight), but a one-line snackbar or the live message already on screen is enough. `canPop: false` here, on success, failure and the PayPal page also opts those screens out of the back preview animation; accepted for a transaction, worth a decision. `/impeccable polish`

**[P3] The order code is announced as text, not spelled out** (`payment_success_view.dart:47-69`): the live region wraps "Payment successful", the code and the ready time as one block, and the code is a `SelectableText` inside it. A code with letters and digits may be read as a word by TalkBack, and the code is the thing read to the stall. Give the code a `Semantics(label: ...)` with the characters separated. Whether the live region fires on first build or only on later changes is unverified on device; the screen replaces content in place (no route push), so confirm on an emulator that TalkBack moves focus to it. `/impeccable harden`

**[P3] Line problems and the blocked Pay button are not announced after a refresh** (`checkout_line_tile.dart:242-266`, `checkout_pay_bar.dart:40`): when a pull-to-refresh turns a line sold out, the error text appears and Pay turns disabled, but only the quote error state (`checkout_screen.dart:46-48`) is a live region. A screen-reader user finds out by exploring. Add a live region on the problem row or the blocking banner. `/impeccable clarify`

**[P3] Literal sizes outside the tokens** (`checkout_line_tile.dart:229,256` icon sizes 16 and 18; `payment_success_view.dart:111` check size 48; `sf_error_state.dart` 64): small, consistent with P3 Browse, but `SfSizes` already has `iconMd`. Also `CartStallHeader`'s open/closed pill appears only after the stall detail loads (`cart_stall_header.dart:23-46`), so the header shifts when it arrives; reserve the space or hide it until loaded in a stable way. `/impeccable polish`

**[P3] No dark-theme test or pass for any new screen**: colours all come from theme roles and `context.sf` tokens (`_CheckBadge` uses `ready.bg`/`ready.fg`, "Price updated" uses `scheme.primary`, which is the lighter `darkPrimary` in dark), so breakage is unlikely, but nothing proves contrast on the success badge, the warning banners or the web view in dark. Also carried from P3: the food hero `Image.network` still has no `cacheWidth`/`cacheHeight` (`food_details_body.dart:108-114`, no image URLs exist yet). `/impeccable audit` after the emulator pass

## Patterns & Systemic Issues
- **Device verification still lags code verification** (carried from SF-P1 to P3): TalkBack, the Android 14 back preview, landscape, dark and the PayPal page itself were reasoned from source and tests, not exercised. This phase has the most to lose from that, because it is the payment path.
- **Stress cases stop at 2.0x text**: every new screen has a 2.0x test; none has landscape or dark, and the four payment states have neither. Pinned bars make landscape the likely failure.
- **The error path stops at the web view's edge**: every API failure has copy, retry and a way out, but a failure inside the web view itself (network, load) has no equivalent.
- **Semantics tests assert that a live region exists, not what it says**: the tests find `liveRegion == true` widgets but do not assert their label text.

## Positive Findings
- Result and wait states are announced: confirming is a live region with a label (`payment_progress_view.dart:18-22`); failure wraps `SfErrorState` in a live region (`payment_failure_view.dart:33-41`); success wraps the heading, code and ready time (`payment_success_view.dart:47-80`). Each is covered by a test (`payment_flow_test.dart:136,318`).
- System Back is handled on every payment state and tested through `handlePopRoute`: the PayPal page cancels, failure resets, success goes home and never back, confirming blocks. The manifest enables the back callback.
- Brand rules held: green only as the success badge fill with a dark check (`payment_success_view.dart:99-115`), text in theme roles, no raw hex or `Colors.*` in any file read; spacing from `SfSpacing`.
- 48dp targets and spacing: remove is a 48dp `IconButton` with a tooltip (`sf_cart_line.dart:69-77`), the stepper is the shared 48dp component, `materialTapTargetSize.padded` covers the outlined buttons in the line tile, and Pay is a full-width theme button with the price in its label and a "loading" semantic while busy (`sf_button.dart:83`).
- Glanceable money: unit price, line total, subtotal and total use `SfPrice` and `SfText.tabular`; the pickup line says where and when ("Ready about N min after payment").
- Fix-in-place problem rows: sold out, unavailable and insufficient stock say what is wrong with icon plus text (never colour alone) and offer Remove or "Set to N" in the same row; the totals and price-changed note come from the server quote.
- Empty and error states exist on both screens: friendly cart-empty with a Browse menu action, checkout empty state, labelled skeleton, typed error with retry, human copy for each server code; Undo on remove through the right snackbar; the new-cart dialog is the one interrupting decision and has clear verbs.
- Layout: content capped at `SfSizes.maxContentWidth`, lists scroll, the food page keeps one scrolling column with the bar pinned, insets are applied by `SafeArea(top: false)` without doubling (the inner `SafeArea` consumes them).

## Recommended Actions
1. **[P1] `/impeccable harden`**: make Back on the PayPal page go back in web history first and cancel only at the start; handle `onWebResourceError` with the existing retry and set a theme-matched web-view background.
2. **[P2] `/impeccable layout`**: put the pinned bars where floating snackbars sit above them (Scaffold `bottomNavigationBar`), so Undo and "Added to cart" do not cover Checkout or Add to cart.
3. **[P2] `/impeccable adapt`**: add landscape and landscape-plus-2.0x tests for cart, checkout and the four payment states; make the progress view scrollable; check the cart bar height in short windows.
4. **[P3] `/impeccable harden`**: spell out the order code for TalkBack; make line problems and the disabled-Pay reason live regions.
5. **[P3] `/impeccable polish`**: feedback when Back is blocked while confirming; replace literal icon sizes with tokens; stable layout for the stall pill; add `cacheWidth` to the food hero when images exist.
6. Run one emulator pass (TalkBack from Pay to the success code, landscape, 2.0x, dark, Android 14 back gesture on the PayPal page, offline PayPal load), then re-run `/impeccable audit`. End with `/impeccable polish`.
