---
phase: "P1"
module: "CORE"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 1
passes: 2
tags: [QA, Footage, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Footage stack mail fix

**Verdict: PASS.** No bug. The override now matches `tools/integration/compose.it.yml:13-19`: no `MAIL_URL`, and `"null"` for scheme, username and password. In the task session's rec1 run the failure reproduced before the fix ("Unsupported mail transport []", Mailpit 0) and was gone after it (verification mail in Mailpit). No other footage file or doc depends on the old values. This closes SF-P1-CORE-115. One Low wishlist item: running `DemoFootageTest` inside rec1 needs `APP_ENV=testing`, and no doc says so.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| None | No bug found | None | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-174](SF-P1-CORE-174.md) | DemoFootageTest fails in rec1 container | Low | ISSUE-SF-P1-CORE-wishlist.md |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-175](SF-P1-CORE-175.md) | rec1 mail now reaches Mailpit |
| [SF-P1-CORE-176](SF-P1-CORE-176.md) | No other footage text depends on old pins |

## 4. Scope and method

Uncommitted `git diff` of `tools/demo-footage/compose.rec.yml` (4 lines). Read against `backend/config/mail.php:40-50`, `compose.it.yml:13-19`, `docs/demo/footage.md:20,38` and `record.mjs`. Test numbers (rec1 before and after, `DemoFootageTest` 7 passed 1 skipped 1 failed plain, 9 passed with the compose files copied in) come from the task session's Docker run, which I did not repeat. No UI, so no axe run. Item ids 174 to 176.

## 5. Not checked

My own Docker run. `record.mjs` end to end, any video or shot. The vendor `MailManager::getConfig` was cited from the existing note for item 115, not re-read.

## 6. Re-audits

2026-12-24: SF-P1-CORE-115 (QA-SF-P1-ITSTACK) Closed by this fix; see its History.

2026-12-24 (661b144, QA-SF-P1-LOWBATCH): SF-P1-CORE-174 Closed; `docs/demo/footage.md` now gives the DemoFootageTest run commands. Not run in rec1 by QA.
