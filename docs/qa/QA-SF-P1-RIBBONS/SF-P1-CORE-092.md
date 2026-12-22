---
issue_id: "SF-P1-CORE-092"
name: "Copies identical, no font in repo"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Asset copies equal sources and the Gearzero .otf is not tracked.

**Test case:** Byte-compared every svg in app/assets/brand and backend/public/brand against brand/svg; `git ls-files` and `git status` for otf/ttf.

**Result:** All changed copies are byte-identical to their source. No Gearzero file tracked or untracked (only app/assets/fonts/Inter-*.ttf, pre-existing). One unchanged copy differs: see SF-P1-CORE-093.

**Conclusion:** Meets the brief. Note the one stale copy logged as a wishlist item.
