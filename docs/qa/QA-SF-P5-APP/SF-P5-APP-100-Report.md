---
phase: "P5"
module: "Orders (ORDR, FOOD)"
date: "2026-12-01"
auditor: Ian
bugs: 0
wishlists: 8
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P5 Orders — Orders app

> [!tldr] Executive Summary
> **Delta re-audit 2026-12-01 (fixes for ORDR-101, 102, 105): verdict PASS.** SF-P5-ORDR-101 is fixed: unpaid statuses, cancelled included, parse to null through OrderStatus.tryParseFulfilment, so the details screen shows not-found, the list drops the row and the timeline no longer works off cancelled; P4 checkout is unaffected (SF-P5-ORDR-116). SF-P5-ORDR-102 is fixed with a sequence counter on the detail notifier (test added). SF-P5-ORDR-105 is half fixed: the poll now re-fetches every loaded page in place and fails silently, but on an empty error list the poll still switches to the loading skeleton, so it stays open (Low). One new Low wishlist, SF-P5-ORDR-115: a poll tick during loadMore or after a load-more error falls back to refresh and drops the extra pages. flutter analyze is clean in app/ and app/widgetbook; flutter test in app/: 977 passed, 0 failed. Not run: integration_test, device tests, Widgetbook Playwright spec. Eight wishlists remain open.
>
> Previous audit 2026-12-01: verdict FAIL (one Medium bug).** The Orders tab, order details, pickup QR, rating and food reviews meet the orders-v1 contract and the task spec, with clean polling, good token handling, and sound pagination. One bug is open: SF-P5-ORDR-101, an order with status cancelled (reachable only by a typed link) renders a fully completed timeline because OrderStatus.tryParse still accepts cancelled. Eight wishlists: a stale-response race on the detail reload (ORDR-102), the silent poll-failure shortcut (ORDR-103), no Cancel when editing a rating (ORDR-104), poll resets pagination and flashes the error view (ORDR-105), segment switch discards the list (ORDR-106), timeline current step not announced (ORDR-107), cleared comment omits the field (ORDR-108), and the Reviews-at-end deviation, judged acceptable (FOOD-109). flutter analyze is clean in app/ and app/widgetbook; flutter test in app/: 969 passed, 0 failed. Not run: integration_test/orders_flow_test.dart (analyzes clean; backend unmerged), device tests, Widgetbook Playwright spec. Counts in the frontmatter are open items.

## Overall List
![[SF-P5-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs
![[SF-P5-ORDR-101]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P5-ORDR-102]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-103]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-104]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-105]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-106]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-107]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-108]]

<div style="page-break-before: always;"></div>

![[SF-P5-FOOD-109]]

<div style="page-break-before: always;"></div>

![[SF-P5-ORDR-115]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P5-ORDR-110]]

![[SF-P5-ORDR-111]]

![[SF-P5-ORDR-112]]

![[SF-P5-ORDR-113]]

![[SF-P5-FOOD-114]]

![[SF-P5-ORDR-116]]
