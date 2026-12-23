---
issue_id: "SF-P1-CORE-141"
name: "No automated tests claim is wrong"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# docs/case-study.md says the 2023-24 version had "no automated tests", but the original code contains generated tests.

## Summary

### Description

docs/case-study.md:32 ("no automated tests") and :69 ("no automated, performance or security tests") state this as a 2023-24 fact. The legacy checkout has `studyfuel-laravel/tests` with 25 `test_` methods (Laravel Breeze auth tests plus `ExampleTest`), and both Flutter apps have the default `test/widget_test.dart`. They are generated stubs, not written for this project, but they exist and are not "no tests".

### Expected behavior

* The case study says what is true: for example "manual scenario tables only; the only automated tests were framework-generated stubs (Laravel Breeze auth tests, Flutter's default widget test)".

### Actual behavior

* An absolute claim that the old repositories contradict. Anyone opening tag `archive/adminfuel-final` can find `tests/`.

### Potential Impact

* A showcase claim that a reviewer can disprove in one command.

### Suggested Action Items

- [ ] `Docs`: reword docs/case-study.md:32 and :69. "Performance or security tests" is not contradicted by anything found (the report has only the three manual tables), keep it if worded as "none recorded in the report".

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-141](SF-P1-CORE-141.md)
- Found in: audit 2026-12-23, by checking each 2023-24 statement against `legacy/` (read-only).
- Related: None

## Detail

**Issue classification:** Bug, Medium. Documentation states a wrong fact about the old project.

**Root cause:** The statement was drawn from the report (which has only manual tables) without checking the old repositories.

**Evidence:**

- `ls legacy/studyfuel-laravel/tests/Feature/Auth` lists AuthenticationTest, EmailVerificationTest, PasswordConfirmationTest, PasswordResetTest, PasswordUpdateTest, RegistrationTest; `grep -rho "public function test_" legacy/studyfuel-laravel/tests | wc -l` gives 25; `composer.json:24` requires `laravel/breeze`.
- `legacy/studyfuel/test/widget_test.dart` and `legacy/merchantfuel/test/widget_test.dart` exist (default counter template).
- Counts of manual cases 12 + 11 + 31 = 54 were verified: the report's `Pass` markers per table are 12, 11 and 31 (converted with Word, copy in scratch).

**Not checked:** Whether the Breeze tests pass or run against the project (not run; legacy is read-only).

## History

**Re-audit 2026-12-23 (c3083ed + uncommitted edits):** Closed. docs/case-study.md:32 and :69 no longer say "no automated tests". They say only the frameworks' default scaffold tests (25 default Laravel test methods, one default `widget_test.dart` per Flutter app) exist, and that the report lists no performance or security tests. Checked against `legacy/` (read-only): 25 `public function test` methods in `studyfuel-laravel/tests` (Breeze-style Auth, Profile, Example files); `widget_test.dart` in both `legacy/studyfuel/test` and `legacy/merchantfuel/test`. No other "no automated" claim about 2023-24 remains in README.md or docs/case-study.md (README.md:23 and case-study.md:8 describe the rebuild).

**Closed 2026-12-23:** Fixed by the builder by rewording the two passages; no decision needed. Pull request None, commit None (uncommitted). Checked by: `grep` of both documents and a count of legacy test files and methods. Not tested: whether the legacy Breeze tests pass.
