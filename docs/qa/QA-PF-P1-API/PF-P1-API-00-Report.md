---
phase: "P1"
module: "ORDR"
date: "2026-12-02"
auditor: Ian
bugs: 0
wishlists: 2
passes: 9
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P1 Orders — Orders API

> [!tldr] Executive Summary
> Audit 2026-12-02 of the uncommitted backend diff in the pf-p1-api worktree against docs/api/partner-orders-v1.md. Verdict PASS, no open bugs. Every contract rule is implemented and pinned by a test: merchant middleware and no-shop 403, PartnerOrder fields with no pickup_token anywhere, list scopes, order, paging and 422, show 404 rules, forward-only advance with 404 before 422 and a 60/min throttle, handover by token or code with normalisation, shop-scoped lookup, identical 404s, already_collected with the order checked inside the lock and a 30/min throttle, and the dev demo-order route gated to local/testing with no payment row or stock change. Transition logic is shared in Order::advanceLocked and the existing dev advance is unchanged. No N+1 (eager loading plus a query-count test). Per the manager, a deactivated shop keeping access to its paid orders is intended (ORDR-011). Two Low non-blocking wishlists: no test pins that inactive-shop behaviour (ORDR-001, should-fix) and no test proves the order lock under concurrency (ORDR-002). Full Pest suite: 690 passed (2724 assertions). No shortcut: markers, so no debt.

## Overall List
![[PF-P1-API-00-_Overview.base]]

---

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[PF-P1-ORDR-001]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-002]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P1-ORDR-003]]
![[PF-P1-ORDR-004]]
![[PF-P1-ORDR-005]]
![[PF-P1-ORDR-006]]
![[PF-P1-ORDR-007]]
![[PF-P1-ORDR-008]]
![[PF-P1-ORDR-009]]
![[PF-P1-ORDR-010]]
![[PF-P1-ORDR-011]]
