---
phase: "P7"
module: "SLOT"
date: "2026-12-15"
auditor: Ian
bugs: 0
wishlists: 11
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P7 Pickup slots — Slots

> [!tldr] Executive Summary
> Audit 2026-12-15 of `git diff main...HEAD` (backend, app, docs) on claude/sf-p7-slots-68c588, covering student SF-P7, partner PF-P5 and admin AF-P5 against docs/api/pickup-slots-v1.md. Verdict PASS, no open bugs. Server rules hold: grid in the config time zone stored as UTC, capacity count by status, merchant lock taken after the student lock on create and after the order lock on capture (no cycle found), a failed slot on create rolls back the cancelling of the student's other pending orders, a failed slot at capture fails the order before the gateway (no charge), and an order with a capture_id is never touched (sweep 2). Flutter clears a slot dropped by a new quote, shows the slot_unavailable banners and never re-sorts. Tests: Pest full 1477 passed, flutter analyze 0, flutter test 1633 passed (supplied by the caller); I re-ran Pest PickupSlots: 45 passed. Axe was not re-run (no e2e results supplied, p7 app container unhealthy). Eleven wishlists (SF-P7-SLOT-001 to 010 and AF-P5-SLOT-001), two Medium: the merchant row lock held across the gateway call (SF-P7-SLOT-001) and slot labels in device time zone (SF-P7-SLOT-002). Finding IDs use SF-P7-SLOT, PF-P5-SLOT and AF-P5-SLOT.

## Overall List
![[SF-P7-SLOT-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P7-SLOT-001]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-002]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-003]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-004]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-005]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-006]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-007]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-008]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-009]]

<div style="page-break-before: always;"></div>

![[SF-P7-SLOT-010]]

<div style="page-break-before: always;"></div>

![[AF-P5-SLOT-001]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P7-SLOT-011]]

![[SF-P7-SLOT-012]]

![[SF-P7-SLOT-013]]

![[SF-P7-SLOT-014]]

![[PF-P5-SLOT-001]]

![[AF-P5-SLOT-002]]
