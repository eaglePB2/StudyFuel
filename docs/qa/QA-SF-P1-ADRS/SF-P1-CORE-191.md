---
issue_id: "SF-P1-CORE-191"
name: "Unmarked inference in 0003"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# 0003 states that a wrong role never needs a second build, with no source and no Inference mark.

## Summary

### Description

docs/decisions/0003-one-role-based-flutter-app.md:28 ends with "so a wrong role never needs a second build". It is a plausible reading of the router, not a recorded claim.

### Expected behavior

* The statement is marked "Inference:" or cited.

### Actual behavior

* 0003:28 final clause is the author's reasoning.

### Potential Impact

* Low: a reader may take the sentence as sourced.

### Suggested Action Items

- [ ] `Docs`: Mark or cite the statement.

## Detail

**Issue classification:** Wording and sourcing.

**Root cause:** 0003:28 final clause is the author's reasoning.

**Evidence:**

- docs/decisions/0003-one-role-based-flutter-app.md:28; app/lib/core/router/redirect.dart:34-43 shows role routing only.

**Not checked:** None

## History
