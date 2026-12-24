---
issue_id: "SF-P4-CHKO-177"
name: "Admin alreadyRefunded branch correct"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The admin refund records an already-refunded charge and the notice tells the truth.

**Test case:** Read Refunds.php:45-75 and ViewOrder.php:31-40; OrdersScreenTest.php:192-207.

**Result:** Only a result with alreadyRefunded (Stripe code charge_already_refunded) skips the failure. Order, payment, restock, audit flag and student mail follow the normal path; refund_id is null. Every successful gateway (Stripe, PayPal, Fake) returns a non-null refund id, so the notice 'already refunded' appears only for this branch.

**Conclusion:** Correct.
