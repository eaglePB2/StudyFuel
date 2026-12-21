---
issue_id: "SF-P4-CHKO-145"
name: "payment_refunded has no retry"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# Capture answering payment_refunded shows the refund copy, no Try again, no second create or capture, and Back to checkout keeps the cart.

**Test case:** payment_flow_test.dart:626-660.

**Result:** Passed; capture called once, create once, cart not empty.

**Conclusion:** Closes the test gap of SF-P4-CHKO-138 for payment_refunded.
