---
issue_id: "SF-P1-CORE-058"
name: StudyFuel green fails 3:1 on light
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### On the light theme the StudyFuel green letters ("FUEL") are 1.69:1, below the PO's 3:1 letterform bar, and no light variant exists.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / brand contrast (known, reported by the builder, PO's call)
> - **Observation:** `#7ED957` on the light surface `#FAFAFC` is 1.69:1 (1.76 on white), recomputed. `SfBrandLogo` serves it unchanged on the Home app bar (`home_screen.dart:32`), the login scaffold (`sf_form_scaffold.dart:93`) and the admin placeholder. Dark mode is covered (blue lifted to 3.21); `brand_variants.py` has no `-on-light` job for the app logos. `sf_brand_logo_test.dart` asserts the 3:1 bar for on-dark files only.
> - **Root Cause:** Green is too light to darken without changing the brand colour; the builder left it for the PO.
> - **Impact:** Half of the student wordmark is faint on the default (light) theme.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: PO to decide: add a darkened-green `-on-light` job (one line in `JOBS`) plus a light assertion in the test, or accept and record it as an exception in `brand/README.md`.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged by design; left to the PO. Wishlist, does not block.
> - **Sign-off:** 
