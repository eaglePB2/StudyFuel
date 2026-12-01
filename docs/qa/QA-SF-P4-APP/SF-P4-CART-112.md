---
issue_id: "SF-P4-CART-112"
name: Reported deviations
type: Verification
status: Closed
module: "CART"
---
### The three deviations reported by the builder are acceptable, with one unverified.
> [!check]  Detailed Verification
> - **Test Case:** 1) The removed test 'P3 has no add-to-cart control' is obsolete by design; add_to_cart_bar_test.dart covers the new control and food_details_screen_test.dart updates the Sold out count. 2) 'Cart updated' when the food is already in the cart (add_to_cart_bar.dart:73, test line 143) is accurate copy. 3) integration_test/checkout_flow_test.dart analyzes clean but was not run; its regex for an <a> link with text Approve assumes the backend's fake PayPal markup, and no fake PayPal route exists in this worktree's backend/, so it cannot be confirmed here.
> - **Result:** Items 1 and 2 pass. Item 3 unverified.
> - **Conclusion:** Run checkout_flow_test.dart against the finished backend before release; no code change needed now.
