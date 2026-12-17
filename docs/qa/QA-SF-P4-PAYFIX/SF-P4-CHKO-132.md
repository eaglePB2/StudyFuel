---
issue_id: "SF-P4-CHKO-132"
name: Automatic refund path is sound
type: Verification
status: Closed
module: "CHKO"
---
### OrderCapture::refundIfPaid refunds a paid Stripe session of a dead order exactly once.
> [!check]  Detailed Verification
> - **Test Case:** Read OrderCapture.php:64-66,115-150 against StripeGatewayTest 'paid but no longer payable' (cancelled, expired, replaced, slot gone, stock out, hidden, race both orders, refund fail, 503, never refund paid/admin-refunded) and CaptureOrderTest (PayPal/fake, paysBeforeCapture false, zero capture and refund calls). Test results: run by the task session (71 targeted passed), not by QA.
> - **Result:** Order row locked with lockForUpdate; second caller sees payment refunded and answers payment_refunded; refund idempotency key refund-{code} (StripeGateway.php:92); paid and admin-refunded orders return false first (line 120); an unpaid session saves payload only, no refund; gateway throw rolls back and gives 502 (student) or 503 (webhook); failed refund keeps payment captured with capture_id and logs an error with no secret (code in message is the refund error text only), so the next call refunds; dead order with stored capture_id is not expired or cancelled by Order::isCaptured rules and never counted in PickupSlots::occupying (status filter). No deadlock: order-only lock. Order status is deliberately not Refunded (docblock reasons hold). Known limit unchanged: paid in time, webhook after minute 15.
> - **Conclusion:** Correct for the success, idempotency and no-money paths; the failed-refund retry is broken at the webhook (SF-P4-CHKO-126).
