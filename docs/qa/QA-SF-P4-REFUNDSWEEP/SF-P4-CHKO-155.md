---
issue_id: "SF-P4-CHKO-155"
name: "Race and idempotency tests prove little"
type: "Wishlist"
status: "Closed"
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

Closed 2026-12-24 by QA-SF-P4-SWEEPHARD. `SweepLatePaymentsTest` now asserts the `Idempotency-Key: refund-{code}` header sent to `/v1/refunds`, covers a full batch of 100 stuck orders plus one late payment, covers an empty `STRIPE_SECRET` (every order counted as an error, exit 1, no Stripe call), and the sequential test is renamed honestly. A real stale-id test selects an order, lets it be refunded (or admin-refunded) through the models, then calls `refundIfPaid`: no Stripe call. A true multi-process race is not reproduced: Pest runs in one process and a transaction per test, so a second connection cannot see the test's rows; the lock itself is Postgres `FOR UPDATE`, not code of ours.
