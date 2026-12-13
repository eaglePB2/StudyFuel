---
issue_id: "QA-SF-P4-SWEEP2-P01"
name: Cart line cap fixed
type: Verification
status: Closed
module: "CART"
---
### A 21st distinct food is refused with a message and the cart is unchanged.
> [!check]  Detailed Verification
> - **Test Case:** SF-P4-CART-105. cart_notifier.dart:48-67 add() returns false when the food is a new line and lines.length >= CartState.maxLines (cart_state.dart:25, 20; matches backend CartRequest.php:15 max:20). add_to_cart_bar.dart:70-90 shows 'Your cart is full (20 foods)...' on false. Merging into an existing line and the other-stall replace path still return true. cart_notifier_test.dart (cap, merge at 20, replace) and add_to_cart_bar_test.dart:203 (21st food).
> - **Result:** flutter test test/features/cart: pass.
> - **Conclusion:** Fixed; design point (a) accepted, the client limit equals the server limit.
