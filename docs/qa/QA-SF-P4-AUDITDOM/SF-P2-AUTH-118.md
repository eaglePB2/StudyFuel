---
issue_id: "SF-P2-AUTH-118"
name: "Empty-entry guard not pinned by test"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "AUTH"
github_issue: "None"
---
# The new empty-entry guard in the domain matcher is not pinned by its test.

## Summary

### Description

`RegisterTest.php:96-100` ("skips an empty configured entry") checks `aina@x.` and `aina@utm.my` against `['']`. Because the domain is now rtrimmed of dots, neither input can match an empty entry without the `$a !== ''` guard (`RegisterRequest.php:45`). Removing the guard keeps the test green. The only input the guard still matters for is an email with no `@` (domain `''`), which the `email` rule rejects first.

### Expected behavior

* The test fails if the guard is removed.

### Actual behavior

* The test passes either way.

### Potential Impact

* None today (defence in depth). A later refactor could drop the guard unnoticed.

### Suggested Action Items

- [ ] `Tests`: add `universityRulePasses('nodomain')` with `['']` expecting false.

### Screenshots

None: backend only.

### References

- Report items: SF-P2-AUTH-118 (follows SF-P2-AUTH-115).
- Found in: re-audit of 1653656, 2026-12-24, by reading (guard removal reasoned, not run).

## Detail

**Issue classification:** Test gap.

**Root cause:** The trailing-dot rtrim removed the input the test relied on.

**Evidence:**

- RegisterRequest.php:42-46, RegisterTest.php:96-100.

**Not checked:** Running the test with the guard removed (no database run allowed).

## History

None.

- 2026-12-24: Resolved. The empty-entry test now also feeds `no-at-sign` and `aina@` (domain '') against config `['']`. Proof: with the `$a !== ''` guard removed the test fails (1 failed, 36 passed); with the guard restored RegisterTest passes (37 passed, 119 assertions). Source unchanged.
