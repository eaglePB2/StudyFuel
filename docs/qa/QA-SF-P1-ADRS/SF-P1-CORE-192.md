---
issue_id: "SF-P1-CORE-192"
name: "First-person source wording in 0005"
type: "Wishlist"
status: "Open"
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
