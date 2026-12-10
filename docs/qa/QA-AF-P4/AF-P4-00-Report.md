---
phase: "P4"
module: "Dashboard (DASH)"
date: "2026-12-10"
auditor: Ian
bugs: 0
wishlists: 4
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# AF-P4 Dashboard — Dashboard

> [!tldr] Executive Summary
> Audit of git diff b7bb711..HEAD (spec commit 2ae4791 plus d2e394d, fb56aed, 5289958, af09e82) against docs/admin/af-p4-dashboard.md. Verdict PASS: no open Bug. The SalesWindow extraction leaves PartnerSales behaviour and tests unchanged with no duplicated SQL; sales, refunds, active student/stall, comparison wording, campus-time windows, zero-filled chart, per-stall table (zero rows, hidden shop with history, shares, sorting), CSV, indexes, admin-only access, and the local/testing-only idempotent fictional demo seeder all match the spec; the query count is constant and the tests use a fixed clock with freezeSecond() before requests. The ponytail-review second pass raised no must-fix candidate. Wishlists: no axe coverage yet (CORE-001), unpaginated stalls table shortcut (DASH-002), seeder reseeds the global RNG (DASH-003), indexes and nav slot not pinned by tests (DASH-004). Tests: targeted run of tests/Feature/Admin/DashboardTest.php, DashboardDemoSeederTest.php and tests/Feature/Partner/DashboardTest.php, 61 passed, 0 failed. Observation: the manager's full-suite run had one failure, tests/Feature/Admin/InviteTest.php:127 (CSRF token differs between two responses), which passes in isolation and is in a file this branch does not touch; treated as flaky and not caused by AF-P4 (not reproduced here). Not checked: browser rendering, axe, the full suite.

## Overall List
![[AF-P4-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs

None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[AF-P4-CORE-001]]

<div style="page-break-before: always;"></div>

![[AF-P4-DASH-002]]

<div style="page-break-before: always;"></div>

![[AF-P4-DASH-003]]

<div style="page-break-before: always;"></div>

![[AF-P4-DASH-004]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[AF-P4-DASH-101]]
![[AF-P4-DASH-102]]
![[AF-P4-DASH-103]]
![[AF-P4-DASH-104]]
![[AF-P4-DASH-105]]
![[AF-P4-DASH-106]]
![[AF-P4-DASH-107]]
