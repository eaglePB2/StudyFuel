---
issue_id: "SF-P4-CHKO-155"
name: "Race and idempotency tests prove little"
type: "Wishlist"
status: "Open"
severity: "Medium"
module: "CHKO"
github_issue: "None"
---
# The race and idempotency tests do not prove the claims the code and docs make.

## Summary

### Description

The test named "refunds only once when the order is refunded between the sweep selecting it and locking it" calls `refundIfPaid` twice one after the other (SweepLatePaymentsTest.php:141-150). That checks the status re-check, not a race, and not the sweep. The idempotency key `refund-{code}` is claimed in docs but never asserted.

### Expected behavior

* The tests fail if the lock, the status re-check or the idempotency key is removed.
* The batch limit and the empty `STRIPE_SECRET` case are covered.

### Actual behavior

* Removing `lockForUpdate` from `refundIfPaid` still passes every test (single process).
* No assertion on the `Idempotency-Key` header of `/v1/refunds`; no test with more than 100 orders; no test with an empty secret.

### Potential Impact

* A later refactor of the money path can break the once-only guarantee unnoticed.

### Suggested Action Items

- [ ] `Backend`: Assert the idempotency key header on the refund request (StripeHttpFake).
- [ ] `Backend`: Make the "between select and lock" test real: select ids, change the order (refund it) through the model, then run the sweep body for the stale ids.
- [ ] `Backend`: Add tests for batch size 100 and for an empty `STRIPE_SECRET`.

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Test quality.

**Root cause:** The fake HTTP layer is single-threaded, so true concurrency cannot be reproduced; the tests were named for the concurrency instead of the mechanism.

**Evidence:**

- `SweepLatePaymentsTest` run by QA: 10 passed. Read of the test file shows no header assertion and no limit test.

**Not checked:** Mutation run (removing the lock) was not executed.

## History

None.
