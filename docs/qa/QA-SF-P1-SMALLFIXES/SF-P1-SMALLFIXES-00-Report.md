---
phase: "P1"
module: "CORE"
date: "2026-12-18"
auditor: Ian
bugs: 1
wishlists: 2
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Core (small fixes)

> [!tldr] Executive Summary
> Audit of commit 39b6fdf (on fc54044): verdict FAIL on one Medium bug. The new dev route `DELETE /dev/orders/{code}` removes ratings by database cascade and never recomputes the food's cached `rating_count` and `rating_average`, so the integration test still leaves a trace and dev data drifts (075). The footage fixes 028 (split marker), 045, 046 and the DemoFootage move to `Console/Dev` (031) are correct, the 047 claim is true, the route is registered only in local/testing like advance (no dev routes under `APP_ENV=production`), and the Dockerfile healthcheck is healthy. Wishlists: the `base` guard test never reaches the data guard because the environment check refuses first (076, Medium), and an unterminated last log line is not flushed (077, Low). Tests: Pest `tests/Feature/Demo` plus `Orders/DevAdvanceHttpTest.php` 33 passed (324 assertions) in `sffix-app-1`; `node --check record.mjs` ok. Not run: the Flutter integration test (no emulator). No UI change, so no axe run. The diff is under 200 changed lines of logic, so no second-pass skill. The orders-test items are filed under CORE until the manager confirms the module.

## Overall List
![[SF-P1-SMALLFIXES-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P1-CORE-075]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-076]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-077]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-078]]
![[SF-P1-CORE-079]]
![[SF-P1-CORE-080]]
![[SF-P1-CORE-081]]
![[SF-P1-CORE-082]]

## 6. Re-audits
**Re-audit 2026-12-22 (24301e6):** Verdict PASS. 075, 076 and 077 closed (Pest `tests/Feature/Demo` plus `Orders/DevAdvanceHttpTest.php`: 33 passed, 326 assertions in `sffix-app-1`; `node --check record.mjs` ok). No new findings. Not run: Flutter integration test (no emulator).
