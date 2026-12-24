---
issue_id: "SF-P1-CORE-194"
name: "Mechanical checks pass"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The mechanical checks on the seven records and the index pass.

**Test case:** Ran `node tools/docs/check-citations.mjs`; resolved every relative link in docs/decisions/*.md; ran `git show -s` on all 14 commit hashes; `git status` for scope.

**Result:** 202 citations in 43 files OK. No broken relative link. All 14 hashes exist and the dates match (382b66f, f0c7e4f, 552ddf8 on 2026-11-28; 1a328b2 12-03; c4537bb 12-04; 5fe1f28, ed9822b, a9f30c7 12-13; b28cc4e, 1b5bc37 12-16; b2c7c80 12-17; ac27698 12-23; 75a81e1, 34220c1 12-24). Changes are only README.md (one line, 101) and docs/decisions/; nothing else is modified.

**Conclusion:** Dates, hashes, links and scope are correct. Link correctness is not proof of support (see SF-P1-CORE-186).
