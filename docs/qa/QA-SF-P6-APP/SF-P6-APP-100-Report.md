---
phase: "P6"
module: "Profile (PROF, FAQ)"
date: "2026-12-22"
auditor: Ian
bugs: 0
wishlists: 7
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P6 Profile & Support — Profile App

> [!tldr] Executive Summary
> **Audit 2026-12-22 (uncommitted SfListRow chevron-alignment diff): verdict PASS, no new bugs or wishlists; see SF-P6-PROF-115 (Verification).** **Re-audit 2 (2026-12-02, after the P6 API merge): verdict PASS. New bug SF-P6-PROF-113 (High) found by the emulator integration test and fixed: go_router refreshed on every session change, so profile save or avatar upload flattened the pushed stack and Save never left Edit profile. Fix at app_router.dart:46-49 plus redirectInputsChanged (redirect.dart:47-52) covers every input of redirectFor; regression test proven by reverting the fix; item closed. One new Low wishlist, SF-P6-PROF-114 (avatar router test passes without the fix). flutter analyze clean; flutter test 1061 passed, 0 failed; integration test not re-run by QA.** Re-audit 1: verdict PASS. PROF-101 and PROF-102 fixed and closed (regression tests proven by reverting each fix; flutter analyze clean; flutter test 1054 passed, 0 failed).** Original audit: verdict FAIL (two Medium bugs). The Profile tab, edit profile, change password, photo sheet, Appearance and FAQ follow docs/api/profile-v1.md (unchanged vs the main checkout): correct paths, methods, multipart field avatar, 422 field-error mapping incl. current_password, 204 on password change with the session kept, stats for students only, phone null clears. No secrets, no hardcoded colours, 48dp targets and Semantics are in place, image_picker is limited to 1024 px and adds no Android permission, FAQ copy is fresh and matches orders-v1 and checkout-v1. Two bugs: SF-P6-PROF-101 and SF-P6-PROF-102 use ref after an await without a mounted check, so a dismissed photo sheet or a left Edit profile page leaves the session with the old photo or name although the server saved the change (and the second throws an unhandled StateError). Six wishlists: iOS plist keys missing (PROF-103), missing in-flight tests (PROF-104), no logout confirm (PROF-105), prefs provider borrowed from cart (PROF-106), member-since time zone (PROF-107), placeholder contact address (FAQ-108). flutter analyze clean in app/ and app/widgetbook; flutter test in app/: 1052 passed, 0 failed. Not run: integration_test/profile_flow_test.dart (analyzes clean; backend P6 endpoints not merged, a known limitation), device and TalkBack tests, Widgetbook Playwright spec. ponytail-review second pass done; no shortcut: comments in this diff. Counts in the frontmatter are open items.

## Overall List
![[SF-P6-APP-100-_Overview.base]]

---

## 🔴 1. Critical Bugs
![[SF-P6-PROF-101]]

![[SF-P6-PROF-102]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-113]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P6-PROF-103]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-104]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-105]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-106]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-107]]

<div style="page-break-before: always;"></div>

![[SF-P6-FAQ-108]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-114]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P6-PROF-109]]

![[SF-P6-PROF-110]]

![[SF-P6-FAQ-111]]

![[SF-P6-PROF-112]]

![[SF-P6-PROF-115]]
