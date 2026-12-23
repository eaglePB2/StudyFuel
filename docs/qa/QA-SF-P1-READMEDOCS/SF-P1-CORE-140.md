---
issue_id: "SF-P1-CORE-140"
name: "Playwright count is 36, runs are 38"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# README.md and docs/case-study.md say the admin Playwright suite has "36 tests", but `playwright test` runs 38.

## Summary

### Description

README.md:47 and docs/case-study.md:66 state "6 spec files, 36 tests in e2e/admin". 36 is the number of `test(` call sites. Two of them (`e2e/admin/af-p1-brand.spec.ts:185` and `:228`) sit inside `for (const mode of MODES)` with `MODES = ['light', 'dark']` (`:37`), so Playwright reports 38 tests.

### Expected behavior

* The documented count equals what `npx playwright test --list` in `e2e/admin` prints (38), or the text says "36 test definitions".

### Actual behavior

* A reader who runs the suite sees 38 and the README says 36.

### Potential Impact

* A showcase number that does not reproduce. Low harm, but it is the one count the README says was recounted.

### Suggested Action Items

- [ ] `Docs`: change 36 to 38 in README.md:47 and docs/case-study.md:66 (and keep "counted" honest), or reword to "36 test definitions".

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-140](SF-P1-CORE-140.md)
- Found in: audit 2026-12-23, by counting `test(` calls and reading the two loops.
- Related: None

## Detail

**Issue classification:** Bug, Medium. Documentation states a wrong number.

**Root cause:** The count was taken from `test(` call sites; two definitions are parameterised over light and dark mode and run twice.

**Evidence:**

- `grep -cE "^\s*test\(" e2e/admin/*.spec.ts` gives 5, 5, 6, 6, 10, 4 = 36 call sites (the 7th `test\(` hit in af-p2-catalogue.spec.ts:144 is a regex `.test(`, not a test).
- `e2e/admin/af-p1-brand.spec.ts:184-185` and `:227-228`: `for (const mode of MODES) { test(...) }` with two modes, so 5 definitions give 7 tests. Total 36 - 5 + 7 = 38.
- Not run: `e2e/admin` has no `node_modules` in this worktree, so `--list` could not be executed; the figure comes from reading the loops.

**Not checked:** A real `playwright test --list` (dependencies not installed).

## History

**Re-audit 2026-12-23 (c3083ed + uncommitted edits):** Closed. README.md:47 and docs/case-study.md:66 now say "38 tests" in 6 spec files and define the count as Playwright's own, including the light/dark loop. I ran `playwright test --list` in `e2e/admin` (Playwright from `e2e/demo/node_modules`, stub for the uninstalled `@axe-core/playwright`, listing only): "Total: 38 tests in 6 files".

**Closed 2026-12-23:** Fixed by the builder by editing the two documents; no decision needed. Pull request None, commit None (uncommitted). Checked by: independent `--list` run (38 in 6 files) and reading both lines. Not tested: tests were listed, not run.
