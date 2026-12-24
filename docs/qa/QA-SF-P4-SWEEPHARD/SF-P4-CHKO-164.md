---
issue_id: "SF-P4-CHKO-164"
name: "Admin refund ignores alreadyRefunded"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# The admin refund path does not use the new `alreadyRefunded` flag, so an admin cannot clear a charge that staff already refunded by hand.

## Summary

### Description

`RefundResult::alreadyRefunded` is set by StripeGateway.php:103 but only `OrderCapture::refundIfPaid` reads it. `Services/Admin/Refunds.php:47-50` treats `! ok` as a failure and shows "Try again later". For a paid order whose charge was refunded in the Stripe dashboard the message is wrong and no retry can succeed.

### Expected behavior

* The admin sees that Stripe already refunded the payment and the order is marked refunded (or told what to do).

### Actual behavior

* Admin gets "The payment provider could not refund this order. Nothing was changed. Try again later." on every attempt.

### Potential Impact

* Not a regression: the same message appeared before this change. The new flag makes the fix cheap.

### Suggested Action Items

- [ ] `Backend`: In Refunds::refund, branch on `$result->alreadyRefunded` (decide with the PO whether to complete the refund with a null refund id and an audit entry, or show a specific message).

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Missed opportunity, edge case.

**Root cause:** The flag was added for the sweep only.

**Evidence:**

* Services/Admin/Refunds.php:47-50 read; no test of this branch.

**Not checked:** No admin refund run against Stripe; no PO decision recorded on completing the refund without a refund id.

## History

- 2026-12-24: Fixed. Refunds::refund treats `alreadyRefunded` like the sweep: order and payment recorded as refunded (no refund id), audited with `already_refunded_at_provider`, admin told. Tested in OrdersScreenTest.
