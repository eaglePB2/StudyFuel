---
issue_id: "SF-P4-CHKO-127"
name: App shows wrong text for new error codes
type: Bug
status: Closed
severity: Medium
module: "CHKO"
---
### payment_refunded and amount_too_small reach the app as a generic 422 and it shows 'Your cart isn't valid', not the server's refund or minimum message.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Contract not honoured by client
> - **Observation:** app/lib/features/checkout/checkout_messages.dart:21-50 (messageFor) maps only five codes; any other 422 becomes ApiValidationException (api_client.dart:146-158) and the text 'Your cart isn't valid. Remove items you don't need and try again.' (line 47-48). payment_notifier.dart:170-198 has no case for payment_refunded (default: retry none) and the create path (line 121-125) shows that text with retry newOrder for amount_too_small. docs/api/checkout-v1.md says 'The app shows message instead of the underlying error'; the app files are not in the diff.
> - **Evidence:** Static read of the app code against the diff; no widget test run.
> - **Root Cause:** New API codes were added without the matching client mapping.
> - **Impact:** A student just refunded in full is told their cart is invalid and may pay again (a second charge); a student under MYR 2.00 gets a misleading cart message, with a retry button that can never work.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add payment_refunded and amount_too_small to messageFor (use the refund and minimum copy), no auto-recreate of the order on payment_refunded, plus a widget test for each. Or change the docs line if the PO defers the app work.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** checkout_messages.dart:20-24 adds paymentRefunded and amountTooSmall; :35-36 maps both codes in messageFor. Capture path falls to the default branch (payment_notifier.dart:187-195): PaymentFailed, retry none, since 422 is not transient. Create path shows the message with retry newOrder. checkout-v1.md now says the app maps both. Flutter tests NOT run, and no widget test for the new codes exists (SF-P4-CHKO-138).
> - **Sign-off:**
