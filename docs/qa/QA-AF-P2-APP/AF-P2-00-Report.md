---
phase: "P2"
module: "FAQ/FOOD/RATE/SHOP"
date: "2026-12-07"
auditor: Ian
bugs: 0
wishlists: 5
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# AF-P2 Catalogue — App

> [!tldr] Executive Summary
> PASS. The app side of AF-P2 (commit 68a1a2d) matches the API changes and App changes spec: server-driven FAQ with loading, error and Retry, cache-first display, faq_data.dart removed; admin-hidden badge, edit notice, helper text and Off counting in Menu; Store banner with reason; hidden reviews with badge, reason and dimmed text; null or absent fields never throw. No bugs. Five wishlist items: contradictory spoken label on admin-hidden active foods (FOOD-001), cache write failure hides a good response (FAQ-002), thin Store banner tests (SHOP-003), weak dim assertion (RATE-004), integration tests not run and seed-dependent (FAQ-005). Analyze is clean in app and widgetbook; 1544 tests pass. Integration tests were intentionally not run.

## Overall List
![[AF-P2-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[AF-P2-FOOD-001]]

<div style="page-break-before: always;"></div>

![[AF-P2-FAQ-002]]

<div style="page-break-before: always;"></div>

![[AF-P2-SHOP-003]]

<div style="page-break-before: always;"></div>

![[AF-P2-RATE-004]]

<div style="page-break-before: always;"></div>

![[AF-P2-FAQ-005]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[AF-P2-101]]

![[AF-P2-102]]

![[AF-P2-103]]

![[AF-P2-104]]

![[AF-P2-105]]

![[AF-P2-106]]

![[AF-P2-107]]
