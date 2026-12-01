---
issue_id: "SF-P4-CHKO-111"
name: Secrets, gating, a11y
type: Verification
status: Closed
module: "CHKO"
---
### No payment secret in the app, Pay gated by can_order, and the accessibility basics hold.
> [!check]  Detailed Verification
> - **Test Case:** grep for secret, client_secret and PAYPAL_ in app/lib finds nothing relevant; the app only reads approve_url, return_url and cancel_url from the server and never builds them (order.dart PaymentSession). checkout_screen_test covers every blocking code and line problem disabling Pay, with Remove and Set to {stock} fixes. The theme sets MaterialTapTargetSize.padded (sf_theme.dart:80) and the remove icon uses a 48dp box; the success badge uses brand green as a fill with onGreen foreground; Price updated uses scheme.primary (blue), not green text. Live regions on progress, failure and success; 2.0x text tests for cart, checkout and add-to-cart.
> - **Result:** Pass.
> - **Conclusion:** Meets the stated checks. Not run: TalkBack on a device, contrast measurement, and the Widgetbook Playwright spec (edited, not run).
