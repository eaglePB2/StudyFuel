---
phase: "P2"
module: "AUTH"
date: "2026-11-28"
auditor: Ian
bugs: 2
wishlists: 2
passes: 10
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P2 Auth — Auth App

> [!tldr] Executive Summary
> Verdict PASS (re-audit 2026-11-28). Both bugs are fixed and closed: item 101 (unexpected 2xx body now becomes ApiUnknownException in AuthRepository._send, startup always reaches Try again) and item 102 (403 account_deactivated ends the session in the same interceptor branch as 401, token cleared, one-shot login banner; 403 email_unverified keeps the session). No regressions found. analyze (app and widgetbook) clean, 476 tests pass. Wishlist item 103 (code-input semantics) was fixed afterwards and closed; 104 and 105 remain open (resend lock, import cycle).

## Overall List
![[SF-P2-AUTH-100-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P2-AUTH-101]]
![[SF-P2-AUTH-102]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P2-AUTH-103]]
![[SF-P2-AUTH-104]]
![[SF-P2-AUTH-105]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P2-AUTH-106]]
![[SF-P2-AUTH-107]]
![[SF-P2-AUTH-108]]
![[SF-P2-AUTH-109]]
![[SF-P2-AUTH-110]]
![[SF-P2-AUTH-111]]
![[SF-P2-AUTH-112]]
![[SF-P2-AUTH-113]]
![[SF-P2-AUTH-114]]
