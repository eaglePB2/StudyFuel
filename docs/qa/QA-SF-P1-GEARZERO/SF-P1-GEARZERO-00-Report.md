---
phase: "P1"
module: "CORE"
date: "2026-12-18"
auditor: Ian
bugs: 0
wishlists: 3
passes: 3
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Core

> [!tldr] Executive Summary
> Re-audit 2026-12-18: Verdict PASS. SF-P1-CORE-065 fixed (`tools/brand_finish.py:88`, second run verified in a scratch copy with the real font: no crash, wordmarks unchanged), SF-P1-CORE-067 fixed (README wording). SF-P1-CORE-066 stays Wishlist. SF-P1-CORE-068 is an accepted open item (PO decision: Playwright spec not re-run; AdminFuel goldens `logo-login-light/dark`, `logo-topbar-light/dark`, probably `login-light/dark`, `dashboard-light/dark`, to regenerate after merge).
>
> Original audit: 2026-12-18 of the uncommitted diff in worktree `gearzero-wordmark-dfc6ff`: the three one-line wordmarks lettered in Gearzero as outlines (`tools/brand_lettering.py`, called from `tools/brand_finish.py`), README licence section, `tools/brand_compare.html`, `compare.png`. Initial verdict FAIL, one Bug. SF-P1-CORE-065 (Medium): `brand_finish.py` crashes with ZeroDivisionError on a second run (`tools/brand_finish.py:67`) because the lettered StudyFuel reference no longer matches the ribbon regex; this undoes the idempotency closed in SF-P1-CORE-060. Verified: all 12 wordmark-line files keep HEAD's ribbon paths, gradients and colours and contain no font name, `<text>` or `.otf` (069); viewBoxes fit letters and ribbons with 4 px padding, variants regenerate byte-identically and copies are identical (070); 24 Flutter brand tests pass (071). Wishlist: kerning reader ignores extension lookups and the `kern` feature tag, unverifiable without the font (066); README claims diploma use is covered by the free licence (067, the required licence and commercial-use statements are correct); AdminFuel Playwright spec not run and its logo goldens (`logo-login-*`, `logo-topbar-*`, probably `login-*`, `dashboard-*`) need regeneration after install and a stack (068, open item).
>
> Tests: Flutter `sf_brand_logo_test.dart` + `brand_assets_test.dart` 24 passed, 0 failed (run by me). Playwright `af-p1-brand.spec.ts` and its axe tests not run. Python checks ran in a scratch copy, not in the repo. Letter rendering and the Gearzero A without crossbar were not eyeballed (font not available). Diff is mostly SVG; second pass done by hand on the two Python tools. No `shortcut:` comments.

## Overall List
![[SF-P1-GEARZERO-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs (all closed)
![[SF-P1-CORE-065]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-066]]
![[SF-P1-CORE-067]]
![[SF-P1-CORE-068]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-069]]
![[SF-P1-CORE-070]]
![[SF-P1-CORE-071]]
