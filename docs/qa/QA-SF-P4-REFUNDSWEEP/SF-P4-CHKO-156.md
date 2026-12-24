---
issue_id: "SF-P4-CHKO-156"
name: "Failed refund reported as zero errors"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# A failed refund prints "0 error(s)" and the command exits 0.

## Summary

### Description

`refundIfPaid` returns false when Stripe refuses the refund (OrderCapture.php:138-142). The sweep counts only thrown exceptions as errors (SweepLatePayments.php:49-51), so money still held for a student is reported as "0 error(s)".

### Expected behavior

* The summary line counts failed refunds.
* The exit code is non-zero when every order failed, so monitoring can alert.

### Actual behavior

* The test enshrines it: "refunded 0, 0 error(s)" after a refund failure (SweepLatePaymentsTest.php:107).
* A fully unreachable Stripe also exits 0.

### Potential Impact

* An operator reading the schedule output cannot tell that students are still charged.

### Suggested Action Items

- [ ] `Backend`: Count `false` results that are not "nothing paid" separately, or return a result enum from `refundIfPaid`.
- [ ] `Backend`: Return `self::FAILURE` when errors occurred and nothing was refunded.

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Observability.

**Root cause:** `bool` return cannot tell "not paid" from "refund refused".

**Evidence:**

- SweepLatePaymentsTest.php:107 passes with the misleading text.

**Not checked:** None.

## History

Closed 2026-12-24 by QA-SF-P4-SWEEPHARD. `refundIfPaid` returns `App\Enums\RefundOutcome` (Refunded, NothingToRefund, Refused) instead of a bool. The sweep counts `Refused` and thrown errors in the summary and returns exit code 1 when any occurred: money still held for a student is a failure a monitor must see. `schedule:run` reports the exit code as a failed task but still runs other events and the next sweep; the overlap lock is released (SF-P4-CHKO-163).
