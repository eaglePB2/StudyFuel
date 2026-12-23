---
issue_id: "SF-P1-CORE-160"
name: "Legend and 06 rows consistent"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Legend and 06 rows consistent.

**Test case:** Compared diagram 02 legend and the 06 rows across HTML, SVG and README (133, 134).

**Result:** 02-containers.svg and src/02-containers.html differ from main only on the legend text, now "HTTP(S) / external" (one line each). The 06 SVG and HTML changes are the same twelve lines in both. The README 06 row cites Refunds.php::refund, same as the diagram row. 05c: README now says tag deletion is drawn explicitly and FAQ deletion only under "Edit the FAQ", which matches the 05c node list.

**Conclusion:** Pass.
