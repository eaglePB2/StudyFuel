---
phase: "P1"
module: "CORE"
date: "2026-12-16"
auditor: Ian
bugs: 0
wishlists: 12
passes: 12
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Brand theming (SVG, AdminFuel, PartnerFuel)

> [!tldr] Executive Summary
> Audit 2026-12-16 of `git diff 4d31ec5..HEAD` (3 commits, three tickets: SF-P1 brand SVGs, AF-P1 AdminFuel branding, PF-P1 PartnerFuel violet theme): verdict PASS, no open Bug. All 12 traced SVGs plus the two backend copies are pure vector with title, tight viewBox, no background and valid gradients (054); `compare.png` exists (055). Student screens are unchanged: the scope is on only for `UserRole.merchant`, always builds a `Theme`, and `app/android`, `app/assets`, `app/ios` have no diff (056). Every contrast figure in the README and code comments recomputes correctly, apart from one rounded "8+" (057, 113). Status and error colours are pinned identical across roles (PF-P1-CORE-002); coral and red appear in no UI code (003); Filament keeps its own danger red and its logo files exist (AF-P1-CORE-116). Nine Low/Medium wishlists: doc drift (050, 113), whole-session watch in `app.dart` (051), no remount test for the scope (052), blue-grey secondary colours left in the partner theme (053), a weak background assertion in BrandingTest (112), unused `studyfuel-mark-dark.svg` (114, note only), cyan wordmark on a white light-mode topbar (115). Open item PF-P1-CORE-001 (known and accepted): the PartnerFuel wordmark is not in the partner shell header because `flutter_svg` needs the PO's approval; not a fail.
>
> Tests: `flutter analyze` no issues; `flutter test test/core/theme` 122 passed; Pest `--filter=Branding` 3 passed (23 assertions). Full suites (1695 Flutter, 197 admin) were run earlier by the parent, not by me. Axe: the e2e-tester spec `e2e/admin/af-p1-brand.spec.ts` covers the login and dashboard screens; I did not rerun it and did not run the stack in parallel. ponytail-review second pass (diff over 200 lines) on `tools/brand_trace.py`, `app.dart`, `partner_theme_scope.dart` produced one confirmed item (051).
>
> **Re-audit 2026-12-16 of `d9485ad` (flutter_svg, `SfBrandLogo`): PASS, no open Bug.** PF-P1-CORE-001 (wordmark gap) is fixed and closed: the merchant AppBar now shows the PartnerFuel wordmark with header semantics "PartnerFuel orders" (005). No brand text logo is left in `app/lib` (004); launcher icons and native resources are untouched and the new splash mark has the same bbox and a 0.03 mean alpha difference (007); the SVGs are declared and render (009); merchant-only and student-only logo tests are meaningful (011). Three Low wishlists: no semantics test (006), `xml` transitive downgrade 7.1.0 to 7.0.1 and diverging Widgetbook lock (008), app SVGs not byte copies of `brand/svg` (010). Tests: `flutter analyze` no issues; targeted `flutter test` (brand logo, form scaffold, merchant shell, home, login, core/theme) 185 passed, 0 failed. Full suite not rerun by me (parent reports 1701 passed).

## Overall List
![[SF-P1-BRAND-00-_Overview.base]]


---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[PF-P1-CORE-001]]
![[SF-P1-CORE-050]]
![[SF-P1-CORE-051]]
![[SF-P1-CORE-052]]
![[SF-P1-CORE-053]]
![[AF-P1-CORE-112]]
![[AF-P1-CORE-113]]
![[AF-P1-CORE-114]]
![[AF-P1-CORE-115]]
![[PF-P1-CORE-006]]
![[PF-P1-CORE-008]]
![[PF-P1-CORE-010]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-054]]
![[SF-P1-CORE-055]]
![[SF-P1-CORE-056]]
![[SF-P1-CORE-057]]
![[PF-P1-CORE-002]]
![[PF-P1-CORE-003]]
![[AF-P1-CORE-116]]
![[PF-P1-CORE-004]]
![[PF-P1-CORE-005]]
![[PF-P1-CORE-007]]
![[PF-P1-CORE-009]]
![[PF-P1-CORE-011]]
