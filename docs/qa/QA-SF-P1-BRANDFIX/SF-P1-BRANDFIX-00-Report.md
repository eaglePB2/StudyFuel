---
phase: "P1"
module: "CORE"
date: "2026-12-17"
auditor: Ian
bugs: 0
wishlists: 6
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Brand contrast

> [!tldr] Executive Summary
> Audit 2026-12-17 of the uncommitted combined diff in worktree `brand-contrast-a1f757` (logo contrast variants, label-free marks on one canvas, shared ribbon shape, admin placeholder logo, partner secondary container): verdict FAIL, one open Bug. AF-P1-CORE-117 (Medium): the four Playwright screenshot baselines in `e2e/admin/af-p1-brand.spec.ts-snapshots/` are byte-identical to HEAD and still show the old bright-cyan logo; they were not regenerated, and the 1% pixel tolerance is larger than the logo, so the spec passes without proving the new logo renders. Everything else holds. `SfBrandLogo` selects the `-on-dark` file from theme brightness and every asset loads (061); `brand_variants.py` is idempotent, all copies are byte-identical, and every deleted file is unreferenced (062); marks share one viewBox and the ribbons are StudyFuel's paths (063); Filament light and dark logo config and files are right (119); the partner secondary container is violet, student and status colours untouched (PF-P1-CORE-012, Fixed). Five Wishlists: README has two wrong ratios, red on white is 3.66 not 3.51 and coral is 3.11 white / 2.98 on `#FAFAFC` not 2.98 / 2.85 (059); StudyFuel green 1.69:1 and PartnerFuel coral 2.98:1 on the light theme, left open by the builder for the PO (058, PF-P1-CORE-013); `brand_finish.py` crashes if run twice (060); BrandingTest names gray-800 but tests gray-900 and checks flat fills only (118).
>
> Re-audit 2026-12-17: verdict PASS, no open Bug. AF-P1-CORE-117 fixed (8 baselines incl. tight logo shots), 059 README ratios corrected, 060 brand_finish idempotent (run twice: "already done"), 118 comment corrected. Open by design for the PO: SF-P1-CORE-058, PF-P1-CORE-013 (Wishlist). Rerun of `brand_variants.py` and `brand_finish.py`: working-tree hash unchanged. Playwright 7 passed is parent-reported, not rerun.
>
> Tests: `cd app && flutter test test/core` 634 passed, 0 failed (run by me). `python tools/brand_variants.py` rerun: no file changed. Parent-reported and not rerun by me: `flutter analyze` clean, full `flutter test` 1724 passed, Pest Admin 198 / BrandingTest 5 passed, Playwright `af-p1-brand.spec.ts` 7 passed with strict axe, light and dark, no exclusions (no axe violation file change). Not run: `brand_trace.py` (numpy, overwrites files). Diff exceeds 200 lines but is mostly SVG; I did a manual second pass on the Python tools, Dart, PHP and spec instead of invoking `ponytail-review`. No `shortcut:` comments.

## Overall List
![[SF-P1-BRANDFIX-00-_Overview.base]]


---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[AF-P1-CORE-117]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-058]]
![[PF-P1-CORE-013]]
![[SF-P1-CORE-059]]
![[SF-P1-CORE-060]]
![[AF-P1-CORE-118]]
![[SF-P1-CORE-064]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[PF-P1-CORE-012]]
![[SF-P1-CORE-061]]
![[SF-P1-CORE-062]]
![[SF-P1-CORE-063]]
![[AF-P1-CORE-119]]
