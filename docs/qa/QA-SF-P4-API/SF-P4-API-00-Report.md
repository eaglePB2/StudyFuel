---
phase: "P4"
module: "API"
date: "2026-12-01"
auditor: Ian
bugs: 0
wishlists: 9
passes: 10
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Checkout API

> [!tldr] Executive Summary
> Audit 2026-12-01 of the uncommitted backend diff against docs/api/checkout-v1.md (unchanged; app/ untouched). Verdict PASS: no open bugs. Every endpoint, status code, error code and response shape matches the contract; order rules, closing_soon boundary (exactly 30:00 left is allowed), lazy expiry, cancelling of other pending orders, capture locking, stock re-check before the gateway call, idempotent capture, decline/502/out_of_stock handling, access rules, 10/min throttle, config keys, dev-route condition and migration constraints are all correct and tested with concrete assertions. 360 Pest tests pass; Pint passes. Nine wishlists: the two Medium ones concern real PayPal behaviour that could not be verified offline (capture response shape, SF-P4-CHKO-001) and the rare paid-but-rolled-back window (SF-P4-CHKO-002, a cheap mitigation exists); the Host-header risk (SF-P4-CHKO-004) only lets a caller redirect their own PayPal return and is Low.

## Overall List
![[SF-P4-API-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None. No open bugs.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P4-CHKO-001]]
![[SF-P4-CHKO-002]]
![[SF-P4-CHKO-003]]
![[SF-P4-CHKO-004]]
![[SF-P4-CHKO-005]]
![[SF-P4-CHKO-006]]
![[SF-P4-CART-007]]
![[SF-P4-CHKO-008]]
![[SF-P4-CHKO-009]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P4-CART-010]]
![[SF-P4-CART-011]]
![[SF-P4-CHKO-012]]
![[SF-P4-CHKO-013]]
![[SF-P4-CHKO-014]]
![[SF-P4-CHKO-015]]
![[SF-P4-CHKO-016]]
![[SF-P4-CHKO-017]]
![[SF-P4-CHKO-018]]
![[SF-P4-CART-019]]
