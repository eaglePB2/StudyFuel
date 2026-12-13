---
issue_id: "QA-SF-P4-SWEEP2-P03"
name: Idle payment route leaves
type: Verification
status: Closed
module: "CHKO"
---
### Opening /checkout/pay with no payment under way goes to checkout, not a blank page.
> [!check]  Detailed Verification
> - **Test Case:** SF-P4-CHKO-107. payment_screen.dart:20-33 reads paymentProvider in initState and, if PaymentIdle, schedules context.go(Routes.checkout) after the first frame (mounted guarded). The legitimate path is unaffected: checkout_pay_bar.dart:26-28 pushes /checkout/pay only when state is PaymentAwaitingApproval. The existing idle listener and the post-success exemption are unchanged. payment_idle_test.dart.
> - **Result:** Pass.
> - **Conclusion:** Fixed; design point (c) accepted.
