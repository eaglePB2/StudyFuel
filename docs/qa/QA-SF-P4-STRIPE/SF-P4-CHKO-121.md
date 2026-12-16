---
issue_id: "SF-P4-CHKO-121"
name: Contract and capture matching
type: Verification
status: Closed
module: "CHKO"
---
### PaymentGateway interface unchanged; Stripe capture counts paid only when payment_status is paid and amount, currency and order id match.
> [!check]  Detailed Verification
> - **Test Case:** StripeGatewayTest.php (24 tests pass, run in this audit): paid, unpaid stays retryable 422, amount mismatch answers 502 and changes nothing; StripeGateway.php:46-63 read.
> - **Result:** Interface and CaptureResult/RefundResult shapes are the same as HEAD (no change to PaymentGateway.php). Anything other than paid returns captured=false; a paid session that does not add up throws (502), never declines or pays. PaymentIntent id is stored as capture_id.
> - **Conclusion:** Meets the contract.
