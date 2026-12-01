---
issue_id: "SF-P4-CHKO-006"
name: Driver misconfiguration fails late
type: Wishlist
status: Open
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
