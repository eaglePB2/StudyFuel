---
issue_id: "SF-P4-CHKO-144"
name: "Warning clears at the minimum"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The banner, Back to cart and the Pay lock disappear once quote.totalSen reaches minimumSen, and return if it drops again.

**Test case:** payment_flow_test.dart:690-715 (quote 150 then 250); code checkout_body.dart:38-44 and checkout_pay_bar.dart:43. Total unchanged but cart changed: banner and lock follow the server quote total, so same total keeps the warning, which is correct.

**Result:** Passed.

**Conclusion:** Stale-notice risk for the unchanged-total case is handled; the one remaining stale case is SF-P4-CHKO-139.
