---
issue_id: "SF-P4-CHKO-137"
name: Docs match code
type: Verification
status: Closed
module: "CHKO"
---
### docs/api/checkout-v1.md and docs/payments/stripe.md describe the new behaviour.
> [!check]  Detailed Verification
> - **Test Case:** Read both diffs against the code: amount_too_small shape (minimum_sen, quote), payment_refunded, status stays terminal, refund key, 31 versus 15 minute gap, config name and default, log levels.
> - **Result:** All match, with two exceptions: the 'retried on Stripe's next webhook attempt' claim is false (SF-P4-CHKO-126), and 'the app shows message' is false (SF-P4-CHKO-127).
> - **Conclusion:** Accurate apart from those two lines.
