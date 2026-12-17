---
issue_id: "SF-P1-CORE-064"
name: Tighten P-A gap in PartnerFuel wordmark
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### PO request: decrease the spacing between P and A in the PartnerFuel wordmark; done by sliding the P and the left ribbons 6 source px right.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Visual polish (PO wishlist)
> - **Observation:** The P leaves a wide hole under its bowl, so P-A read looser than the other letter pairs in the PartnerFuel wordmark. StudyFuel S-T and AdminFuel A-D were checked in `brand/svg/compare.png` and are fine, unchanged.
> - **Root Cause:** Glyph shapes as traced; no per-brand kerning step in `tools/brand_finish.py`.
> - **Impact:** Cosmetic only.
> - **Action Items:**
>   - [x] `Backend`: None
>   - [x] `Frontend`: `tools/brand_finish.py` adds `TIGHTEN_FIRST_LETTER = {"partnerfuel": 6}` and `tighten_first_letter()`: the first letter gets `translate(6 0)`, the left ribbons shift by the same amount, and the `viewBox` loses 6 on the left. Applied to `brand/svg/partnerfuel-wordmark-line.svg`, its `-on-dark` copy and the two `app/assets/brand/` copies (git diff: 4 SVGs, 8 lines each, plus `brand/svg/compare.png`).

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `python tools/brand_trace.py partnerfuel-wordmark && python tools/brand_finish.py && python tools/brand_variants.py` regenerates it (builder-reported). `flutter analyze` clean; `flutter test test/core/components test/features/merchant_orders test/features/browse/home_screen_test.dart test/core/router` 611 passed (builder-reported, not rerun by me). AdminFuel files unchanged, so the e2e spec was not rerun. I spot-checked `git status` and `git diff` of `tools/brand_finish.py:20-22,110,119-130` and the changed SVG list only.
> - **Sign-off:** 
