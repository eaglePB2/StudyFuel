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
> Re-audit 2026-11-28 (second pass): Verdict PASS. SF-P2-AUTH-001 to 005 and 015 are fixed and closed; 008 is closed. 015: every code-failure path (unknown account, no row, burned, expired, wrong) now costs exactly one hash check on reset, and verify shares the same consume path; a counting-hasher test proves it. 006 and 007 stay Open as wishlists by decision (no open Bug). 93 Pest tests and Pint pass.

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
