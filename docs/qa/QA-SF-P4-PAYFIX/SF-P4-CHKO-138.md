---
issue_id: "SF-P4-CHKO-138"
name: No Flutter test for new codes
type: Wishlist
status: "Closed"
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

## History

**Re-audit 2026-12-22 (uncommitted, base 46a6f90):** Closed. Tests added: checkout_repository_test.dart:179-191, payment_flow_test.dart:626-715 (payment_refunded no retry; amount_too_small minimum, Pay off, clears). amount_too_small no longer offers a retry (payment_notifier.dart:111-118, checkout_pay_bar.dart:43). Leftover: fallback without minimum_sen, see [SF-P4-CHKO-140](../QA-SF-P4-CHKO138/SF-P4-CHKO-140.md).

**Closed 2026-12-22:** Fix by the task session on branch claude/chko-138-payment-errors-ca2adb; no PR yet. Checked by: flutter test test/features/checkout 152 passed, flutter analyze clean. Not tested: device or emulator run.
