---
issue_id: "SF-P1-CORE-193"
name: "Unsourced timing claim in 0007"
type: "Wishlist"
status: "Closed"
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

**Re-audit 2026-12-24 (0e30f27 plus uncommitted working tree):** Closed. 0007:32 now starts with 'Inference:' and keeps the statement that the sources state no service level.

**Closed 2026-12-24:** Fixed by code-worker in docs/decisions, no pull request or commit yet; accepted by qa-reviewer re-audit. Checked by: read the diff against each source and ran `node tools/docs/check-citations.mjs` (OK, 202 citations in 43 files). Not tested: None
