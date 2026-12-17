---
issue_id: "SF-P4-CHKO-118"
name: App still says PayPal with Stripe
type: Wishlist
status: Closed
severity: Medium
module: "CHKO"
---
### With PAYMENT_DRIVER=stripe the student still sees Pay with PayPal, a PayPal page title and PayPal error text.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / wording not driver-neutral
> - **Observation:** app/lib/features/checkout/checkout_pay_bar.dart:57 label 'Pay with PayPal', payment_web_view_page.dart:89 title 'PayPal', :129 "Couldn't load PayPal", payment_web_view.dart:93 semantics 'Loading PayPal', checkout_messages.dart:7 "PayPal isn't responding". The brief and docs say the app is unchanged, which is true for the flow but not for the labels. Backend wording was neutralised for refunds only.
> - **Root Cause:** The app hardcodes the provider name; the API does not tell the app which driver is active.
> - **Impact:** Misleading and an accessibility-label mismatch (screen reader says PayPal) on the Stripe page. Not a flow break.
> - **Action Items:**
>   - [ ] `Backend`: Optionally return a payment.provider / label in POST /orders
>   - [ ] `Frontend`: Use a neutral label (Pay now, Payment) or the server-given provider name in the five strings above.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Strings are provider-neutral: checkout_pay_bar.dart label 'Pay · <total>', payment_web_view_page.dart title 'Payment' and "Couldn't load the payment page", payment_web_view.dart semantics 'Loading payment page', checkout_messages.dart "Payment isn't responding. Try again."; doc comments reworded. app/lib has no user-visible 'PayPal' (only the intentional comment at providers/payment_url.dart:3). checkout_screen_test.dart:60 asserts no text contains 'PayPal'; widget tests and integration_test files (checkout_flow, checkout_slots_flow, orders_flow) use the new label. Re-run: 146 checkout and bottom-bar tests pass, flutter analyze clean.
> - **Sign-off:** 
