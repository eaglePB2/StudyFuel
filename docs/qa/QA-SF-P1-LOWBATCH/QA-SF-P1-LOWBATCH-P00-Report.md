---
phase: "P1"
module: "CORE"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 3
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Low wishlist batch

**Verdict: PASS.** No bug. The schedule test, the citation script change, the footage run commands and the correction notes check out. Re-audit of 189c723: the seeder now uses its own `Randomizer(Mt19937)` with the same draws, no global `mt_` call is left, and SF-P4-CHKO-153 is Closed. Items 177 (stale issue drafts) and 179 (no escape hatch in the citation catch-all) were closed afterwards (see section 6). Item 178 is closed.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| None | No bug found | None | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-177](SF-P1-CORE-177.md) | Closed items leave stale issue drafts (closed 2026-12-24) | Low | ISSUE-SF-P1-CORE-wishlist.md |
| [SF-P1-CORE-178](SF-P1-CORE-178.md) | CHKO-153 claim about Faker is wrong (closed in 189c723) | Low | ISSUE-SF-P1-CORE-wishlist.md |
| [SF-P1-CORE-179](SF-P1-CORE-179.md) | Citation script fails prose and URLs (closed 2026-12-24) | Low | ISSUE-SF-P1-CORE-wishlist.md |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-180](SF-P1-CORE-180.md) | Citation script catches bad cites |
| [SF-P1-CORE-181](SF-P1-CORE-181.md) | Schedule test reads correctly |
| [SF-P1-CORE-182](SF-P1-CORE-182.md) | Footage test commands match the test |
| [SF-P1-CORE-183](SF-P1-CORE-183.md) | Correction notes are dated and true |
| [SF-P1-CORE-184](SF-P1-CORE-184.md) | CHKO-153 write-up was accurate while Open |
| [SF-P1-CORE-185](SF-P1-CORE-185.md) | Seeder own Randomizer, same draws |

## 4. Scope and method

`git diff main...HEAD` on claude/low-wishlist-batch-771197, one commit 661b144, 18 files (2 tests, 1 script, 1 doc, 14 QA notes). Highest existing id on any branch is SF-P1-CORE-176; no sibling worktree has others.

**Done by QA:** read every changed file; ran `node tools/docs/check-citations.mjs` (OK, 200 citations in 43 files); ran scratch files with bad cites (4 of 4 reported, exit 1) and valid cites (no false positive); checked footage paths against `DemoFootageTest.php:208-220` and `docker-compose.yml:17-18`; checked CLAUDE.md:20, :44, :94, commit 7035c0b, counts; read `PartnerSalesDemoSeeder.php`, `DashboardDemoSeeder.php:57`, `Pest.php:293-300`; grepped app, database and vendor Illuminate for mt_rand users.

**Reported by the task session, not re-run by QA:** the `ExpireOrdersScheduleTest` mutation runs (line deleted: 1 failed; `everyFiveMinutes()`: failed; unmodified: passed); the 153 scratch tests (same frozen clock twice: 388 / 755400 both; +1h: 388 then 389 / 758100; sweep 10:00 to 23:59: 385 to 393 orders); the single-test loop (26 of 26 passed, 6 unchanged and 20 changed); the full suite in project lowbatch (2006 s): 1539 passed, 1 skipped, 1 failed, the failure being the 153 idempotency test (first seed 405 orders, 795 items, 759550 revenue, last paid 2026-12-03 06:00:24; second 388, 789, 755400, 04:13:27; first paid_at equal). Test pass/fail counts below are those numbers. No UI, so no axe run.

**Re-audit of 189c723 (QA did):** read `git diff 661b144..HEAD` (seeder plus 4 QA notes); grepped the seeder for global random calls (none); checked bounds, argument order and `$rng` initialisation; grepped the repo for 388, 755400, 789 (only SVG/HTML coordinates). Reported by the task session, not re-run: figures unchanged, 20 of 20 loop runs, full suite 1540 passed, 1 skipped, 0 failed (6912 assertions). Tests: no PHP here, so none run by QA.

## 5. Not checked

Any test run (no Docker or PHP allowed to QA). The footage commands (rec1 not started): exec-user rights for `mkdir -p /var/www/tools/...` and `compose -p rec1 exec` without `-f` files. The cause of the 153 divergence (never identified; the fix removes the class). Whether the rating stars and comments draw the same values as before (not in any compared figure). Whether the flake is gone: one green full-suite run is not proof.

## 6. Re-audits

**2026-12-24 (189c723): PASS.** No bug. SF-P1-CORE-178 Closed (153 sentence limited to the seed loop). SF-P4-CHKO-153 is Closed by the seeder change; verified as SF-P1-CORE-185. 177 and 179 stay Open.

**2026-12-24 (audit-domains-batch): 177 and 179 Closed.** 177: drafts ticked and section 6 lines added in DOCSWISH, ARCHREFRESH and RECMAIL; History lines name 661b144. 179: the script skips URLs and lines marked `citation-ignore`; scratch runs and a repo run (OK, 202 citations) are in the 179 History.
