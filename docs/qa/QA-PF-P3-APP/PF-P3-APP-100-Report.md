---
phase: "P3"
module: "Store (STOR)"
date: "2026-12-03"
auditor: Ian
bugs: 0
wishlists: 5
passes: 8
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P3 Store — Store App

> [!tldr] Executive Summary
> **Verdict: PASS. No bug is open.** flutter analyze (app and widgetbook): no issues. flutter test in app/: 1385 passed, 0 failed. The integration test partner_store_flow_test.dart compiles (analyzer) but was not run on an emulator because the backend is not merged. The Store app follows docs/api/partner-store-v1.md: four-tab shell, one shared pause provider for the Orders chip, sheet and Store card with a local countdown and a single refetch at paused_until (no polling), a Store form whose rules and 422 mapping match the contract, an hours editor with the server rules, Monday to Tuesday-Friday copy, empty-week confirm and a correct hours.N.field mapping through the open-days-only array, and the student Paused badge, disabled Add to cart and merchant_paused copy. The router refresh rule is untouched, no new colours, Sf components and Widgetbook stories added. Five wishlist items: the student pause badge never expires on a stale page (101), device clock skew can hide a pause (102), the chip uses a full app-bar row (103), the timer shortcut has no upgrade trigger (104), the integration restore is incomplete (105). ponytail-review second pass done (candidates confirmed by hand); ponytail-debt: 1 marker in this change, 1 with no trigger. Not run: device and TalkBack tests, integration test, Widgetbook Playwright spec.

## Overall List
![[PF-P3-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[PF-P3-STOR-101]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-102]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-103]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-104]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-105]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P3-STOR-106]]

![[PF-P3-STOR-107]]

![[PF-P3-STOR-108]]

![[PF-P3-STOR-109]]

![[PF-P3-STOR-110]]

![[PF-P3-STOR-111]]

![[PF-P3-STOR-112]]

![[PF-P3-STOR-113]]
