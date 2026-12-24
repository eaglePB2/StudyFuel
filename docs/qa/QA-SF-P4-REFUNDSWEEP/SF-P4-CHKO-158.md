---
issue_id: "SF-P4-CHKO-158"
name: "CHKO-131 closed by the sweep"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# SF-P4-CHKO-131 is closed: a late payment is refunded with no webhook configured.

**Test case:** `SweepLatePaymentsTest` "refunds a payment made after the order ended, once": webhook secret empty, order expired, session paid, then two sweeps.

**Result:** First run refunds (payment `refunded`, `refund_id` set, order stays `expired`, one `/v1/refunds` call); second run finds nothing. Passed. Docs (docs/payments/stripe.md:36) and the closing note in SF-P4-CHKO-131 match the code.

**Conclusion:** The finding's action item is met; its status change to Closed is correct.
