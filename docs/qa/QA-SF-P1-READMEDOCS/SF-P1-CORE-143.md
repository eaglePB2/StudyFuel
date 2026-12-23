---
issue_id: "SF-P1-CORE-143"
name: "Integration run date stated as unknown"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# README.md:46 says the integration run date is "not given in the repo", but the ITSTACK report records it.

## Summary

### Description

docs/qa/QA-SF-P1-ITSTACK/QA-SF-P1-ITSTACK-P00-Report.md is dated 2026-12-23 and states "22/22 over two passes" (the builder's evidence, not rerun by QA). README.md:46 says "recorded run (date not given in the repo)".

### Expected behavior

* The row says "2026-12-23, builder's log, see QA-SF-P1-ITSTACK" and links the report.

### Actual behavior

* The date is described as missing although a dated report exists.

### Suggested Action Items

- [ ] `Docs`: put the date and a link in README.md:46.

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-143](SF-P1-CORE-143.md)
- Found in: audit 2026-12-23, by reading the changed docs against the repo.
- Related: None

## Detail

**Issue classification:** Wishlist, Low. A cited source exists but is not cited.

**Root cause:** The row was written without opening the ITSTACK report.

**Evidence:**

- ITSTACK report frontmatter `date: "2026-12-23"`; section 5 "Not checked": the 22/22 result is the builder's log.

**Not checked:** None

## History

- 2026-12-23: Closed. README integration row now cites the ITSTACK report and its date 2026-12-23.
