---
issue_id: "SF-P4-CHKO-109"
name: Payment state machine
type: Verification
status: Closed
module: "CHKO"
---
### Double capture, Back during capture, close and Back cancel, and expiry reopening behave correctly.
> [!check]  Detailed Verification
> - **Test Case:** payment_flow_test.dart: a second return_url while capturing sends one capture (count == 1) because _capture sets PaymentCapturing synchronously; Back during 'Confirming payment' is blocked (handlePopRoute leaves the screen on /checkout/pay, then success shows); the close button and system Back on the PayPal page cancel; a failing cancel still returns to checkout; retry reopens the page only before expires_at. Reviewed payment_notifier.dart:47-123.
> - **Result:** Pass.
> - **Conclusion:** No double capture, no dismissable capture, cancel is best effort. The one hole is in the creating phase, tracked in SF-P4-CHKO-101.
