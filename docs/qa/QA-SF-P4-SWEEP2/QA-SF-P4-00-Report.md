---
phase: "P4"
module: "CHKO"
date: "2026-12-13"
auditor: Ian
bugs: 0
wishlists: 4
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Wishlist sweep 2 backend

> [!tldr] Executive Summary
> Audit 2026-12-13 of `git diff c3a0745..HEAD` (d726e9d, 5b73aa8, 12b2e44, 81c20dc, 60c625c; backend and docs/api). Re-audit 2026-12-13 (fix 6ca056d): verdict PASS, no open Bug; QA-SF-P4-01 is Fixed (every expire/cancel path now honours the captured rule, read from code and proved by the new dataset test). SF-P4-CHKO-002 is fixed for its stated case (a commit failure after capture now finishes paid on retry, one charge, no re-check), and the residual (charged-and-unfinished order expired or cancelled by GET, cancel or a new order) is closed by 6ca056d (QA-SF-P4-01). QA-SF-P1-01, SF-P2-AUTH-006 and PF-P3-STOR-001 are fixed; SF-P4-CHKO-001 is partly fixed (missing-captures half done; PENDING half deferred, needs PaymentStatus::Pending plus reconcile, blocked on a working PayPal sandbox). Wishlists: IP, proxy and cache-store dependence of the new code limit (02), crash window before capture_id (03), StoreTest runs red alone (04), two declared shortcuts (05). Tests: manager's serial full suite 1401 passed; my targeted run of 6 files 203 passed, 1 failed (04, pre-existing isolation issue). ponytail-review second pass confirmed 01 to 03 and 05.

## Overall List
![[QA-SF-P4-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[QA-SF-P4-01]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[QA-SF-P4-02]]

![[QA-SF-P4-03]]

![[QA-SF-P4-04]]

![[QA-SF-P4-05]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[QA-SF-P4-06]]

![[QA-SF-P4-07]]

![[QA-SF-P4-08]]

![[QA-SF-P4-09]]

![[QA-SF-P4-10]]
