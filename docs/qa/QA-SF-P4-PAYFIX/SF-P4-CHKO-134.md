---
issue_id: "SF-P4-CHKO-134"
name: Webhook log states what happened
type: Verification
status: Closed
module: "CHKO"
---
### StripeWebhookController::logUnapplied logs refunded, never charged or charged-not-refunded accurately.
> [!check]  Detailed Verification
> - **Test Case:** Read StripeWebhookController.php:68-77 and tests 'refunds a paid session ... logs it as an automatic refund' (info, no warning) and 'does not claim a refund for a session Stripe reports as unpaid' (info, no warning); no secret or key in any message.
> - **Result:** Three outcomes map to info, info, warning; payment_declined of async methods no longer warns.
> - **Conclusion:** Meets CHKO-120 except the admin-refunded wording (SF-P4-CHKO-129) and the missing 503 (SF-P4-CHKO-126).
