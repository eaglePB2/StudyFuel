---
issue_id: "AF-P3-PAY-103"
name: PayPal refund request shape and errors
type: Verification
status: Closed
module: "PAY"
---
### POST captures/{id}/refund, empty amount, PayPal-Request-Id refund-{code}, COMPLETED and PENDING accepted, everything else a failure with no leak.
> [!check]  Detailed Verification
> - **Test Case:** PayPalGateway.php:84-104 and RefundGatewayTest (Http::fake: header, note cut to 255, COMPLETED and PENDING, other status, 4xx, 5xx, timeout, token failure; no secret in the result or log).
> - **Result:** Admin-visible text is one fixed string (Refunds.php:47); details go to Log::warning without token or body. FakeGateway fails by switch or by SF-FAIL code only in local/testing; SF-FAIL contains I, which the code alphabet never yields.
> - **Conclusion:** Gateway contract met.
