---
phase: "P3"
module: "STOR"
date: "2026-12-03"
auditor: Ian
bugs: 0
wishlists: 5
passes: 9
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# PF-P3 Store — Store API

> [!tldr] Executive Summary
> Verdict: PASS (audit 2026-12-03, uncommitted working tree against docs/api/partner-store-v1.md). Every contract rule is implemented and tested: access and own-shop scope, PATCH rules with bail/string, hours rules with hours.N.field keys replaced in one transaction, image endpoints (800 px, /media allowlist foods|merchants, other dirs 404), pause semantics with expiry and no-op resume, minutes validation, throttles. is_open_now is hours-open AND NOT paused in its single computation (MerchantBrowse.php:44) that feeds list, detail, food, quote and Store; MerchantSummary carries is_paused and paused_until; merchant_paused blocks quote and create after merchant_closed and before closing_soon; capture is untouched and a test proves it succeeds after a pause. Mass assignment is safe. The MenuImageTest case removed is justified. Full suite 982 passed. No Bugs. Five Wishlist items: empty-string minutes pauses indefinitely instead of 422 (Medium), no unique index on merchants.name (judged Low: needs a same-instant clash between two stalls, cosmetic result), NUL byte truncation (Low), browse-v1 and checkout-v1 docs not updated (Low), throttle test only checks the middleware name and the three writes share one bucket (Low).

## Overall List
![[PF-P3-API-00-_Overview.base]]

---

<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[PF-P3-STOR-001]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-002]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-003]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-004]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-005]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P3-STOR-006]]

![[PF-P3-STOR-007]]

![[PF-P3-STOR-008]]

![[PF-P3-STOR-009]]

![[PF-P3-STOR-010]]

![[PF-P3-STOR-011]]

![[PF-P3-STOR-012]]

![[PF-P3-STOR-013]]

![[PF-P3-STOR-014]]

