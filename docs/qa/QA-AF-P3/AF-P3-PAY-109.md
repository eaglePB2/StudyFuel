---
issue_id: "AF-P3-PAY-109"
name: Migration, capture id and student mail
type: Verification
status: Closed
module: "PAY"
---
### Refund columns, status checks, capture_id backfill and the OrderRefunded notification.
> [!check]  Detailed Verification
> - **Test Case:** RefundSchemaTest (checks accept refunded, reject unknown, token rule kept, backfill for PayPal payload and fake payments, demo command) and RefundTest mail tests.
> - **Result:** Capture now stores capture_id (OrderController.php:132). The mail is queued afterCommit, goes to a deactivated student too, has subject, shop, amount, reason, the two sentences, and no admin name or email.
> - **Conclusion:** Spec met.
