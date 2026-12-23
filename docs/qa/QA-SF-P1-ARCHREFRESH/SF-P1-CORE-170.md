---
issue_id: "SF-P1-CORE-170"
name: "CHKO-153 format and id are sound"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# New item SF-P4-CHKO-153 uses an unused id, matches the sibling layout, and its cited line is right.

**Test case:** grep for `CHKO-153` and `CORE-16[7-9]` before writing; compare headings with 147; read the seeder and test.

**Result:** 153 appears only in its own file and the ISSUE draft. Headings, details block and History match 147. `PartnerSalesDemoSeeder.php:55` does use `mt_rand` for the hour. The draft lists 153 in title, table, checklist and references. No test or seeder was changed.

**Conclusion:** Format and facts hold, with one wrong inference (SF-P1-CORE-168).
