---
issue_id: "SF-P4-CHKO-140"
name: "Missing minimum_sen keeps useless retry"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# When amount_too_small arrives without minimum_sen, the app shows Try again, which can only fail.

## Summary

### Description

checkout_repository.dart:125 maps the code to AmountTooSmallException only when minimum_sen is an int. Otherwise it falls to PaymentFailed with retry newOrder (payment_notifier.dart:131-135), the leftover half of SF-P4-CHKO-138.

### Expected behavior

* No retry button for amount_too_small in any form.

### Actual behavior

* Generic copy plus a Try again that repeats the same rejected create.

### Potential Impact

* Only if the API omits minimum_sen (a server bug, contract says it is always sent); low likelihood.

### Suggested Action Items

- [ ] `Backend`: None
- [ ] `Frontend`: In _createOrder treat code amount_too_small without a minimum as retry none, and add a notifier test for it.

### References

- Report items: [SF-P4-CHKO-140](SF-P4-CHKO-140.md)
- Found in: audit 2026-12-22 of the uncommitted amount_too_small change (branch claude/chko-138-payment-errors-ca2adb)
- Related: [SF-P4-CHKO-138](../QA-SF-P4-PAYFIX/SF-P4-CHKO-138.md)

## Detail

**Issue classification:** Edge case, error path

**Root cause:** Fallback branch of _translate was kept for a malformed response; the retry choice is not code-aware.

**Evidence:**

- checkout_repository_test.dart:186-191 proves the fallback exception is a plain 422; no notifier or widget test covers what the screen then shows.

**Not checked:** Not run on a device.

## History
