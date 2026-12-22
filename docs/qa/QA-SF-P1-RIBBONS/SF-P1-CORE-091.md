---
issue_id: "SF-P1-CORE-091"
name: "Ribbon geometry and gradients correct"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# affine() and mark_ribbons() produce correct, enclosed, mirrored ribbons.

**Test case:** Read tools/brand_finish.py:85-142 and inspected the six wordmark-line SVGs: H/V commands handled in bbox() (:42-54) and affine() (:86-100); mirror baked in via negative sx; gradient x1/x2 use the same sx,tx and y uses k,ty; computed bbox of all paths against viewBox.

**Result:** Gradient ids per file are unique (sm1l/sm2l/sm1r/sm2r, pm1l/pm1r, am1l/am2l/am1r/am2r); old gradient defs removed; no missing url(#) targets; the only unreferenced id is "lettering" (group id, intended). All path boxes lie inside each viewBox (PAD 4). No transform=, no <text>, no font name, all 14 SVGs parse as XML.

**Conclusion:** Correct. Not checked: pixel-level look beyond the existing Playwright baselines (7/7 and axe 2/2 passed per brief).
