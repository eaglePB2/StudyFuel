---
issue_id: "SF-P4-CHKO-017"
name: PayPalGateway request and error mapping
type: Verification
status: Closed
module: "CHKO"
---
### Orders v2 payload, MYR exact strings, token cache and error mapping.
> [!check]  Detailed Verification
> - **Test Case:** tests/Unit/PayPalGatewayTest.php (17 tests, Http::fake with preventStrayRequests); PayPalGateway.php read.
> - **Result:** intent CAPTURE, reference_id = code, amount MYR with a string value from integer arithmetic ('0.05', '17.05', '1000.00'; no float), return/cancel urls and PAY_NOW in payment_source.paypal.experience_context, PayPal-Request-Id = code, basic-auth client-credentials token cached with expiry minus 60 s, one refresh on 401, sandbox/live hosts, 10 s and 5 s timeouts, ConnectionException/5xx/unknown 422 mapped to PaymentGatewayException, ORDER_NOT_APPROVED/INSTRUMENT_DECLINED to declined, ORDER_ALREADY_CAPTURED resolved by a lookup. Doubts about unverified shapes are in SF-P4-CHKO-001 and -003.
> - **Conclusion:** Consistent with the contract and with my knowledge of Orders v2.
