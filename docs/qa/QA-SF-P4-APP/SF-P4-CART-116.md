---
issue_id: "SF-P4-CART-116"
name: Snackbars above bottom bars
type: Verification
status: Closed
module: "CART"
---
### Cart and food-details snackbars now sit above their bottom bars with undo working and no cross-screen leakage.
> [!check]  Detailed Verification
> - **Test Case:** Read cart_screen.dart:17-37 and food_details_screen.dart:26-54 and ran the updated cart_screen_test.dart and add_to_cart_bar_test.dart (in the full run). CartScreen has its own ScaffoldMessenger, so `_remove` shows its Removed/Undo bar through that messenger above `bottomNavigationBar` (_CheckoutBar); Undo restores the line; the shell's messenger is not used, so nothing doubles up or leaks to other tabs. Other screens keep the app messenger. FoodDetailsBody is list-only; AddToCartBar is the screen's `bottomNavigationBar`, kept during a reload (`.value`). Scaffold applies the bottom inset once for a bottomNavigationBar. The compact checkout bar passes at 800x360 and 2.0x (landscape_test.dart).
> - **Result:** Pass.
> - **Conclusion:** Meets the stated checks. Not run on a device (overlap with the shell nav bar).
