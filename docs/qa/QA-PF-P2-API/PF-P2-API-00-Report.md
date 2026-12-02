---
phase: "P2"
module: "MENU"
date: "2026-12-03"
auditor: Ian
bugs: 2
wishlists: 4
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P2 Menu — Menu API

> [!tldr] Executive Summary
> Re-audit 2026-12-03: verdict PASS. Both Medium bugs are fixed and closed. MENU-001 (array name 500): `bail` added in FoodRequest.php:18-19; array name, description and tags.N now give 422 on POST and PATCH. MENU-002 (q 500): FoodIndexRequest::qRules (max 100, valid UTF-8, no control characters) is shared by /partner/foods and /partner/tags; %00-embedded, %FF, 101 chars and q[] give 422 on both (q[] on tags is a deliberate behaviour change). Wishlists: MENU-003 fixed (image_path nulled on delete), MENU-005 closed as a manager decision (shared 60/min write bucket, commented at AppServiceProvider.php:48), MENU-004 stays open as shortcut debt (16 MP cap), and new Low MENU-012: a NUL byte inside name or description is accepted and silently truncated rather than rejected (no 500). Probes of huge ids, non-string filter, arrays, invalid UTF-8 bodies found no other 500. Full suite and pint results are in the hand-off. The original audit (FAIL, 2 bugs) is preserved in the item notes.

## Overall List
![[PF-P2-API-00-_Overview.base]]

---

## 🔴 1. Critical Bugs (both closed in re-audit)

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-001]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-002]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[PF-P2-MENU-003]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-004]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-005]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-012]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P2-MENU-006]]
![[PF-P2-MENU-007]]
![[PF-P2-MENU-008]]
![[PF-P2-MENU-009]]
![[PF-P2-MENU-010]]
![[PF-P2-MENU-011]]
