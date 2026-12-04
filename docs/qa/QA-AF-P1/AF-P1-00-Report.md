---
phase: "P1"
module: "Admin panel"
date: "2026-12-04"
auditor: Ian
bugs: 1
wishlists: 10
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# AF-P1 Accounts — Admin panel

> [!tldr] Executive Summary
> Verdict: FAIL (1 open Bug, Medium). The Filament panel, invite flow, policies, audit log, CSV export and brand/asset rules match the spec, and the mobile API is unaffected. Admin suite: 114 passed, 1 risky. Full suite: 1153 passed, 1 failed, 1 risky; the failure is PartnerSalesDemoSeederTest 'it is idempotent', a time-dependent seeder test in code this diff does not touch (passes alone), so unrelated and flaky. The open Bug: the self and last-super-admin guard in `Accounts::deactivate` runs outside the DB transaction, so its row lock does nothing and two simultaneous deactivations could leave no active super admin (AF-P1-ADMN-001). Wishlist items cover a false "Invite sent" message in make-admin, an N+1 in the audit table, a vacuous test, three logged `shortcut:` debts, and missing axe coverage (to come from e2e-tester).

## Overall List
![[AF-P1-00-_Overview.base]]

---

## 🔴 1. Critical Bugs

![[AF-P1-ADMN-001]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[AF-P1-ADMN-002]]

<div style="page-break-before: always;"></div>

![[AF-P1-AUDT-003]]

<div style="page-break-before: always;"></div>

![[AF-P1-ADMN-004]]

<div style="page-break-before: always;"></div>

![[AF-P1-STUD-005]]

<div style="page-break-before: always;"></div>

![[AF-P1-STUD-006]]

<div style="page-break-before: always;"></div>

![[AF-P1-AUDT-007]]

<div style="page-break-before: always;"></div>

![[AF-P1-CORE-008]]

<div style="page-break-before: always;"></div>

![[AF-P1-CORE-009]]

<div style="page-break-before: always;"></div>

![[AF-P1-CORE-010]]

<div style="page-break-before: always;"></div>

![[AF-P1-ADMN-011]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[AF-P1-CORE-101]]

![[AF-P1-ADMN-102]]

![[AF-P1-PART-103]]

![[AF-P1-STUD-104]]

![[AF-P1-AUDT-105]]

![[AF-P1-CORE-106]]

![[AF-P1-CORE-107]]
