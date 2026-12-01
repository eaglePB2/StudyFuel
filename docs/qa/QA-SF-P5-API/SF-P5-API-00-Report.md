---
phase: "P5"
module: "API"
date: "2026-12-01"
auditor: Ian
bugs: 0
wishlists: 5
passes: 11
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P5 Orders — Orders API

> [!tldr] Executive Summary
> Audit 2026-12-01 of the uncommitted backend diff against docs/api/orders-v1.md. Re-audit: verdict PASS, no open bugs. The one bug found (SF-P5-ORDR-001, the migration backfill skipping rows beyond 1000 paid orders) is fixed with chunkById(500) and a 2500-row test, and is Closed. Everything else matches the contract: scopes, ordering, pagination 15, items_summary, item_count, reviewer privacy, can_rate, token only while active, status_times, error codes and 404/422 ordering, 20/min throttle, token minted in the capture transaction and idempotent, rating upsert under the food row lock with hidden ratings excluded, no N+1, dev command forward-only and local/testing only, P4 behaviour unchanged. Capture returning 200 for paid-or-later is judged correct. 513 Pest tests pass. Delta re-audit (dev-only HTTP hook POST /dev/orders/{code}/advance): PASS, 513 tests pass; guard and production absence verified by a route:list subprocess test, logic shared with the command; two new Low wishlists (ORDR-011 HTML 404 for a malformed code contradicts the doc, ORDR-012 misplaced docblock). Five Low wishlists remain open (ORDR-002, ORDR-003, ORDR-011, ORDR-012, FOOD-001); no shortcut: markers, so no debt.

## Overall List
![[SF-P5-API-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P5-ORDR-001]] (Closed in re-audit)

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P5-ORDR-002]]
![[SF-P5-ORDR-003]]
![[SF-P5-FOOD-001]]
![[SF-P5-ORDR-011]]
![[SF-P5-ORDR-012]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P5-ORDR-004]]
![[SF-P5-ORDR-005]]
![[SF-P5-ORDR-006]]
![[SF-P5-ORDR-007]]
![[SF-P5-ORDR-008]]
![[SF-P5-ORDR-009]]
![[SF-P5-ORDR-010]]
![[SF-P5-FOOD-002]]
![[SF-P5-FOOD-003]]
![[SF-P5-ORDR-013]]
![[SF-P5-ORDR-014]]
