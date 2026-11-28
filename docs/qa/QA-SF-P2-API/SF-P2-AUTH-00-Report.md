---
phase: "P2"
module: "AUTH"
date: "2026-11-28"
auditor: Ian
bugs: 6
wishlists: 3
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P2 Auth — Auth API

> [!tldr] Executive Summary
> Re-audit 2026-11-28: Verdict FAIL. SF-P2-AUTH-001 to 005 are fixed (shared Email::normalise, one hash on every login path, uniform invalid_code on reset with the contract updated, deferred forgot, array email 422); 008 is closed, 007 partly, 006 is still open by choice. One new Medium bug, SF-P2-AUTH-015: reset skips the hash for known accounts with no live, expired or burned code, so timing still reveals account existence. 92 Pest tests and Pint pass.

## Overall List
![[SF-P2-AUTH-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P2-AUTH-001]]
![[SF-P2-AUTH-002]]
![[SF-P2-AUTH-003]]
![[SF-P2-AUTH-004]]
![[SF-P2-AUTH-005]]
![[SF-P2-AUTH-015]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P2-AUTH-006]]
![[SF-P2-AUTH-007]]
![[SF-P2-AUTH-008]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P2-AUTH-009]]
![[SF-P2-AUTH-010]]
![[SF-P2-AUTH-011]]
![[SF-P2-AUTH-012]]
![[SF-P2-AUTH-013]]
![[SF-P2-AUTH-014]]
![[SF-P2-AUTH-016]]
