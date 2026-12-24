---
issue_id: "SF-P1-CORE-189"
name: "0008 says ten wishlists, source has eleven"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# 0008 states ten wishlist items for the SF-P7 report, but the report's own count and files show eleven.

## Summary

### Description

docs/decisions/0008-fifteen-minute-pickup-slots.md:31 says "ten wishlist items". The report prose says ten, but its frontmatter says `wishlists: 11` and the folder holds eleven Wishlist items (SF-P7-SLOT-001 to 010 plus AF-P5-SLOT-001).

### Expected behavior

* Every claim in the record is backed by its cited source, or is marked "Inference:".

### Actual behavior

* 0008:31 repeats a number that disagrees with the report's frontmatter and item files.

### Potential Impact

* Readers take an unsupported or wrong statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Say eleven (SF-P7 ten, AF-P5 one) or quote the report's wording with the discrepancy noted.

## Detail

**Issue classification:** Factual accuracy (decision record).

**Root cause:** 0008:31 repeats a number that disagrees with the report's frontmatter and item files.

**Evidence:**

- docs/qa/QA-SF-P7-SLOT/SF-P7-SLOT-00-Report.md frontmatter `wishlists: 11`; item files by `type:` give 11 Wishlist, 6 Verification.

**Not checked:** None

## History
