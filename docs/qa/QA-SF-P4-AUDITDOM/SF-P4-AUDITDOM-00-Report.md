---
phase: "P4"
module: "CHKO"
date: "2026-12-24"
auditor: "Ian"
bugs: 1
wishlists: 7
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P4 Cart & Checkout — Refund audit, domain matching, wishlist batch

**Verdict: PASS (re-audit 2026-12-24, aa0a610).** No open bug. The one bug, the citation checker URL skip hiding a cite right after a URL (SF-P4-CHKO-171), is fixed and Closed. It was a docs tool, not product code.

The money and auth changes are sound. Each automatic refund writes one System audit entry, the admin refund records an already-refunded charge, and subdomain matching has no bypass I could find. No vulnerability. Six Wishlist items, all Low.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-171](SF-P4-CHKO-171.md) | URL skip in check-citations hides an adjacent broken cite | Medium | None (closed in re-audit; draft ISSUE-SF-P4-CHKO-171.md not to be posted) |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-172](SF-P4-CHKO-172.md) | citation-ignore hides the whole line, no test | Low | ISSUE-CHKO-wishlist.md |
| [SF-P4-CHKO-173](SF-P4-CHKO-173.md) | Audit log filter cannot select System | Low | ISSUE-CHKO-wishlist.md |
| [SF-P4-CHKO-174](SF-P4-CHKO-174.md) | Migration rollback and deploy order | Low | ISSUE-CHKO-wishlist.md |
| [SF-P4-CHKO-175](SF-P4-CHKO-175.md) | Docs still describe old audit and refund | Low | ISSUE-CHKO-wishlist.md |
| [SF-P2-AUTH-115](SF-P2-AUTH-115.md) | Domain matching relies on config hygiene | Low | ISSUE-CHKO-wishlist.md |
| [SF-P2-AUTH-116](SF-P2-AUTH-116.md) | Unverified domains enabled by default | Low | ISSUE-CHKO-wishlist.md |
| [SF-P2-AUTH-118](SF-P2-AUTH-118.md) | Empty-entry guard not pinned by test | Low | ISSUE-CHKO-wishlist.md |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P4-CHKO-176](SF-P4-CHKO-176.md) | One System audit entry per automatic refund, none otherwise |
| [SF-P4-CHKO-177](SF-P4-CHKO-177.md) | Admin alreadyRefunded branch and notice correct |
| [SF-P4-CHKO-178](SF-P4-CHKO-178.md) | FakeGateway test hook unreachable in production |
| [SF-P2-AUTH-117](SF-P2-AUTH-117.md) | Domain matching bypass cases rejected |
| [SF-P4-CHKO-179](SF-P4-CHKO-179.md) | Security review: nothing at confidence 8 or higher |
| [SF-P4-CHKO-180](SF-P4-CHKO-180.md) | Imports, docs and QA draft edits correct |
| [SF-P4-CHKO-181](SF-P4-CHKO-181.md) | Wishlist fixes verified by reading |

## 4. Scope and method

- Reviewed `git diff 68383ab..a97a588` (55 files, 230 insertions; about 90 lines of backend and tool logic, so the `ponytail-review` second pass was not run).
- Read the connected code: Audit, AdminAuditLog, its policy and Filament resource, Refunds, ViewOrder, OrderCapture, gateways, Email, config.
- Ran only non-database checks: `node tools/docs/check-citations.mjs` OK (202, same as the old script) and three scratch files for the checker (see SF-P4-CHKO-171, 172).
- Tests: not run by QA (Docker down, the lead owns the shared database). Cited from the lead: targeted 96 passed (540 assertions); full suite 1570 passed, 1 skipped, 1 unrelated flaky failure (MenuAccessTest patch case, random stock, passes on re-run).
- Security review: skill `security-review` applied by hand (SF-P4-CHKO-179).
- No UI screen changed beyond a column placeholder and a notification text, so no axe run; the audit-log screen has no screenshot taken (SF-P4-CHKO-173 notes it).

## 5. Not checked

Migration run on PostgreSQL, pint, the Filament screens in a browser, PHP tests.

## 6. Re-audits

- 2026-12-24 (aa0c9c3): SF-P2-AUTH-118 Closed (RegisterTest.php:98-103 adds `no-at-sign` and `aina@` against `['']`; without the `$a !== ''` guard the domain `''` equals the entry and the test fails; lead's run 1 failed/36 passed without it, 37 passed/119 assertions with it; `backend/app` diff empty). Issue draft ticked. No new findings. Verdict stays PASS. Not run by me: Pest.
- 2026-12-24 (aa0a610): SF-P4-CHKO-171 Closed (URL skip now stops at whitespace and `" ' < > ) ] backtick`; 17 scratch fixtures and the repo run, 202 citations, all as expected). The 177/179 History hash fill checked: a97a588 exists and matches. No new findings. Wishlist items 172 to 180 and AUTH-115 to 117 untouched and still as logged. Verdict FAIL changed to PASS.
- 2026-12-24 (1653656): SF-P4-CHKO-172, 173, 174, 175 and SF-P2-AUTH-115 Closed (fixes verified by reading; node tests 6 pass, checker OK 202). SF-P2-AUTH-116 Closed as accepted by the PO (record checked). MenuAccessTest deflake does not weaken the assertion. New: SF-P2-AUTH-118 (Wishlist, Low, empty-entry guard test does not pin the guard). No open bug; verdict PASS. Not run: Pest, Docker, PostgreSQL migration, browser.
