Title: [SF-P1-CORE-141] Case study: "no automated tests" in 2023-24 is wrong

Medium · CORE

### Description

docs/case-study.md:32 and :69 say the 2023-24 version had no automated tests. The old Laravel project has 25 generated test methods (Breeze auth tests, ExampleTest) and both old Flutter apps have the default widget test.

### Expected behavior

* The text says manual tables only, apart from framework-generated stubs.

### Actual behavior

* The text says there were none.

### Steps to Reproduce

1. `ls legacy/studyfuel-laravel/tests/Feature/Auth` (or check out tag `archive/adminfuel-final`).
2. Compare with docs/case-study.md:32.

### Environment

- OS: Not recorded
- App Version: worktree claude/wonderful-spence-d0b562, uncommitted on fc358dd; local
- Browser: Not applicable

### Potential Impact

* A claim a reviewer can disprove in one command.

### Suggested Action Items

- [ ] `Docs`: reword :32 and :69; "performance or security tests: none recorded in the report" stays valid.

### Screenshots

None, text only.

### References

- Report items: [SF-P1-CORE-141](SF-P1-CORE-141.md)
- Found in: audit 2026-12-23, by checking 2023-24 statements against the read-only legacy checkout.
- Related: [QA-SF-P1-READMEDOCS-P00-Report](QA-SF-P1-READMEDOCS-P00-Report.md)
- Fixed in: not yet
