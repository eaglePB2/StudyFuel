---
phase: "P1"
module: "CORE"
date: "2026-12-24"
auditor: "Ian"
bugs: 5
wishlists: 3
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Decision records

**Verdict: PASS (re-audit 2026-12-24).** All five bugs and three wishlist items from the first audit are fixed in records 0003, 0004, 0005, 0007 and 0008 and re-checked against their sources. The fixes add no new unsourced claim. `check-citations` passes (202 citations). The fixes are uncommitted.

Dates, all 14 commit hashes, links, the index rows and the legacy descriptions check out. `check-citations` passes (202 citations). Only README.md and docs/decisions/ changed.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-186](SF-P1-CORE-186.md) | 0003 cites admin_hidden.dart as the admin placeholder page, but that file is an unrelated model. | Medium | None |
| [SF-P1-CORE-187](SF-P1-CORE-187.md) | 0007 describes the open sweep hardening items instead of one line saying it is in progress. | Medium | None |
| [SF-P1-CORE-188](SF-P1-CORE-188.md) | 0007 presents two action items of SF-P4-CHKO-131 as alternatives, with quotes that are not verbatim. | Medium | None |
| [SF-P1-CORE-189](SF-P1-CORE-189.md) | 0008 states ten wishlist items for the SF-P7 report, but the report's own count and files show eleven. | Medium | None |
| [SF-P1-CORE-190](SF-P1-CORE-190.md) | 0004 and 0005 list alternatives as rejected that no source says were considered, without the "Inference:" mark. | Medium | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-191](SF-P1-CORE-191.md) | 0003 states that a wrong role never needs a second build, with no source and no Inference mark. | Low | None |
| [SF-P1-CORE-192](SF-P1-CORE-192.md) | 0005 says "the docs I checked", which cites no source. | Low | None |
| [SF-P1-CORE-193](SF-P1-CORE-193.md) | 0007 gives a refund-timing statement that no source states. | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-194](SF-P1-CORE-194.md) | Citation check, links, 14 commit hashes and dates, and change scope are correct. |
| [SF-P1-CORE-195](SF-P1-CORE-195.md) | The index rows match each record's title and status. |
| [SF-P1-CORE-196](SF-P1-CORE-196.md) | Legacy descriptions stay within the legacy README and case study. |
| [SF-P1-CORE-197](SF-P1-CORE-197.md) | Auth, admin panel and invite claims match code and specs. |
| [SF-P1-CORE-198](SF-P1-CORE-198.md) | Payment, sweep and slot claims match code and specs. |

## 4. Scope and method

- Reviewed the uncommitted changes on claude/decision-records-9dba3e (HEAD 8775983): docs/decisions/0002 to 0008 and README.md, plus README.md line 101. Docs only, so no axe run and no ponytail-review pass.
- Every dated, numbered and quoted claim was checked against CLAUDE.md, PRODUCT.md, docs/api, docs/admin, docs/payments, docs/design, the QA reports, `git show` and the code (read-only).
- `node tools/docs/check-citations.mjs`: OK, 202 citations in 43 files. A script resolved every relative link in docs/decisions/.
- Record 0001 is committed and out of scope.

## 5. Not checked

- External link in 0001 (Laravel docs).
- Behaviour was read from code, not run; no tests apply to a docs change.

## 6. Re-audits

- 2026-12-24 (0e30f27 plus uncommitted working tree): SF-P1-CORE-186 to 193 all Closed. Verdict FAIL changed to PASS. `node tools/docs/check-citations.mjs` OK, 202 citations in 43 files.
