---
phase: "P2"
module: "Menu (MENU)"
date: "2026-12-02"
auditor: Ian
bugs: 0
wishlists: 7
passes: 12
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P2 Menu — Menu App

> [!tldr] Executive Summary
> **Re-audit 2 (2026-12-03, uncommitted fixes for impeccable P1s): PASS. No bug is open. flutter analyze: no issues. flutter test in app/: 1285 passed, 0 failed. The tag chip delete fix is correct and its test fails without it (MENU-119). The refresh physics fix is correct (MENU-120). MENU-118 (tests passing without the physics line) was a false positive: the primary ListView already defaults to AlwaysScrollableScrollPhysics, so the explicit line is harmless insurance; the tightened tests guard the pull-to-refresh behaviour and 118 is Closed with no action. Integration test and device gesture not run.**
>
> **Re-audit 2026-12-03: PASS. MENU-101 (toggle vs refresh race), MENU-103 (form left mid-save) and MENU-104 (setState after await) are Closed; no bug is open. flutter analyze: no issues. flutter test in app/: 1282 passed, 0 failed (3 new tests). Only four files changed since the first audit (partner_menu_providers.dart, food_form.dart and their two test files). Six wishlist items remain open (102, 105-109). Integration test not run.**
>
> First audit (kept for the record):
> **Verdict: FAIL. One open bug (MENU-101, Medium). flutter analyze: no issues. flutter test in app/: 1279 passed, 0 failed. The integration test partner_menu_flow_test.dart was not run (API not merged).** The Menu app follows docs/api/partner-menu-v1.md: paths, filter and q, bodies with integer price_sen and stock, the multipart field image, tags and normalisation, 422 mapping including tags.N on its chip, delete confirm, create-then-upload order with a retry that patches instead of creating again, optimistic switch with an in-flight guard, merchant-only form routes under the redirect, the router refresh rule intact, and AvatarSheet behaviour unchanged after the SfPhotoSheet extraction. The bug: a refresh that completes while a switch PATCH is in flight leaves the rollback and chip counts wrong if the PATCH fails. Eight wishlist items: no wire-level repository test (102), form can be left mid-save (103), small guards and UX (104-106), no test of the real form routes (107), full-size thumbnail decode (108), a second widget in the screen file (109). ponytail-review second pass done on the full diff (candidates confirmed by hand); ponytail-debt: no shortcut markers, so no debt items. Not run: device and TalkBack tests, Widgetbook Playwright spec.

## Overall List
![[PF-P2-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-101]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-102]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-103]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-104]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-105]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-106]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-107]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-108]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-109]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-118]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P2-MENU-110]]

![[PF-P2-MENU-111]]

![[PF-P2-MENU-112]]

![[PF-P2-MENU-113]]

![[PF-P2-MENU-114]]

![[PF-P2-MENU-115]]

![[PF-P2-MENU-116]]

![[PF-P2-MENU-117]]

![[PF-P2-MENU-119]]

![[PF-P2-MENU-120]]

## Audit 2026-12-22: FoodPhotoField button width (uncommitted diff)

**Verdict: PASS.** No bug. The photo button is now 160dp wide, equal to the preview, in the food form and the store form. flutter test (merchant_menu and merchant_store): 193 passed, 0 failed. One Low wishlist item: the test does not assert button height.

- [PF-P2-MENU-121](PF-P2-MENU-121.md): button matches the preview (verified)
- [PF-P2-MENU-122](PF-P2-MENU-122.md): related suites pass (verified)
- [PF-P2-MENU-123](PF-P2-MENU-123.md): width test skips height (wishlist, Low)
