---
issue_id: "SF-P1-CORE-167"
name: "PAYSCHED report lacks 153, 146 closure"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The PAYSCHED report still says two wishlist items and has no row for SF-P4-CHKO-153, and the closing of SF-P4-CHKO-146 is not in TPL-04 form.

## Summary

### Description

`SF-P4-PAYSCHED-00-Report.md` has `wishlists: 2` (line 7) and lists only 146 and 147 (lines 24-25); the new item 153 is missing and the verdict text says "Two Low wishlist items". Section 6 says "None" although 146 is now Closed. The History entry in 146 is a bare bullet, not a TPL-04 entry with the closing note (decision and who, commit, how checked, not tested).

### Expected behavior

* Report counts and tables match the item files; the closure follows TPL-04.

### Actual behavior

* Report: 2 wishlists, no 153 row. `SF-P4-PAYSCHED-00-_Overview.base` filters by file name, so it already shows 153 and needs no change.
* 146 History (line 40) has no commit, no checker, no "Not tested".

### Suggested Action Items

- [x] `Docs`: qa-reviewer re-audit of PAYSCHED adds the 153 row, sets wishlists to 3, adds a section 6 line, and writes the TPL-04 closing note in 146 once the commit exists.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low. Not edited here: the brief says not to touch the PAYSCHED report.

**Root cause:** Items were edited without a re-audit pass.

**Evidence:**

- `docs/qa/QA-SF-P4-PAYSCHED/SF-P4-PAYSCHED-00-Report.md:7,24-25,46`; `SF-P4-CHKO-146.md:40`; `git diff main...HEAD --stat` shows the report and base unchanged.

**Not checked:** None

## History

- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). `SF-P4-PAYSCHED-00-Report.md` now has `wishlists: 3`, the row for SF-P4-CHKO-153, a verdict sentence naming three items and a section 6 entry; the SF-P4-CHKO-146 History has the TPL-04 closing note (decision, commit 7035c0b, how checked, not tested). The decider of 146 is not named in the sources, so the note says so instead of guessing. Fix commit 661b144 (branch claude/low-wishlist-batch-771197); no PO decision is recorded for this item, QA verified the fix in QA-SF-P1-LOWBATCH on 2026-12-24.
