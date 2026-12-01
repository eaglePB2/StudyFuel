---
issue_id: "SF-P4-CART-102"
name: Cart survives logout and account switch
type: Bug
status: Closed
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


> [!check] 2026-12-01 Re-Audit
> - **Status:** Fixed
> - **Resolution:** cart_notifier.dart:15-18, 29-43: stored cart key is cart.v1.<userId> from cartOwnerProvider (session user id); signing out of a known user (logout, 401, deactivation) removes that user's stored cart (cart_notifier.dart:40-42); paymentProvider rebuilds to Idle on owner change (payment_notifier.dart:31). Nothing is stored while nobody is signed in (cart_notifier.dart:156-158). Switching user without logout loads the new user's own cart and leaves the old one stored under its own key, which is isolated. Trade-off accepted: an expired session followed by the same user logging in starts with an empty cart. Note, not a bug: the stored-cart removal runs inside build, so it needs build to run on the sign-out transition; cart_notifier_test.dart reads the provider after every switch, so a logout with no listener on cartProvider is not covered (the nav badge keeps it listened in the shell). Tests 'user B never sees the cart of user A', 'logout clears the stored cart' fail without the fix (old fixed key). Integration test edit (checkout_flow_test.dart:136) analyzes clean; not run.
> - **Sign-off:** 
