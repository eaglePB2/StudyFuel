---
issue_id: "SF-P1-CORE-173"
name: "No stale scheduler or payment text"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# No remaining doc says "no scheduler", "failed" payment status, "not unique" or lazy-only expiry, and the citation script passes.

**Test case:** grep of docs, READMEs and CLAUDE.md (excluding docs/qa) for those phrases; `node tools/docs/check-citations.mjs`.

**Result:** Only intended hits remain (the it1/rec1 "no scheduler" notes, and the order status `failed`, which still exists). Script: `OK: 200 citations checked in 43 files`. Older QA notes under docs/qa were not searched; they are dated records.

**Conclusion:** Docs agree with the code.
