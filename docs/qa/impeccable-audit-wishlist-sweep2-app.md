# Impeccable audit: wishlist sweep 2 (app), native Android Flutter

Date 2026-12-11. Command: `impeccable audit` (code-level; no emulator, no goldens). Scope: screens whose look or behaviour changed in `git diff main...HEAD -- app/lib`:
1. Food page: `add_to_cart_bar.dart` (cap snackbar, pause expiry), `food_merchant_row.dart`.
2. Pause badge call sites: `merchant_details_body.dart`, `home_partners_section.dart`, `cart_stall_header.dart` (via `merchant_status.dart`).
3. Checkout quote error: `checkout_screen.dart`, `sf_error_state.dart` (new `retryIcon`).
4. `payment_screen.dart` idle redirect.

PRODUCT.md read (Operate mode; students one-handed and hurried). No DESIGN.md. Nothing was fixed or committed beyond this report.

## Score: 17 / 20 (Good)

| # | Dimension | Score | Why |
|---|-----------|-------|-----|
| 1 | Accessibility | 3 | Error state keeps its live region and the Back to cart button is a 48 dp `SfButton`; the cap message is a snackbar (announced). The pill and Add button change at pause end with no announcement |
| 2 | Performance | 4 | One `Timer` per distinct `paused_until`, cancelled on dispose; no polling; one refetch at expiry |
| 3 | Appearance & Theming | 4 | Only existing `Sf*` widgets, tokens and Material icons; no new literals or colours |
| 4 | Platform Conformance | 3 | Standard snackbar, button and back navigation; the idle payment route shows one empty frame before it redirects |
| 5 | Adaptivity | 3 | Existing 2.0x tests still pass for food, checkout and merchant pages; the new Back to cart state and the cap snackbar have no 2.0x test |
| | **Total** | **17/20** | Good |

## Findings

- P0: none.
- P1: none.
- P2 (1)
  1. After the local pause ends and before the refetch returns, the stall can read Closed and the button "Stall closed": `merchant_status.dart:28-34`, `add_to_cart_bar.dart:43`. `is_open_now` was false only because of the pause. Same as QA wishlist item P05. Recommendation: while the reload is pending show no pill and keep the button in a neutral loading state, or send `is_open_now` that excludes the pause.
- P3 (3)
  1. The badge and Add button change with no spoken cue at pause end. Wrapping the "Paused, back at ..." helper in a live region would announce the change.
  2. `/checkout/pay` opened with no payment shows an empty `Scaffold` for one frame (`payment_screen.dart`, post-frame redirect). Invisible in practice; a plain spinner would avoid any flash.
  3. The "Your cart is full (20 foods)..." snackbar offers View cart, which is the right exit, but the Add button itself stays enabled and only explains after the tap. Acceptable at this scale (only stalls with more than 20 foods).

## What is good (keep)

- The invalid-cart error now ends in a button that works (Back to cart), with a cart icon instead of the refresh icon, rather than a retry that can never succeed.
- Pause logic is one provider plus one helper (`isPausedNow`), reused by all five call sites; the server stays the authority at checkout, so a wrong phone clock only changes the display.
- Already-expired pauses at load schedule no timer and cause no refetch loop.
