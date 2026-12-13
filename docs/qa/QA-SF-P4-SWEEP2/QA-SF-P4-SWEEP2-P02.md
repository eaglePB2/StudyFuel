---
issue_id: "QA-SF-P4-SWEEP2-P02"
name: Checkout 422 offers Back to cart
type: Verification
status: Closed
module: "CHKO"
---
### A cart-level validation error (422 with code null) shows Back to cart instead of Try again.
> [!check]  Detailed Verification
> - **Test Case:** SF-P4-CART-105 (checkout half). checkout_messages.dart:48-51 needsCartEdit = ApiValidationException with code == null; checkout_screen.dart:46-65 swaps label, icon (new SfErrorState.retryIcon, sf_error_state.dart:13,21,49) and action to context.go(Routes.studentCart). Coded 422s (stock, stall closed, price changed) keep Try again. checkout_screen_test.dart covers both.
> - **Result:** Pass.
> - **Conclusion:** Fixed. A code-less 422 can only come from request validation (items 1-20, quantity 1-20), so retrying can never succeed; routing to the cart is right.
