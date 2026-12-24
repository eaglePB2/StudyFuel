---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 0
wishlists: 2
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Architecture refresh and compose cleanup

**Verdict: PASS.** No bug. Removing the unused scheduler overrides is safe and both compose files still parse. The four diagrams and the README state only what the code shows (unique `payments.order_id`, three payment statuses, scheduler service, `orders:expire` every minute), and each SVG matches its HTML source. The citation script is clean on 200 citations. Two Low wishlist items: the PAYSCHED report was not updated for the new item 153, and 153 blames random hours although the seeder is already seeded.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| None | No bug found | None | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-167](SF-P1-CORE-167.md) | PAYSCHED report lacks a row for 153 and a TPL-04 note for 146 | Low | ISSUE-SF-P1-CORE-wishlist.md |
| [SF-P1-CORE-168](SF-P1-CORE-168.md) | CHKO-153 root cause says random hours; seeder is seeded | Low | ISSUE-SF-P1-CORE-wishlist.md |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-169](SF-P1-CORE-169.md) | Compose overrides trimmed safely, runners unaffected |
| [SF-P1-CORE-170](SF-P1-CORE-170.md) | CHKO-153 id unused, layout and cited line right |
| [SF-P1-CORE-171](SF-P1-CORE-171.md) | New diagram and README claims match the code |
| [SF-P1-CORE-172](SF-P1-CORE-172.md) | SVGs match sources; geometry clear |
| [SF-P1-CORE-173](SF-P1-CORE-173.md) | No stale scheduler or payment text; citations OK |

## 4. Scope and method

`git diff main...HEAD` on claude/arch-refresh-compose-cleanup-b70e39 (7035c0b, 7dca191), 16 files, docs and config only. Ran `docker compose -f docker-compose.yml -f <override> config -q` for both overrides (OK) and `node tools/docs/check-citations.mjs` (OK, 200 citations in 43 files). Scripted text and geometry comparison of four SVGs against their sources. No code tests: no code changed. No UI, so no axe run. Item ids 167 to 173.

## 5. Not checked

Visual rendering of the SVGs (coordinates only). Live run of the it1 and rec1 stacks. Older QA notes under docs/qa for the phrases searched. The flaky test itself (not looped).

## 6. Re-audits

**2026-12-24 (661b144, QA-SF-P1-LOWBATCH): PASS.** Items 167 and 168 are Closed (PAYSCHED report got the 153 row, count 3 and the TPL-04 note in 146; the CHKO-153 root cause was corrected). Fix commit 661b144.
