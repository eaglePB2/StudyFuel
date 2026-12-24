---
issue_id: "SF-P4-CHKO-181"
name: "Wishlist fixes verified by reading"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The wishlist fix commit 1653656 does what each item asked.

**Test case:** Read `git diff 974e159..1653656`, ran `node --test "tools/docs/*.test.mjs"` and `node tools/docs/check-citations.mjs`; no Docker or database run.

**Result:** 6 of 6 node tests pass; checker OK, 202 citations, 1 line skipped. System filter, migration `down()`, docs, ERD, matcher and config hardening are correct (see the History of SF-P4-CHKO-172 to 175 and SF-P2-AUTH-115). The MenuAccessTest fix gives the other shop's food `stock` 7 so the later `not->toBe(3)` check can no longer collide with the random factory stock; the assertion is unchanged, so it is not weakened.

**Conclusion:** Correct. One test gap: SF-P2-AUTH-118.
