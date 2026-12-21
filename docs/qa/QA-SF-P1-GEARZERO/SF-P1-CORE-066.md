---
issue_id: "SF-P1-CORE-066"
name: Kerning reader skips extension lookups
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### `Kerning` reads every GPOS type-2 lookup, ignores extension lookups (type 9) and the `kern` feature tag, and cannot be checked without the font.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness (generator)
> - **Observation:** `tools/brand_lettering.py:60` collects `LookupType == 2` only. PairPos wrapped in an Extension lookup (type 9, common in large fonts) would be silently unkerned; lookups for other features (e.g. a `vkrn`) would be applied as `kern`. Format 1 and 2 logic is otherwise correct (format 1 continues to the next subtable when the pair is absent; format 2 returns the class value, `Value1=None` handled by `getattr`).
> - **Root Cause:** Simplified reader; the font is not in the repo so no test pins the result.
> - **Impact:** Possible loose or missing kerning in a font revision; today's output cannot be verified by me (font not available to the audit; I reasoned from code only).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Unwrap type-9 subtables (`st.ExtSubTable`) and filter lookups through the `kern` FeatureRecord, or record in the docstring that the font was checked to have neither.
