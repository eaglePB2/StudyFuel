---
issue_id: "SF-P4-CART-105"
name: Cart does not cap lines at 20
type: Wishlist
status: Closed
severity: Medium
module: "CART"
---
### The cart accepts more than 20 different foods, but the API allows 1-20 lines, so checkout fails with a validation error the screen cannot fix.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract conformance / UX
> - **Observation:** cart_notifier.dart add() has no line limit (only the per-line quantity is capped at 20, cart_line.dart:25). docs/api/checkout-v1.md: '1-20 lines'. checkout_messages.dart:41-42 maps ApiValidationException to 'Remove items you don't need', but checkout_screen.dart:41-47 offers only Try again, which cannot succeed; the student must go back to the cart tab.
> - **Root Cause:** Client does not enforce the line limit.
> - **Impact:** Only a stall with more than 20 foods is affected, so unlikely today; the dead-end Try again is poor UX.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Block or message the 21st distinct food in AddToCartBar / CartNotifier, and add a test.


> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** cart_state.dart:25 maxLines = 20; cart_notifier.dart:48-67 add() refuses a new line past 20 and returns false; add_to_cart_bar.dart:70-90 shows a 'cart is full' snackbar; checkout_screen.dart:46-65 + checkout_messages.dart:48-51 show Back to cart (go to the cart tab) for a code-less 422. Tests: cart_notifier_test.dart, add_to_cart_bar_test.dart:203, checkout_screen_test.dart. Report: QA-SF-P4-SWEEP2.
> - **Sign-off:** 
