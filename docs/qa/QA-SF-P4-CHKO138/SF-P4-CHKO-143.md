---
issue_id: "SF-P4-CHKO-143"
name: "Notice, Pay off, cart link"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# Below the minimum the banner shows the server amount, Pay is disabled, no Try again, and Back to cart goes to the cart.

**Test case:** payment_flow_test.dart:662-688 (total RM 1.50, minimum 200); code at payment_notifier.dart:111-118, checkout_body.dart:58-69, checkout_pay_bar.dart:42-43,65.

**Result:** Passed; create is called once, banner reads 'below the minimum of RM 2.00', Pay onPressed is null.

**Conclusion:** Paying again cannot be attempted, and the student has a way to fix the cart.
