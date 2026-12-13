---
phase: "P4"
module: "Cart & Checkout (CART, CHKO) + PF-P3 STOR"
date: "2026-12-11"
auditor: Ian
bugs: 0
wishlists: 1
passes: 4
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Wishlist sweep 2 app

> [!tldr] Executive Summary
> **Verdict: PASS.** Diff `main...HEAD` (baad8f1, ed7bf8f, 9c6d422; 17 files, app only) fixes SF-P4-CART-105 (20-line cap, plus Back to cart on a code-less checkout 422), SF-P4-CHKO-107 (idle /checkout/pay leaves to checkout) and PF-P3-STOR-101 (student pause badge and Add button expire at paused_until, then the stall is refetched). Each fix has tests; the three design points were judged and accepted (cap equals backend CartRequest max:20; clock skew only affects display, the server decides at checkout; idle redirect only fires when no payment is under way). No Bug. One Low wishlist: a brief Closed label between local expiry and refetch. flutter analyze: no issues. flutter test (cart, checkout, merchant_paused, run by QA): 196 passed, 0 failed; full suite per builder: 1582 passed. No axe spec covers these screens in app (Flutter), so no a11y run. Not run: integration_test, device tests.

## Overall List
![[QA-SF-P4-SWEEP2-P00-_Overview.base]]

---

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[QA-SF-P4-SWEEP2-P05]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[QA-SF-P4-SWEEP2-P01]]

![[QA-SF-P4-SWEEP2-P02]]

![[QA-SF-P4-SWEEP2-P03]]

![[QA-SF-P4-SWEEP2-P04]]
