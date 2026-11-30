---
phase: "P4"
module: "Cart & Checkout (CART, CHKO)"
date: "2026-11-30"
auditor: Ian
bugs: 2
wishlists: 5
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Checkout app

> [!tldr] Executive Summary
> Verdict FAIL: two open bugs. SF-P4-CHKO-101 (High): if the student goes Back while the order is being created, the payment state stays at AwaitingApproval and Pay is disabled for the rest of the session. SF-P4-CART-102 (Medium): the cart is stored under one global key and is not cleared on logout, so the next account sees it. Five wishlists: loose prefix match of return/cancel URLs and an empty URL matching everything (CHKO-103), non-API errors freezing the capture screen (CHKO-104), no 20-line cap (CART-105), web view setState after dispose and no scheme filter (CHKO-106), blank payment route when Idle (CHKO-107). Verified: all contract error codes (CHKO-108), no double capture and a blocked Back during capture (CHKO-109), cart persistence, corrupt data and price cache (CART-110), no secrets, Pay gated on can_order and a11y basics (CHKO-111), and the reported deviations (CART-112). flutter analyze is clean in app/ and app/widgetbook/; flutter test in app/ runs 814 passed, 0 failed. Not run: integration_test/checkout_flow_test.dart (analyzes clean; its fake PayPal "Approve" link regex is unconfirmed because the backend route is absent in this worktree), the Widgetbook Playwright spec, and any device test.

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
