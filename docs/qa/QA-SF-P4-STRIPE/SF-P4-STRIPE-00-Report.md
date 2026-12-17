---
phase: "P4"
module: "CHKO"
date: "2026-12-16"
auditor: Ian
bugs: 0
wishlists: 4
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Stripe gateway

> [!tldr] Executive Summary
> Audit 2026-12-16 of the uncommitted Stripe Checkout driver beside PayPal. Verdict PASS: no open bugs. The PaymentGateway contract is unchanged; capture pays only on payment_status paid with matching amount, currency and order id; the webhook rejects bad, stale or unsigned requests and every request while the secret is blank, skips CSRF and is throttled; webhook and capture give one payment in either order; the OrderCapture extraction keeps the lock order, slot re-check and stock steps of the old controller; no secret is in app code or stored payloads; the migration is safe both ways. StripeGatewayTest passes 24 tests (122 assertions) in this audit; the builder's full serial run passed 1509. Re-audit 2026-12-17: SF-P4-CHKO-118 (app PayPal labels) is Fixed and Closed; the app strings are provider-neutral, 146 checkout widget tests pass and flutter analyze is clean; verdict stays PASS. Four wishlists remain open: the main one is money taken on Stripe for an order that already expired or was cancelled (SF-P4-CHKO-117, documented known gap, PO decision before live keys); RM 2.00 minimum, a noisy webhook warning and stale PayPal labels are Low. Admin wording item is AF-P3-PAY-110.

## Overall List
![[SF-P4-STRIPE-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None. No open bugs.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P4-CHKO-117]]
![[SF-P4-CHKO-118]]
![[SF-P4-CHKO-119]]
![[SF-P4-CHKO-120]]
![[AF-P3-PAY-110]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P4-CHKO-121]]
![[SF-P4-CHKO-122]]
![[SF-P4-CHKO-123]]
![[SF-P4-CHKO-124]]
![[SF-P4-CHKO-125]]
