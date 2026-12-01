---
issue_id: "SF-P4-CHKO-016"
name: Config, provider and payment pages
type: Verification
status: Closed
module: "CHKO"
---
### Env keys, driver binding, dev page condition and return/cancel pages are as specified.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/PaymentsInfrastructureTest.php; git diff of .env.example, config/services.php, config/studyfuel.php, phpunit.xml; routes/web.php:7-14.
> - **Result:** .env.example has PAYMENT_DRIVER=fake, PAYPAL_MODE=sandbox and empty PAYPAL_CLIENT_ID/SECRET, no secrets anywhere in the diff; singleton binding by driver with a clear error for an unknown one; dev page only when fake driver and local/testing; return/cancel pages render without cookies or session; fake approve and cancel redirect to the right urls; the fake id pattern restricts the route.
> - **Conclusion:** Meets the Payment gateway section.
