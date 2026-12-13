---
phase: "P3"
module: "CORE"
date: "2026-12-13"
auditor: Ian
bugs: 0
wishlists: 2
passes: 3
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P3 Browse — Food and stall photos

> [!tldr] Executive Summary
> **Verdict: PASS (re-audit 2026-12-13).** Fix commit 22a94e4 closes SF-P3-CORE-119 (hero decode now uses the fit policy, so photos keep their aspect ratio) and SF-P3-CORE-120; SF-P3-CORE-102 is Fixed. SF-P3-CORE-121 stays open by design (Low wishlist). flutter analyze: no issues; flutter test: 1597 passed, 0 failed. No new bugs. Original first-audit summary follows. **Verdict then: FAIL.** Commit 7e0fe5a (18 files, app only) fixes SF-P3-CORE-102: food and stall cards now show `image_url` through a new `SfNetworkImage` (placeholder on null, loading and error; fixed slot; semantics silent; no new dependency; every student card passes the url; Widgetbook has all four states). One Bug: the shared widget decodes with the exact resize policy at both width and height, so in the food details hero (full width x 180, about 2:1) a square upload is stretched instead of cropped (SF-P3-CORE-119, High). The 80x80 list cards are unaffected. Two Low wishlists (stale placeholder comment, duplicated test/Widgetbook fakes). flutter analyze: no issues. flutter test: 1596 passed, 0 failed. ponytail-review second pass run; its one candidate (distortion) confirmed. No axe spec in app (Flutter). SF-P3-CORE-102 stayed Open until the hero was fixed and re-audited.

## Overall List
![[QA-SF-P3-PHOTOS-P00-_Overview.base]]

---

## 🔴 1. Critical Bugs

<div style="page-break-before: always;"></div>

![[SF-P3-CORE-119]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[SF-P3-CORE-120]]

![[SF-P3-CORE-121]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[SF-P3-CORE-122]]

![[SF-P3-CORE-123]]

![[SF-P3-CORE-124]]

## Re-audit 2026-12-13

- SF-P3-CORE-119: Fixed (`sf_network_image.dart:74-84`, test `sf_network_image_test.dart:87-118`).
- SF-P3-CORE-120: Fixed (`sf_image_placeholder.dart:5-6`).
- SF-P3-CORE-121: Still open, Low wishlist, not blocking.
- SF-P3-CORE-102 (`QA-SF-P3-APP`): Fixed.
- New: SF-P3-CORE-124 (Verified).
- Tests: analyze clean, 1597 passed, 0 failed.
