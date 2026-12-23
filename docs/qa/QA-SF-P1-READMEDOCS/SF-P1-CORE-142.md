---
issue_id: "SF-P1-CORE-142"
name: "Hard-coded QA folder count and wording"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The README and case study hard-code "47 report folders" and say every report "ends in" a verdict.

## Summary

### Description

README.md:56 and docs/case-study.md:67 state 47 QA folders. That is true today (`ls -d docs/qa/QA-*` gives 47), but this audit adds a 48th and parallel sessions add more. README.md:56 also says each report "ends in a PASS or FAIL verdict"; the template puts the verdict at the top, and 13 older reports carry it only in a prose line.

### Expected behavior

* A dated count ("47 on 2026-12-23") or no count, and "opens with a verdict".

### Actual behavior

* An undated number that is already stale once this report is merged.

### Suggested Action Items

- [ ] `Docs`: add the date or drop the number; reword "ends in".

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-142](SF-P1-CORE-142.md)
- Found in: audit 2026-12-23, by reading the changed docs against the repo.
- Related: None

## Detail

**Issue classification:** Wishlist, Low. Wording that will drift.

**Root cause:** Numbers typed by hand.

**Evidence:**

- `ls -d docs/qa/QA-*/ | wc -l` = 47 before this report folder was created.
- `docs/qa/QA-SF-P1-ITSTACK/QA-SF-P1-ITSTACK-P00-Report.md:14` shows "Verdict" at the top.

**Not checked:** None

## History

- 2026-12-23: Closed. README and case study give the QA folder count with its date (2026-12-23) and say the verdict is stated in the summary near the top.
