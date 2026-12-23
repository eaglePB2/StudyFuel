---
issue_id: "SF-P1-CORE-161"
name: "Counts, dates and links true"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Counts, dates and links true.

**Test case:** Checked 142 to 145 in README.md, docs/case-study.md and ADR 0001.

**Result:** `ls -d docs/qa/QA-*/` = 49 before this report folder, so 50 with it (README.md:56, case-study.md:67 say 50, counted 2026-12-23). The ITSTACK report exists at docs/qa/QA-SF-P1-ITSTACK/QA-SF-P1-ITSTACK-P00-Report.md, dated 2026-12-23, and states 22/22 as the builder's log; 11 `*_test.dart` files in app/integration_test. SF-P1-CORE-084 has status "Closed". The ADR now names the Dockerfile `FROM`, `HEALTHCHECK` and `CMD` instructions, all present (Dockerfile:1, :21, :24). Footage caption: five stalls, about 700 orders, about 40 ratings match the seeder; the 28-day range is imprecise (SF-P1-CORE-155).

**Conclusion:** Pass.
