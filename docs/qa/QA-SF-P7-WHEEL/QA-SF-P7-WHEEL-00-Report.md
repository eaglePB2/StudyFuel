---
phase: "P7"
module: "SLOT"
date: "2026-12-17"
auditor: Ian
bugs: 0
wishlists: 0
passes: 3
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P7 Pickup slots — Wheel picker

> [!tldr] Executive Summary
> **Re-audit 2026-12-17: PASS.** Item 01 and wishlist 02 are fixed and closed (`didUpdateWidget` re-seek with post-frame jump, 9 new tests; wheel, checkout and cart suites: 224 passed). Original audit follows. Audit 2026-12-17 of the uncommitted diff replacing `SfSlotGrid`/`SfSlotTile` with `SfSlotWheel` in checkout "Pick a time" (plus the cart/checkout amount alignment, tracked as SF-P4-CHKO-116). Verdict FAIL on one Medium bug: when the slot list refreshes with nothing chosen (for example the chosen slot became full), the wheel stays centred on a now-full row, because `didUpdateWidget` only reacts to `selected` (01, confirmed with a temporary widget test). Drag, tap, tie-to-later-time, all-full, one slot, empty list, semantics with increase/decrease, 200% text, reduced motion, dark theme and the controller disposal are correct (03-05). One Medium wishlist: tests do not cover prop changes (02). Tests: 57 passed in sf_slot_wheel, pickup_slots, checkout_screen and cart_screen tests; flutter analyze and the full suite (1710) were run by the parent. Integration tests were updated but not run (no emulator). No axe spec exists for Flutter screens. No refactor and no `shortcut:` comments.

## Overall List
![[QA-SF-P7-WHEEL-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs

<div style="page-break-before: always;"></div>

![[QA-SF-P7-WHEEL-01]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

<div style="page-break-before: always;"></div>

![[QA-SF-P7-WHEEL-02]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[QA-SF-P7-WHEEL-03]]

![[QA-SF-P7-WHEEL-04]]

![[QA-SF-P7-WHEEL-05]]
