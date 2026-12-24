---
issue_id: "SF-P1-CORE-193"
name: "Unsourced timing claim in 0007"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# 0007 gives a refund-timing statement ("about one sweep interval plus the time to reach the order") that no source states.

## Summary

### Description

docs/decisions/0007-late-payment-refund-sweep.md:32 derives a timing from the 5-minute schedule. It admits the sources state no service level, but it is not prefixed "Inference:", and orders also wait for `orders:expire` (every minute) to reach a dead status.

### Expected behavior

* The statement is marked "Inference:" or cited.

### Actual behavior

* 0007:32 is unmarked inference.

### Potential Impact

* Low: a reader may take the sentence as sourced.

### Suggested Action Items

- [ ] `Docs`: Mark or cite the statement.

## Detail

**Issue classification:** Wording and sourcing.

**Root cause:** 0007:32 is unmarked inference.

**Evidence:**

- docs/decisions/0007-late-payment-refund-sweep.md:32; backend/routes/console.php:11-12.

**Not checked:** None

## History
