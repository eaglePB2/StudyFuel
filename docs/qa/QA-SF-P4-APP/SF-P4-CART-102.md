---
issue_id: "SF-P4-CART-102"
name: Cart survives logout and account switch
type: Bug
status: Open
severity: Medium
module: "CART"
---
### The cart is stored under one global key and never cleared on logout, so the next account on the phone sees and can order the previous student's cart.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Data isolation / privacy
> - **Observation:** cart_notifier.dart:20 stores the cart under the fixed key 'cart.v1' with no user id. grep for cartProvider, cart.v1 and sharedPreferences outside features/cart and features/checkout finds only main.dart:16, so session_notifier.dart logout() (lines 98-106) and handleUnauthorized never clear the cart. paymentProvider state is likewise not reset on logout.
> - **Evidence:** grep result above (no reference to the cart in features/auth or core/api). No test covers logout with a non-empty cart. Not executed.
> - **Root Cause:** CartNotifier is not tied to the session; the SharedPreferences value outlives the token.
> - **Impact:** On a shared phone, student B signs in and sees student A's items, and the first Pay creates an order for them under B's account. Also leaks A's food choices.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Clear the cart and reset paymentProvider when the session ends or the user id changes, or key the stored cart by user id. Add a test: sign out with a cart, sign in as another user, expect an empty cart.
