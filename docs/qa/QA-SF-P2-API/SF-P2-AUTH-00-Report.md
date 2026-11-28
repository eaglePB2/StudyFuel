---
phase: "P2"
module: "AUTH"
date: "2026-11-28"
auditor: Ian
bugs: 5
wishlists: 3
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P2 Auth — Auth API

> [!tldr] Executive Summary
> Verdict FAIL. The backend matches the contract on status codes, bodies, email-code rules, deactivation, role handling, token revocation and seeding, and all 79 Pest tests and Pint pass. The security goals are not fully met: the login throttle is bypassable with whitespace padding (High), account enumeration remains possible through login timing, forgot-password timing and the reset too_many_attempts oracle, and login returns 500 for an array email. Three wishlists cover abuse controls, atomicity and adversarial test coverage.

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
