# Impeccable audit (native Android / Flutter): SF-P4 Cart & Checkout screens and components

**History:** first pass 15/20 (0 P0, 1 P1, 3 P2, 5 P3) -> re-audit **18/20** (0 P0, 0 P1, 0 P2, 8 P3), after commits `2f4c498` and `4639957`. This page is the re-audit; the first-pass findings are carried in the status table below.

Evidence: source read plus tests. Read in full: `cart_screen`, `add_to_cart_bar`, `payment_web_view_page`, `payment_web_view`, `payment_progress_view`, `payment_screen`, `checkout_screen`, `checkout_pay_bar`, `payment_success_view` (the live-region part), `food_details_screen`, `food_details_body` (diff), `sf_bottom_action_bar`, `sf_app_shell`, `student_shell`, the router's shell wiring, `landscape_test`, and the test names and key assertions in `payment_web_view_page_test`, `cart_screen_test` and `add_to_cart_bar_test`. The rubric (`audit.native.md`, `android.md`) was applied from the first pass. Files unchanged since the first pass (`checkout_line_tile`, `cart_stall_header`, `sf_cart_line`, `checkout_body`) were not re-read in full; their status comes from `git diff 289ce80 HEAD` (not touched) plus targeted greps.

**What was run:** `flutter test test/features/cart test/features/checkout test/features/browse/food_details_screen_test.dart` in `app/`: **192 tests passed**. **What was not done:** no emulator, device, TalkBack, Android 14 back-gesture, dark-theme or real PayPal pass. Every web-view test uses the fake web view (`fakePayPal`), so the real `webview_flutter` calls (`canGoBack`, `onWebResourceError`, `setBackgroundColor`) are reviewed from source only. Statements about snackbar layout in the nested shell come from the widget tests plus framework behaviour, and are marked "unverified on device" where they matter.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Live regions on confirming, failure, success and the new load-failed state; labelled controls, 48dp targets; the order code is still read as plain text and line problems are still not announced; nothing verified with TalkBack |
| 2 | Performance | 3 | Small screens, no long unvirtualised lists; web view still rebuilds on each progress tick; hero `Image.network` still has no decode size (no image URLs exist yet) |
| 3 | Appearance & Theming | 4 | Tokens and theme roles throughout; web view now takes the theme surface as background; green only as a fill with dark text; a few literal icon sizes; no dark-theme test |
| 4 | Platform Conformance | 4 | Back steps back in PayPal then asks; floating snackbars sit above the pinned bars; Back is blocked while confirming; remaining gaps are small (dialog emphasis, silent Back block, back-preview opt-out) |
| 5 | Adaptivity | 4 | Landscape and landscape-at-2.0x tests for cart, checkout and all payment states; compact cart bar; progress view scrolls; the PayPal page in landscape is only checked with the fake view |
| | **Total** | **18/20** | **Excellent** (18-20); the lowest-confidence 18 in the set: device behaviour is unverified |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** The one gesture violation from the first pass is fixed. System Back and the edge swipe on the PayPal page first step back through the web view's history, and only on the first page (or the close button) open a standard `AlertDialog` "Cancel payment?" with "Keep paying" and "Cancel payment" (`payment_web_view_page.dart:31-66`). Back is ignored while confirming (`payment_progress_view.dart:13-15`), resets on failure, goes home on success. Snackbars (Undo, Added to cart) are drawn above the pinned bars, because the bars are now in `Scaffold.bottomNavigationBar` (`cart_screen.dart:35`, `food_details_screen.dart:53`). Remaining small points are P3. `canPop: false` on the payment screens still opts them out of the Android 14 back preview; accepted for a transaction, as before.

## Executive Summary
- Audit Health Score: **18/20 (Excellent)**
- Issues: **0 P0, 0 P1, 0 P2, 8 P3** (5 carried and still open, 3 new)
- All four non-P3 findings from the first pass are fixed in source and covered by tests that pass (status table below). The fixes introduced no P0-P2 problem.
- The five first-pass P3s are all still open; none was in scope of the fix commits.
- Top remaining issues:
  1. [P3] The order code is the one thing the student reads out at the stall, and it is still a plain `SelectableText` inside a block live region (`payment_success_view.dart:47-69`).
  2. [P3] After a refresh, a line that turned sold out and the now-disabled Pay button are not announced (`checkout_line_tile.dart`, `checkout_pay_bar.dart:40`).
  3. [P3] The "Cancel payment?" dialog gives the visual emphasis to the destructive choice (`payment_web_view_page.dart:52-59`).
- Next steps: one emulator pass (TalkBack from Pay to the success code, the real PayPal page with Back and offline load, landscape, dark), then the P3 polish.

## Status of the first-pass findings

| First-pass finding | Status | Evidence |
|---|---|---|
| P1 Back on PayPal cancels the payment outright | **Fixed** | `payment_web_view_page.dart:31-34` `_back()` calls `_controls.goBack()` first, dialog only if no history; `payment_web_view.dart:78-82` `canGoBack`/`goBack`; close button opens the dialog (`:87`); Back during capture blocked by `PaymentProgressView` `canPop: false`; dialog is a standard `AlertDialog`, barrier tap = Keep paying. Tests in `payment_web_view_page_test.dart`: history steps back with no dialog, first page asks, history used up then asks, Keep paying, Cancel payment, close button with history, ignored while confirming. |
| P1 sub-item: dialog vs payment-state race (QA CHKO-113) | **Fixed** | `_confirmCancel` (`:36-66`): `_dialogOpen` guard against a second dialog, notifier and root navigator read before the await, `ref.listenManual` pops the dialog if the state leaves `PaymentAwaitingApproval` (approval, cancel_url), listener closed afterwards. The listener fires synchronously on the state change, before `PaymentScreen` swaps the page out, so it is not torn down early. Tests: approval while open, cancel_url while open, second Back adds no dialog. |
| P2 Snackbars cover the pinned bottom bar | **Fixed** (unverified on device) | Cart: `CartScreen` wraps its `Scaffold` in its own `ScaffoldMessenger` with the bar in `bottomNavigationBar` (`cart_screen.dart:23-36`); food page bar moved from the body to `bottomNavigationBar` (`food_details_screen.dart:52-53`, `food_details_body.dart` now only a `ListView`). Tests: "Undo snackbar sits above the Checkout bar" (also taps Checkout while it shows) and "Added to cart snackbar sits above the bar" (`snack.bottom <= bar.top`). |
| P2 Web view load error and background | **Fixed** (real web view unverified) | `onWebResourceError` filtered to the main frame (`payment_web_view.dart:61-63`) -> `_loadFailed` -> `_LoadFailed` with `SfErrorState` (live region), Retry (new keyed web view, same payment) and Cancel (`payment_web_view_page.dart:93-146`); `setBackgroundColor(colorScheme.surface)` in `didChangeDependencies` (`:70-76`). Tests: shows error with Retry and Cancel, Retry reloads with payment untouched, Cancel cancels. |
| P2 No landscape coverage; pinned bars; progress view | **Fixed** | New `landscape_test.dart` (800x360, at 1.0x and 2.0x): cart (bar height < 150, last line reachable), checkout (Pay visible, Total reachable), PayPal page, load-failed, confirming, failure, success. `PaymentProgressView` is now in a `SingleChildScrollView` (`:18`). Cart bar goes compact below 480dp window height (subtotal moves into the button label, `cart_screen.dart:109-151`) with a test that the compact bar announces the subtotal. Food page landscape tests still exist and pass. |
| P3 Back swallowed silently while confirming | **Still open** | `payment_progress_view.dart:13-15` unchanged in behaviour: `canPop: false`, no feedback. |
| P3 Order code announced as text | **Still open** | `payment_success_view.dart:47-69` unchanged. |
| P3 Line problems / blocked Pay not announced | **Still open** | `checkout_line_tile.dart` and `checkout_pay_bar.dart` untouched; only the quote error state is a live region. |
| P3 Literal sizes; stall pill layout shift | **Still open** | `checkout_line_tile.dart:96,123` (16, 18), `payment_success_view.dart:111` (48); `cart_stall_header.dart` untouched. |
| P3 No dark-theme test; hero `cacheWidth` | **Still open** | No dark-mode test for any SF-P4 screen; no `cacheWidth`/`cacheHeight` anywhere in `lib` (`food_details_body.dart:96` `Image.network`). |

## Detailed Findings by Severity

### P0, P1, P2
None.

### P3
**[P3] Back is swallowed silently while payment is confirming** (`payment_progress_view.dart:13-15`): correct to block (capture is in flight), but the student gets no feedback. One snackbar line ("Confirming your payment, one moment") or relying on the message already on screen is enough. `canPop: false` on the PayPal page, failure, success and progress also opts those screens out of the Android 14 back preview; accepted for a transaction, worth an explicit decision. `/impeccable polish`

**[P3] The order code is announced as text, not spelled out** (`payment_success_view.dart:47-69`): the live region wraps "Payment successful", the code and the ready time as one block; the code is a `SelectableText`. A mixed letter-digit code may be read as a word, and it is the thing read to the stall. Give it `Semantics(label: ...)` with characters separated. Whether the live region fires on first build is unverified on device (the screen replaces content in place, no route push). `/impeccable harden`

**[P3] Line problems and the blocked Pay button are not announced after a refresh** (`checkout_line_tile.dart` problem row, `checkout_pay_bar.dart:40`): a refresh that turns a line sold out shows the error text and disables Pay, but only the quote error state (`checkout_screen.dart:46-48`) is a live region. `/impeccable clarify`

**[P3] Literal sizes outside the tokens; stall pill shifts the header** (`checkout_line_tile.dart:96,123`, `payment_success_view.dart:111`, `sf_error_state.dart` 64; `cart_stall_header.dart:23-46`): the open/closed pill appears only after the stall detail loads, so the header shifts. Use `SfSizes` and reserve the space. `/impeccable polish`

**[P3] No dark-theme test; hero image has no decode size** (all SF-P4 screens; `food_details_body.dart:96`): colours come from theme roles, so breakage is unlikely, but nothing proves contrast on the success badge, warning banners or the load-failed state in dark. The new web-view background (`colorScheme.surface`) is also unproven in dark; PayPal's own page paints white once loaded. `/impeccable audit` after the emulator pass

**[P3] NEW: the cancel dialog's emphasis is inverted** (`payment_web_view_page.dart:52-59`): "Keep paying" is a `TextButton`, "Cancel payment" is the `FilledButton`, so the destructive choice looks like the primary one, and its label equals the close button's tooltip. Make "Keep paying" the filled button (the safe default) and "Cancel payment" the text button. Related inconsistency: on the load-failed state, system Back opens the dialog but the on-screen Cancel button cancels immediately (the code comment explains why: nothing was entered yet); fine, but a student sees two behaviours for one intent. `/impeccable polish`

**[P3] NEW: web-view edges not covered** (`payment_web_view.dart:55-65`; all web-view tests use the fake): only `onWebResourceError` (main frame) is handled; an HTTP error page from PayPal (`onHttpError`) still shows PayPal's own error inside the screen with only the close button, and the real `canGoBack`/`goBack`/`setBackgroundColor` path has never run in a test or on a device. Add `onHttpError` for the main frame to the same failure state, and cover it in the emulator pass. `/impeccable harden`

**[P3] NEW: the cart tab's own `ScaffoldMessenger` may keep a stale Undo across tab switches** (`cart_screen.dart:23`, `student_shell.dart`): the cart branch lives in the shell's indexed stack, which disables tickers for the hidden branch, so a snackbar still up when the student switches tabs may freeze and reappear on return, with an Undo for a removal they have forgotten. It does not leak into other tabs (a separate messenger shows it only in the cart's Scaffold) and it is not lost either: the shell Scaffold no longer shows cart snackbars over the nav bar. Unverified (reasoned from the framework, no test). Hide the snackbar when the tab loses focus, or accept it. `/impeccable harden`

## Checks for problems introduced by the fixes

- **ScaffoldMessenger nesting (cart):** the cart's inner messenger shows Undo in the cart's Scaffold only, above its bar and above the shell's `NavigationBar` (portrait) or beside the `NavigationRail` (800x360 landscape, width >= 600). The test removes the last line too: the snackbar and Undo survive the switch to the empty state because the messenger sits above the Scaffold. No snackbar is lost; the shell no longer shows the cart's. `_Lines._remove` takes `ScaffoldMessenger.of(context)` from a context under the new messenger. OK; the stale-on-return case is the P3 above.
- **Food page:** the route is outside the shell, so it uses the root messenger; "Added to cart / View cart" shows above `bottomNavigationBar`. `View cart` calls `router.go`; an unpressed snackbar can still appear over the shell Scaffold after Back (same as before the fix, accepted).
- **bottomNavigationBar, insets, keyboard:** no text field on the cart or food screens, so the keyboard case does not arise. Bottom padding: the `Scaffold` removes it from the body when a bottom bar exists, and the bar's own `SafeArea(top: false)` applies it once; in the cart it sits inside the shell Scaffold's body, which also removes it. No double padding by reading; unverified with gesture navigation on a device.
- **Checkout** keeps its Pay bar in the body `Column` (not `bottomNavigationBar`). It shows no snackbar, so nothing covers it; if a snackbar is ever added there, move the bar first.
- **Landscape bar sizing:** cart bar < 150dp tested at 2.0x landscape; the compact threshold (window height < 480) also triggers in split-screen portrait on a small phone, which is the right behaviour. Checkout and food bars are one row.
- **Compact label semantics:** the compact checkout wraps `SfButton` in a `Semantics` with `excludeSemantics: true` ("Checkout, subtotal RM x", button, tap). The visible text "Checkout · RM x" contains the spoken name, so voice access still works. The wrapper replaces the button's own semantics (no enabled flag), acceptable because the button is never disabled. Covered by a test.
- **Dialog accessibility:** a standard `AlertDialog` (route-scoped semantics, focus trapped, Back or barrier tap dismisses to Keep paying), two text-labelled actions, 48dp targets from the theme. Only the emphasis point above.
- **Food page bar vs reload (observation, not scored):** `ref.watch(foodDetailProvider(id)).value` keeps the bar while the body shows a loading or error state after a failed refresh, and `_AddToCartBarState._max` is fixed at first build, so stale stock stays in the stepper until the page is reopened. Verify whether the provider keeps a value in the error state; pre-existing in part.

## Patterns & Systemic Issues
- **Device verification still lags code verification** (carried from SF-P1 to P3): TalkBack, the Android 14 back preview, dark, and the real PayPal page were reasoned from source and fake-web-view tests. Phase P4 is the payment path, so this is the main reason the 18 is not higher.
- **Semantics tests assert that a live region exists, not what it says.**
- **The fixes closed the structural gaps (Back, snackbars, load errors, landscape); what remains is announcement quality and token tidiness**, both low risk and unchanged since the first pass.

## Positive Findings
- Back is now a real navigation model on the PayPal page: step back, then confirm; the close button is the explicit exit; the dialog closes itself when the payment state changes underneath it (approval, cancel_url), tested.
- Pinned bars no longer hide under snackbars, with tests that tap the primary action while the snackbar is up.
- The load-failed state is in the app's voice, with a live region, Retry (same payment) and Cancel; the web view takes the theme surface as its background.
- Landscape is covered on every new screen and payment state at 1.0x and 2.0x, and the compact cart bar keeps the list usable.
- Result and wait states announce themselves (confirming, failure, success, load-failed); 48dp targets; tokens and theme roles only; brand green only as a fill with dark text; glanceable money with tabular figures; fix-in-place problem rows; empty and error states on both screens.

## Recommended Actions
1. **[P3] `/impeccable harden`**: spell out the order code for TalkBack; live region for line problems and the disabled-Pay reason; handle `onHttpError` for the main frame; decide on the stale cart Undo.
2. **[P3] `/impeccable polish`**: swap the dialog emphasis; feedback when Back is blocked while confirming; replace literal icon sizes with tokens; stable layout for the stall pill; `cacheWidth` on the food hero once images exist.
3. Run one emulator pass (TalkBack from Pay to the success code, real PayPal page: Back through its history, edge swipe, offline load; landscape; 2.0x; dark; Android 14 back gesture), then re-run `/impeccable audit`. End with `/impeccable polish`.
