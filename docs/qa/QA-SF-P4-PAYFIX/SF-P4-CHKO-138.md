---
issue_id: "SF-P4-CHKO-138"
name: No Flutter test for new codes
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The new payment_refunded and amount_too_small mappings in the app have no widget or unit test, and the Flutter suite was not run.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage
> - **Observation:** app/lib/features/checkout/checkout_messages.dart:20-24,35-36 changed; grep of app/test finds no payment_refunded or amount_too_small. Also on the create path amount_too_small offers retry newOrder, which can only fail again until the cart changes.
> - **Root Cause:** Fix made without client tests; Flutter not run by order.
> - **Impact:** A later edit to messageFor could silently bring back the generic cart text.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a CheckoutMessages test for both codes and a payment_notifier test for payment_refunded (no retry); consider no retry for amount_too_small.
