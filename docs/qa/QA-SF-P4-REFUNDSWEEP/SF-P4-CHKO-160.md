---
issue_id: "SF-P4-CHKO-160"
name: "One lock-guarded refund path"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# Sweep, capture call and webhook share one lock-guarded refund path.

**Test case:** Read `OrderCapture::refundIfPaid` (OrderCapture.php:116-153) against `capture()`, `Order::expireIfDue`, `orders:expire`, checkout replace and cancel; ran "does not refund twice when the capture call or the webhook path got there first".

**Result:** The method locks the order row, returns false for paid or admin-refunded orders, returns true for an already refunded payment, and refunds with key `refund-{code}`. No other path moves a dead order back to a live status, and `uncaptured()` keeps charged orders out of expiry and cancel, so the sweep cannot refund an order that is being fulfilled. The gateway call inside the transaction holds only that order's lock, as the webhook already does. Making the method public adds no second refund path.

**Conclusion:** No race that refunds twice or refunds a paid order found. The tests are weak evidence for it (SF-P4-CHKO-155).
