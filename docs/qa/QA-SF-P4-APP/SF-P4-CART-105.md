---
issue_id: "SF-P4-CART-105"
name: Cart does not cap lines at 20
type: Wishlist
status: Open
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
