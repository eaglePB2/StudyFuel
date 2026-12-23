---
issue_id: "SF-P1-CORE-157"
name: "Citation check script works"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Citation check script works.

**Test case:** `node tools/docs/check-citations.mjs` from the repo root.

**Result:** Exit 0, "OK: 168 citations checked". A scratch file with a missing method, a method that lives in another class's file and a class name as symbol produced three misses (exit 1). PHP matching needs `function name`, `case name` or `const name`, so a bare word in a comment does not pass.

**Conclusion:** Pass. Meaningful for PHP; limits are logged as SF-P1-CORE-156.
