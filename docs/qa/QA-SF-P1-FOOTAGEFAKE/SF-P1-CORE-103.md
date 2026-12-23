---
issue_id: "SF-P1-CORE-103"
name: "Stale fake PayPal wording in tests"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Comments and test fixtures still say "fake PayPal" or "Approve", and the page test asserts a loose "Pay".

## Summary

### Description

The footage no longer shows these words, but a reader of the code still meets the old wording: `app/integration_test/checkout_flow_test.dart:70` ("Pay with PayPal (fake driver), approve on its page"), `backend/tests/Feature/Orders/PickupTokenTest.php:9` ("approved on the fake PayPal page"), `app/test/support/checkout_fixtures.dart:200,227` and several widget tests (`Fake PayPal` stand-in text, never on a recorded screen). The PHP test `PaymentsInfrastructureTest.php:22` uses `assertSee('Pay')`, which any text containing "Pay" would satisfy; the exact `?action=approve` href assertion on the next line is what really pins the link.

### Expected behavior

* Comments and fixtures use "demo card page" and "Pay", or stay on purpose (internal names).

### Actual behavior

* Mixed wording.

### Suggested Action Items

- [ ] `Decision`: update the two comments; leave unit-test fixtures (internal, not recorded).
- [ ] Optionally assert `>Pay</a>` in the PHP test.

## Detail

**Issue classification:** Wishlist, Low. Naming only.

**Root cause:** reword was limited to what appears on screen.

**Evidence:** Grep for `fake PayPal` outside docs/qa. None as a screenshot.

**Not checked:** None.

## History

- 2026-12-23: Resolved in QA-SF-P1-READMEDOCS (PASS, see docs/qa/QA-SF-P1-READMEDOCS/QA-SF-P1-READMEDOCS-P00-Report.md).
