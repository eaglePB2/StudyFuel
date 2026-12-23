Title: [SF-P1-CORE-140] README and case study say 36 Playwright tests; 38 run

Medium · CORE

### Description

README.md:47 and docs/case-study.md:66 say the admin Playwright suite has 36 tests. 36 is the number of `test(` call sites; two are inside a light/dark loop (af-p1-brand.spec.ts:185, :228), so `playwright test` reports 38.

### Expected behavior

* The documented count equals the `playwright test --list` count (38).

### Actual behavior

* The docs say 36.

### Steps to Reproduce

1. In `e2e/admin`: `npm install` then `npx playwright test --list`.
2. Compare with README.md:47.

### Environment

- OS: Not recorded
- App Version: worktree claude/wonderful-spence-d0b562, uncommitted on fc358dd; local
- Browser: Not applicable

### Potential Impact

* A showcase number that does not reproduce.

### Suggested Action Items

- [ ] `Docs`: change 36 to 38 in both files, or say "36 test definitions".

### Screenshots

None, text only.

### References

- Report items: [SF-P1-CORE-140](SF-P1-CORE-140.md)
- Found in: audit 2026-12-23 of the README/case-study change, by counting call sites and reading the loops.
- Related: [QA-SF-P1-READMEDOCS-P00-Report](QA-SF-P1-READMEDOCS-P00-Report.md)
- Fixed in: not yet
