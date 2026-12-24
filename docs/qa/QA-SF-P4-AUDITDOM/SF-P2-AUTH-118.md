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

**Re-audit 2026-12-24 (aa0c9c3):** Closed. RegisterTest.php:98-103 now also feeds `no-at-sign` and `aina@` (domain `''`) against config `['']`. Reasoned from RegisterRequest.php:42-46: both inputs give `$domain = ''`; without `$a !== ''` the check `$domain === $a` is true and the rule passes, so the `toBeFalse()` fails; with the guard it stays false. Lead's run agrees (guard removed: 1 failed, 36 passed; restored: 37 passed, 119 assertions). `git diff 41d9586..HEAD -- backend/app` is empty, so the source is unchanged.

**Closed 2026-12-24:** Test added by code-worker, no decision needed. Pull request: None yet, commit aa0c9c3. Checked by: reading the code path and the lead's pass/fail runs; I did not run Pest. Not tested: Pest by me (no Docker or database run allowed).
