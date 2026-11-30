---
issue_id: "SF-P4-CART-110"
name: Cart persistence and prices
type: Verification
status: Closed
module: "CART"
---
### The cart persists, survives corrupt storage, and the price cache updates with a Price updated note.
> [!check]  Detailed Verification
> - **Test Case:** cart_notifier_test.dart: round trip across containers, an emptied cart removes the key, corrupt storage cases start empty, quantity over 20 is clamped. checkout_screen_test.dart 'price updated': the line is flagged, the cached price is refreshed, the note is kept after a refresh, and absent when the price is equal. Reviewed cart_state.dart tryParse and checkout_quote_notifier.dart:48-62.
> - **Result:** Pass.
> - **Conclusion:** Local cart handling matches the spec. Cross-account behaviour is a separate defect (SF-P4-CART-102).
