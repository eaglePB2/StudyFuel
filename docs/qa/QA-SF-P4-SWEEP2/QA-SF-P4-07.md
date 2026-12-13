---
issue_id: "QA-SF-P4-07"
name: PENDING stays declined, not failed
type: Verification
status: Closed
module: "CHKO"
---
### PayPal PENDING capture and missing capture block.
> [!check]  Detailed Verification
> - **Test Case:** Read PayPalGateway.php:57-125 and OrderController.php:140-147; PayPalGatewayTest PENDING and missing-details cases.
> - **Result:** Pass. PENDING gives captured=false, so the API answers 422 payment_declined; the order is never set Failed, stays pending_payment, payload saved, and a retry can finish it once PayPal reports COMPLETED (ORDER_ALREADY_CAPTURED then lookup). A PENDING-then-settled payment is NOT recorded as captured and the order may expire while money settles: this half of SF-P4-CHKO-001 stays open (needs PaymentStatus::Pending plus reconcile, sandbox down). Missing-captures half: Prefer: return=representation is sent (:60-62), COMPLETED without capture details triggers a GET lookup else PaymentGatewayException 502, never declined (:108-117).
> - **Conclusion:** Partly fixed; deferred by decision.
