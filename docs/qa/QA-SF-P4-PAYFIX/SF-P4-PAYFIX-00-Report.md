---
phase: "P4"
module: "CHKO"
date: "2026-12-17"
auditor: Ian
bugs: 0
wishlists: 5
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P4 Cart & Checkout — Payment fixes

> [!tldr] Executive Summary
> Audit 2026-12-17 of the uncommitted payment fixes (19 files, branch claude/payments-fixes-84cc9d): automatic Stripe refund for a paid session of a dead order (SF-P4-CHKO-117), MYR 2.00 minimum charge (119), accurate webhook logs (120), provider-neutral admin wording (AF-P3-PAY-110) and the flaky dev-route tests. Initial verdict FAIL: two open bugs. (1) SF-P4-CHKO-126: when the automatic refund fails the webhook still answers 200, so Stripe never retries and the student stays charged; the code comment and both docs claim a retry that does not happen. (2) SF-P4-CHKO-127: the app has no mapping for payment_refunded or amount_too_small and shows "Your cart isn't valid", so a refunded student may pay again. The core refund path is sound: order-row lock, refund idempotency key, no refund for paid or admin-refunded orders, PayPal and fake unaffected, no deadlock found. The interface change is deliberate (supersedes CHKO-124). Tests were not run by QA (host overloaded, no Docker by order); results (71 targeted passed, full serial run pending) are the task session's. The admin e2e spec was not re-run (no node_modules, install needs PO approval): AF-P3-PAY-111.

> Re-audit 2026-12-17: SF-P4-CHKO-126 (webhook now 503 when charged and not refunded) and SF-P4-CHKO-127 (app maps both new codes) are Fixed and Closed; AF-P3-PAY-111 is Closed (e2e 6/6 run by the task session, spec header column fixed). SF-P4-CHKO-129 is half fixed. Verdict now PASS. Flutter tests were not run and none cover the new codes (new Wishlist SF-P4-CHKO-138). Task session reports full serial Pest 1528 passed, 1 unrelated flaky failure (DashboardDemoSeederTest).

## Overall List
![[SF-P4-PAYFIX-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None open. Both earlier bugs are fixed and closed:
![[SF-P4-CHKO-126]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-127]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P4-CHKO-128]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-129]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-130]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-131]]

<div style="page-break-before: always;"></div>

![[AF-P3-PAY-111]]

<div style="page-break-before: always;"></div>

![[SF-P4-CHKO-138]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P4-CHKO-132]]
![[SF-P4-CHKO-133]]
![[SF-P4-CHKO-134]]
![[SF-P4-CHKO-135]]
![[SF-P4-CHKO-136]]
![[SF-P4-CHKO-137]]
