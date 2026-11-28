---
phase: "P1"
module: "CORE"
date: "2026-11-28"
auditor: Ian
bugs: 1
wishlists: 4
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Core (app)

> [!tldr] Executive Summary
> Verdict: FAIL. The Flutter app foundation is in good shape: `flutter analyze` is clean for the app and Widgetbook, 200 of 200 tests pass, role redirects and release-build picker gating are correct, and the design rules are largely met. One must-fix bug: the main Android manifest lacks the INTERNET permission, so release builds cannot reach the API (SF-P1-CORE-001). Three should-fix items cover raw `Colors.*` outside tokens, the dev picker route always being compiled in with the release path untested at app level, and screen-reader labelling of the above-position text field label. Scope: `git diff 92bf96b..HEAD -- app brand`. Backend not audited.

> [!check] 2026-11-28 Re-Audit (commit 1ab4d89)
> Verdict: PASS. All four open items (SF-P1-CORE-001 to 004) are fixed and closed, no regressions found. `flutter analyze` is clean for app and Widgetbook, 204 of 204 tests pass (up from 200), and a re-grep finds no raw Colors.*, fontSize or Color literals outside the token files. Sign-off left blank.

> [!check] 2026-11-28 Delta Re-Audit (commit 05691fc, impeccable audit P1)
> Verdict: PASS. SfOrderCard now wraps the status badge below the order code instead of ellipsizing the code (`sf_order_card.dart:57-73`); normal-width layout, tap target and semantics are unchanged. `flutter analyze` clean for app and Widgetbook, 224 of 224 app tests pass (up from 204, 20 new). Screenshots at 1.3x and 2.0x dark show the code intact. Residual Low wishlist SF-P1-CORE-005: at 2.0x the code wraps as `#DEMO-104`/`2` and the time label ellipsizes. Sign-off left blank.

## Overall List
![[QA-SF-P1-APP-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[QA-SF-P1-APP-01]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[QA-SF-P1-APP-02]]
![[QA-SF-P1-APP-03]]
![[QA-SF-P1-APP-04]]
![[QA-SF-P1-APP-10]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[QA-SF-P1-APP-05]]
![[QA-SF-P1-APP-06]]
![[QA-SF-P1-APP-07]]
![[QA-SF-P1-APP-08]]
![[QA-SF-P1-APP-09]]
