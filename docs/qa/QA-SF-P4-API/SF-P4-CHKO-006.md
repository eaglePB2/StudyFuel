---
issue_id: "SF-P4-CHKO-006"
name: Driver misconfiguration fails late
type: Wishlist
status: Closed
severity: Low
module: "CHKO"
---
### Production can silently run the fake driver, or the paypal driver with empty keys, and capture ignores which driver created the payment.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Configuration safety
> - **Observation:** backend/config/services.php:32 defaults PAYMENT_DRIVER to fake, so a missing env in production hands the student a /dev/fake-paypal URL that does not exist (the route is local/testing only). backend/app/Providers/PaymentServiceProvider.php:16-27 builds PayPalGateway with empty client id/secret without complaint (fails later as a 502). OrderController.php:104 captures through the active gateway even if payment.driver differs (a fake id sent to PayPal).
> - **Root Cause:** No boot-time validation.
> - **Impact:** Confusing 502s or dead approve links after a bad deploy; the driver-switch case is dev-only.
> - **Action Items:**
>   - [ ] `Backend`: Throw when resolving the gateway if the driver is fake outside local/testing, or paypal has an empty id/secret; refuse capture when payment.driver differs from the active driver.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 58a8ce0. `backend/config/services.php:32` has no default; `backend/app/Providers/PaymentServiceProvider.php:20-37` builds PayPal only for `paypal`, FakeGateway only when `fake` and APP_ENV is local/testing, otherwise logs (no secrets) and throws PaymentGatewayException (502 `payment_gateway_error`, never falls back to fake). Proof: `Checkout/PaymentsInfrastructureTest.php::refuses the fake or a missing driver outside local and testing, and logs without secrets`, `::has no default driver in config`, `::allows paypal in production and fake in local`; `Checkout/CaptureOrderTest.php::answers 502 and releases no food when production has no real driver`. Ran 70 passed with the neighbouring checkout/invite/partner files. Residual (not in the sweep row): a `paypal` driver with empty client id/secret still fails only at the first call (502), and capture does not compare payment.driver with the active driver; kept in wishlist-remaining-backend.md.
> - **Sign-off:** 
