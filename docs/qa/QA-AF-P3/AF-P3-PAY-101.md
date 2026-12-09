---
issue_id: "AF-P3-PAY-101"
name: Refund service is safe and single-shot
type: Verification
status: Closed
module: "PAY"
---
### Refunds::refund locks the order, refuses what is not refundable, calls the gateway under the lock and writes only after success.
> [!check]  Detailed Verification
> - **Test Case:** Read of app/Services/Admin/Refunds.php; tests/Feature/Orders/RefundTest.php (each chain status refunds; pending_payment, failed, expired, cancelled, refunded refused; second refund refused; reason 5 to 300 after trim; gateway failure leaves status, payment, stock, audit and mail unchanged; audit entry fields; mail not sent on a bad reason).
> - **Result:** Order row is read with lockForUpdate (Refunds.php:37); a second admin waits, then sees refunded and is refused, so a double refund is impossible. The failure path throws before any write (Refunds.php:46-48). 237 tests passed in the targeted run.
> - **Conclusion:** Spec steps 1 to 5 met.
