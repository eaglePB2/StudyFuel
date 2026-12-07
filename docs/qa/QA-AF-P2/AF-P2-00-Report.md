---
phase: "P2"
module: "Catalogue (SHOP, FOOD, TAG, RATE, FAQ)"
date: "2026-12-07"
auditor: Ian
bugs: 0
wishlists: 6
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# AF-P2 Catalogue — Catalogue

> [!tldr] Executive Summary
> Re-audit 1 (commit 70b496c, 2026-12-07): Verdict PASS. CORE-001 fixed: a HEAD_END style block in AdminPanelProvider.php:28-35 recolours `.fi-ta-placeholder` and `.fi-in-placeholder` (light gray-600 #525252, 7.8:1 on white; dark gray-400 #a1a1a1, 5.4:1 on #2a2a2a). Confirmed on the running stack: the block is in the /admin/login head after the Filament CSS, the selectors match the classes in app.css, and because Filament's rules are in `@layer components` and the hook's block is unlayered, it wins on every page. Every Catalogue placeholder (Shops, Foods, Reviews, tables and View entries) uses these classes. New Verified CORE-106. All six Wishlists stay open (TAG-002 stays a Wishlist). Tests: PanelAccessTest + CsvExportTest 30 passed; Admin filter 214 passed, 1 failed (Partner MenuAccessTest line 25, in a run under load; the file passes alone, 55 passed, so unrelated to this style-only change). Not checked in a browser or with axe.
>
> Verdict was: FAIL (1 open Bug, Medium). Audit of commit 1d0179b against docs/admin/af-p2-catalogue.md. The data model, one visibility rule (no ad-hoc food filter left, CheckoutQuoter included), single refreshRating, one shared Moderation service (reason 5 to 300, audit, mail only when ticked and partner Active, no admin identity), tag merge, FAQ guards, GET /v1/faq (shape, throttle, cache header), partner resource fields and counts, policies, AUDT-003, STUD-006, the local/testing-only demo hook and the docs all match the spec. Open Bug: the new `->placeholder()` cells and View entries render Filament's grey-400/500 placeholder class, the same contrast failure AF-P1-CORE-013 fixed (AF-P2-CORE-001; static, not run in a browser). Ruling on the known gap: the missing Tags "created" column is a Wishlist (TAG-002), not a Bug, because the tags table has no timestamp to show. Other Wishlists: deactivation overwrites an admin's hide reason (SHOP-003), capture does not re-check visibility (CORE-004), pause shows no date (SHOP-005), FAQ race (FAQ-006), no axe coverage yet (CORE-007). Tests: the full suite was reported green (1255 passed); targeted Catalogue and CSV tests were also re-run for this audit.

## Overall List
![[AF-P2-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs

![[AF-P2-CORE-001]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists

![[AF-P2-TAG-002]]

<div style="page-break-before: always;"></div>

![[AF-P2-SHOP-003]]

<div style="page-break-before: always;"></div>

![[AF-P2-CORE-004]]

<div style="page-break-before: always;"></div>

![[AF-P2-SHOP-005]]

<div style="page-break-before: always;"></div>

![[AF-P2-FAQ-006]]

<div style="page-break-before: always;"></div>

![[AF-P2-CORE-007]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours

![[AF-P2-CORE-101]]

![[AF-P2-FOOD-102]]

![[AF-P2-TAG-103]]

![[AF-P2-FAQ-104]]

![[AF-P2-CORE-105]]

![[AF-P2-CORE-106]]
