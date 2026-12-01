---
phase: "P4"
module: "Cart & Checkout (CART, CHKO)"
date: "2026-11-30"
auditor: Ian
bugs: 0
wishlists: 3
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Checkout app

> [!tldr] Executive Summary
> Re-audit 2026-12-01: verdict PASS. The two bugs are fixed and re-verified: SF-P4-CHKO-101 (Back during order creation now cancels the order and frees Pay; a "Payment cancelled" notice shows on the next visit, accepted) and SF-P4-CART-102 (cart keyed per user id, cleared on sign-out, payment state reset on user change; an expired session then same-user login starts with an empty cart, accepted). Wishlists SF-P4-CHKO-103 (exact URL matching) and SF-P4-CHKO-104 (non-API errors give a generic retry) were also fixed and closed. Three wishlists stay open: no 20-line cap (CART-105), web view setState after dispose and no scheme filter (CHKO-106), blank payment route when Idle (CHKO-107). Counts in the frontmatter are open items. Five verified behaviours unchanged. flutter analyze is clean in app/; flutter test in app/ runs 840 passed, 0 failed. Not run: integration_test/checkout_flow_test.dart (analyzes clean), the Widgetbook Playwright spec, any device test.

## Overall List
![[SF-P4-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs
![[SF-P4-CHKO-101]]

<div style="page-break-before: always;"></div>

![[SF-P4-CART-102]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P4-CHKO-103]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-104]]

<div style="page-break-before: always;"></div>

![[SF-P4-CART-105]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-106]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-107]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P4-CHKO-108]]

![[SF-P4-CHKO-109]]

![[SF-P4-CART-110]]

![[SF-P4-CHKO-111]]

![[SF-P4-CART-112]]
