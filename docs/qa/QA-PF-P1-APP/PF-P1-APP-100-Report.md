---
phase: "P1"
module: "Orders (ORDR, PROF)"
date: "2026-12-02"
auditor: Ian
bugs: 0
wishlists: 7
passes: 11
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P1 Orders — Orders App

> [!tldr] Executive Summary
> **Verdict: PASS. No open bugs. flutter analyze: no issues. flutter test in app/: 1169 passed, 0 failed (re-audit 2026-12-02 after the ORDR-101 fix; was 1167). The stall Orders app follows docs/api/partner-orders-v1.md: endpoints, bodies, the code sent without SF-, the studyfuel:pickup: prefix, 404 and 422 handling; scanner, typed code and integration test share handoverSubmitProvider. Polling is 15 s, lifecycle-aware and stops when the tab is hidden or the scanner is open; the alert diff is silent on first load, honours mute, keeps its baseline across errors and resets on dispose; the advance button blocks double taps and a 422 invalid_transition refreshes; the router refresh fix is intact; the merchant profile hides stats and FAQ and uses merchant routes; the camera permission and denial paths never leave the cook stuck; the sound is original (CC0, generator committed); no secrets, no legacy copying. Seven wishlist items, six open (ORDR-101, failed polls were silent, is fixed and closed on re-audit; the offline banner now shows). The integration test partner_orders_flow_test.dart was read against the contract and looks correct but was not run (backend not merged). Not run: device and TalkBack tests, Widgetbook Playwright spec. ponytail-review second pass done (candidates confirmed by hand); ponytail-debt ledger in ORDR-105: 3 markers, 2 with no trigger.**

## Overall List
![[PF-P1-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[PF-P1-ORDR-101]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-102]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-103]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-104]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-105]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-106]]

<div style="page-break-before: always;"></div>

![[PF-P1-ORDR-107]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P1-ORDR-108]]

![[PF-P1-ORDR-109]]

![[PF-P1-ORDR-110]]

![[PF-P1-ORDR-111]]

![[PF-P1-ORDR-112]]

![[PF-P1-ORDR-113]]

![[PF-P1-ORDR-114]]

![[PF-P1-ORDR-115]]

![[PF-P1-ORDR-116]]

![[PF-P1-PROF-101]]

![[PF-P1-PROF-102]]
