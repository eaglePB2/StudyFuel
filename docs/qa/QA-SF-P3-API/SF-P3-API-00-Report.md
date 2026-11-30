---
phase: "P3"
module: "API"
date: "2026-11-29"
auditor: Ian
bugs: 0
wishlists: 5
passes: 9
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P3 Browse — Browse API

> [!tldr] Executive Summary
> Audit 2026-11-29 of the uncommitted backend diff against docs/api/browse-v1.md. Verdict FAIL on one Medium bug. Every endpoint, shape, ordering, 404, visibility, rating and opening-hours rule matches the contract; access middleware is on all routes; query counts are constant; migrations roll back; the seeder is idempotent and fictional; app/ is untouched. The bug: malformed UTF-8 in q or tags[] reaches PostgreSQL and returns 500 instead of 422 (SF-P3-SRCH-001). Four Low wishlists cover rating 3 vs 3.0, missing DB range checks, a stale README line and weak test assertions. 202 Pest tests pass; Pint passes (93 files).

> [!check] 2026-11-29 Re-Audit
> SF-P3-SRCH-001 fixed and verified (SF-P3-SRCH-014). New open bug SF-P3-MRCH-013: the query-count test in MerchantsTest.php:115 is flaky (Sanctum last_used_at UPDATE skipped within the same second). Verdict remains FAIL until it is fixed. Suite: 207 passed x4 runs (one earlier flake reported); Pint passes.

> [!check] 2026-11-29 Re-Audit 2
> SF-P3-MRCH-013 fixed and verified (SF-P3-MRCH-016): each measured request is preceded by travel(2)->seconds(), assertions stay strict. 207 passed in 4 of 4 serial runs; Pint passes (93 files). One new Low wishlist (SF-P3-MRCH-015): the 15-query cap is far above the real count of 6. Verdict: PASS, no open bugs.

## Overall List
![[SF-P3-API-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P3-SRCH-001]]

<div style="page-break-before: always;"></div>

![[SF-P3-MRCH-013]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P3-FOOD-002]]
![[SF-P3-MRCH-003]]
![[SF-P3-MENU-004]]
![[SF-P3-MENU-005]]
![[SF-P3-MRCH-015]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P3-MENU-006]]
![[SF-P3-MRCH-007]]
![[SF-P3-FOOD-008]]
![[SF-P3-SRCH-009]]
![[SF-P3-MENU-010]]
![[SF-P3-MENU-011]]
![[SF-P3-MENU-012]]
![[SF-P3-SRCH-014]]
![[SF-P3-MRCH-016]]
