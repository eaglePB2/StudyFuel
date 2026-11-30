---
issue_id: "SF-P4-CHKO-108"
name: Contract error codes
type: Verification
status: Closed
module: "CHKO"
---
### Every error code in checkout-v1.md is handled as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** checkout_repository_test.dart and payment_flow_test.dart: cart_invalid with quote (stays on checkout, shows returned quote), payment_gateway_error on create (notice) and on capture (retry capture, no new order), payment_declined (retry reopens the same page, or a new order after expiry), order_expired (silent new order with copy), out_of_stock (back to checkout, quote refreshed), order_not_payable, 404 and 403 (no retry), network error on capture (retryable), 422 validation, 429. Read of payment_notifier.dart:136-163 and checkout_messages.dart:18-54.
> - **Result:** All pass. flutter analyze is clean in app/ and app/widgetbook/; flutter test in app/ is 814 passed, 0 failed.
> - **Conclusion:** The failure paths match the contract. Capture-time out_of_stock returns to checkout without a retry, and a gateway outage retries capture, which is idempotent.
