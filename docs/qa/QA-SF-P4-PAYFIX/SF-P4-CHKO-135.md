---
issue_id: "SF-P4-CHKO-135"
name: Gateway interface change is deliberate
type: Verification
status: Closed
module: "CHKO"
---
### PaymentGateway gained paysBeforeCapture() and minimumAmountSen(); this supersedes SF-P4-CHKO-124 ('interface unchanged').
> [!check]  Detailed Verification
> - **Test Case:** PaymentGateway.php:17-25; implemented in FakeGateway.php:43-51, PayPalGateway.php:84-93, StripeGateway.php:77-86; the Pest anonymous gateway extends FakeGateway, so no other implementer breaks (grep over app and tests).
> - **Result:** PayPal and fake return false and 0, so their behaviour is unchanged.
> - **Conclusion:** Deliberate, documented in checkout-v1.md; note it for anyone adding a driver.
