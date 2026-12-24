---
issue_id: "SF-P1-CORE-191"
name: "Unmarked inference in 0003"
type: "Wishlist"
status: "Closed"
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

**Re-audit 2026-12-24 (0e30f27 plus uncommitted working tree):** Closed. 0003:28 no longer contains 'a wrong role never needs a second build'; it now says screens depend on the role of the signed-in account, cited to app/README.md:3.

**Closed 2026-12-24:** Fixed by code-worker in docs/decisions, no pull request or commit yet; accepted by qa-reviewer re-audit. Checked by: read the diff against each source and ran `node tools/docs/check-citations.mjs` (OK, 202 citations in 43 files). Not tested: None
