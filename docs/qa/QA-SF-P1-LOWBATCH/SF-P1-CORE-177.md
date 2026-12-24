---
issue_id: "SF-P1-CORE-177"
name: "Closed items leave stale issue drafts"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Six items were closed but the issue drafts and source reports of three rounds still show them as open work.

## Summary

### Description

SF-P1-CORE-165, 167, 168 and 174 are closed, but their issue drafts still carry unticked boxes and their source reports have no re-audit line. The History lines of the closed items name no commit and no decider.

### Expected behavior

* Each issue draft ticks what the batch closed, each source report has a section 6 line, and each closing note names the commit (661b144) and who decided.

### Actual behavior

* `../QA-SF-P1-DOCSWISH/ISSUE-SF-P1-CORE-wishlist.md:26` (165), `../QA-SF-P1-ARCHREFRESH/ISSUE-SF-P1-CORE-wishlist.md:24-25` (167, 168) and `../QA-SF-P1-RECMAIL/ISSUE-SF-P1-CORE-wishlist.md:23` (174) are still `- [ ]`. Only the PAYSCHED draft was updated. The DOCSWISH, ARCHREFRESH and RECMAIL reports' section 6 and counts are unchanged.

### Suggested Action Items

- [x] `Docs`: tick the boxes (or fold them under "Already fixed and re-checked"), add section 6 lines, and add the commit to the six History lines.

### Screenshots

None. Text only.

### References

- Report items: SF-P1-CORE-177
- Found in: audit 2026-12-24, branch claude/low-wishlist-batch-771197 (661b144)

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** The batch edited the item files and the PAYSCHED and DOCSWISH papers but not the other three drafts and reports.

**Evidence:**

- `git diff main...HEAD --stat` lists no change to those three drafts or reports; grep of the checkboxes at the lines above.

**Not checked:** None.

## History

**Re-audit 2026-12-24 (audit-domains-batch, uncommitted at time of writing):** Closed. The DOCSWISH, ARCHREFRESH and RECMAIL drafts are ticked (165, 167, 168, 174), their reports have a section 6 line, and the History of 165, 166, 167, 168 and 174 names fix commit 661b144 and says that no PO decision is recorded (168: the seeder change was PO-approved). Checked by reading `git show --stat 661b144` and each edited file; not tested.
