---
phase: "P3"
module: "Orders (ORDR, PAY)"
date: "2026-12-09"
auditor: Ian
bugs: 0
wishlists: 5
passes: 9
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# AF-P3 Orders — Orders

> [!tldr] Executive Summary
> Audit of commit 4895ac5 (git diff aa2fe73..HEAD) against docs/admin/af-p3-orders.md. Verdict PASS: no open Bug. Refund service (lock, refusal, one refund per order, gateway failure changes nothing), restock only from paid with soft-deleted foods, PayPal request shape and idempotency key, handover and advance refusal (generic 404), API fields against docs/api, partner dashboard exclusion, Orders screen filters and campus-time paid-at range, no N+1, no placeholder dashes, CSV columns and escaping, migration and capture_id backfill, and the student mail all match the spec. Every Pest item in the spec's Tests list has a test. The ponytail-review second pass raised no must-fix candidate. Wishlists: no axe coverage yet (CORE-001), the Refund button is hidden without a reason when a paid order has no capture id (PAY-002), profile collected count drops refunded orders (ORDR-003), ready_at still sent for refunded orders (ORDR-004), lossy down() migration shortcut (CORE-005). Tests: targeted run of tests/Feature/Orders, OrdersScreenTest, OrdersAccessTest, AuditLogTest and CsvExportTest, 237 passed, 0 failed (the full suite, 1340 passed, was run earlier by the caller and not repeated). Not checked: browser rendering, axe, the Flutter app, a live PayPal sandbox call.

## Overall List
![[AF-P3-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs

None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[AF-P3-CORE-001]]

<div style="page-break-before: always;"></div>

![[AF-P3-PAY-002]]

<div style="page-break-before: always;"></div>

![[AF-P3-ORDR-003]]

<div style="page-break-before: always;"></div>

![[AF-P3-ORDR-004]]

<div style="page-break-before: always;"></div>

![[AF-P3-CORE-005]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[AF-P3-PAY-101]]
![[AF-P3-PAY-102]]
![[AF-P3-PAY-103]]
![[AF-P3-ORDR-104]]
![[AF-P3-ORDR-105]]
![[AF-P3-ORDR-106]]
![[AF-P3-ORDR-107]]
![[AF-P3-ORDR-108]]
![[AF-P3-PAY-109]]
