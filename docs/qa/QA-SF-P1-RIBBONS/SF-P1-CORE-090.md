---
issue_id: "SF-P1-CORE-090"
name: "Generator is idempotent"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Re-running brand_finish.py and brand_variants.py changes nothing.

**Test case:** Ran `python tools/brand_finish.py <gearzero.otf>` then `python tools/brand_variants.py` twice; sha256 of all brand/svg/*.svg and of the app/assets/brand + backend/public/brand copies before, after run 1, after run 2. brand_trace.py not run.

**Result:** Hashes identical across all three points (62ba3c08... for brand/svg, 0a6fd668... for copies). Second pass prints "mark ribbons already done" (tools/brand_finish.py:121). Working tree file list unchanged (29 entries).

**Conclusion:** Idempotent as the README claims. Not checked: a fresh re-trace (not byte-reproducible by design).
