---
issue_id: "SF-P1-CORE-192"
name: "First-person source wording in 0005"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# 0005 says "the docs I checked", which cites no source and does not read as a record.

## Summary

### Description

docs/decisions/0005-server-side-payments-behind-gateway.md:29 uses first person for a negative finding (why Stripe was added is not written down). The statement is better as "No source records why Stripe was added".

### Expected behavior

* The statement is marked "Inference:" or cited.

### Actual behavior

* 0005:29 first-person phrasing.

### Potential Impact

* Low: a reader may take the sentence as sourced.

### Suggested Action Items

- [ ] `Docs`: Mark or cite the statement.

## Detail

**Issue classification:** Wording and sourcing.

**Root cause:** 0005:29 first-person phrasing.

**Evidence:**

- docs/decisions/0005-server-side-payments-behind-gateway.md:29.

**Not checked:** None

## History

**Re-audit 2026-12-24 (0e30f27 plus uncommitted working tree):** Closed. 0005:29 now reads 'not written in the commit message or the docs' with no first person.

**Closed 2026-12-24:** Fixed by code-worker in docs/decisions, no pull request or commit yet; accepted by qa-reviewer re-audit. Checked by: read the diff against each source and ran `node tools/docs/check-citations.mjs` (OK, 202 citations in 43 files). Not tested: None
