---
phase: "P1"
module: "Foundation (CORE) + backend sweep 3 items"
date: "2026-12-13"
auditor: Ian
bugs: 0
wishlists: 7
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Wishlist sweep 3 backend

> [!tldr] Executive Summary
> **Verdict: PASS.** Diff `1671ba7..HEAD` (fa3886f, c868187, 704340f, 25e633b, 081bfc6; 22 files, backend plus compose and docs) fixes SF-P6-PROF-003 (cookie-login password change, all personal tokens revoked, documented), SF-P2-AUTH-007 (concurrent duplicate register is the same 422; the other two points were already fixed, nothing left), SF-P4-CHKO-009 (student row locked inside the order transaction, `uncaptured()` rule untouched), PF-P2-MENU-012 and PF-P3-STOR-003 (new `NoControlCharacters` rule on food, shop, register, login, profile and browse q) and QA-SF-P1-02 (ports bound to 127.0.0.1). All six findings are re-audited as Fixed with commit SHAs, and docs/api lines match the behaviour. No Bug. Seven Wishlist items: invalid UTF-8 and a NUL password still give 500 on unauthenticated routes (Medium, SF-P1-CORE-037); rule duplication and Unicode gaps (SF-P1-CORE-038); stale LAN-IP advice in app/README.md (SF-P1-CORE-039); the order lock is held during the PayPal call and its test is weak (SF-P1-CORE-040); a pasted tab in app search now shows an error (SF-P1-CORE-041); and two test-quality items on main: a flaky test (PF-P2-MENU-121, 1 in 50 chance per dataset, probable cause stock factory) and a test-isolation smell (PF-P3-STOR-114). This branch's own full s3b run (1423 passed, 6099 assertions, 0 failed, builder) did not reproduce the flaky test. QA ran the related files (ControlCharactersTest, RegisterTest, ProfileTest, CreateOrderTest: 89 passed; MenuAccessTest: 55 passed). Not run: the full suite, a real two-connection race, a device or emulator. No UI changed, so no axe run.

## Overall List
![[QA-SF-P1-SWEEP3-P00-_Overview.base]]

---

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-037]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-038]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-039]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-040]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-041]]

<div style="page-break-before: always;"></div>

![[PF-P2-MENU-121]]

<div style="page-break-before: always;"></div>

![[PF-P3-STOR-114]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[QA-SF-P1-SWEEP3-P01]]

![[QA-SF-P1-SWEEP3-P02]]

![[QA-SF-P1-SWEEP3-P03]]

![[QA-SF-P1-SWEEP3-P04]]

![[QA-SF-P1-SWEEP3-P05]]

---

## Re-audit 2026-12-13 (cd5e9c4, 005c9a1)

> [!check] Verdict: PASS (unchanged). No Bug, no new item.
> - **SF-P1-CORE-041: Fixed** by cd5e9c4. The server now accepts tab, CR and LF in browse `q` and searches them as spaces (FoodIndexRequest.php:22, Browse/FoodController.php:20); NUL, bell and DEL still 422; other stored fields still reject tabs; a whitespace-only `q` is still unfiltered; docs/api/browse-v1.md:57 matches. The fix is server-side, so the app needs no change.
> - **SF-P1-CORE-039: Fixed** by 005c9a1. app/README.md:22-25 now uses `adb reverse` and `localhost`, matching README.md:13-14.
> - **Tests (s3b stack):** ControlCharactersTest 21 passed (90 assertions); tests/Feature/Browse 97 passed (318 assertions); 0 failed. Not run: the full suite, a device.
> - **Still open:** 5 Wishlist items (SF-P1-CORE-037, 038, 040, PF-P2-MENU-121, PF-P3-STOR-114). Merchant app search (Partner/FoodIndexRequest.php:14) still rejects a pasted tab; covered by SF-P1-CORE-038.
> - **ID rename:** this sweep's findings were renumbered 037 to 041 (were 026 to 030) because claude/demo-footage-4c8269 already uses 026 to 036.
