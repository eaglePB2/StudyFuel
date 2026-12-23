---
issue_id: "SF-P1-CORE-124"
name: "Line-number citations will rot"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The README and the order-state diagram cite about 70 exact `file:line` positions with no check, and eight are already wrong (see SF-P1-CORE-121).

## Summary

### Description

Exact line numbers in "Derived from" notes go stale with the next edit to any cited file. The repo has no test or script that fails when a citation moves.

### Expected behavior

* Citations name a class and method, or a small script checks that each `path:line` is in range.

### Actual behavior

* Plain numbers; one 06 citation list alone has 10.

### Potential Impact

* The architecture pack loses its "checked against code" value within weeks.

### Suggested Action Items

- [ ] `Docs`: prefer `Class::method` over line numbers.
- [ ] `Decision`: add a small CI or pre-commit script (the one used in this audit is about 30 lines) that resolves every citation.

### Screenshots

None.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Hand-written provenance.

**Evidence:**

- Citation script run 2026-12-23: 8 of about 70 over end of file, 3 more mismatched.

**Not checked:** None.

## History

- 2026-12-23: Closed. Citations in docs/architecture/README.md now use Class::method; tools/docs/check-citations.mjs checks them (run from repo root).
