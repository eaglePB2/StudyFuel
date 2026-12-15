---
issue_id: "SF-P7-SLOT-005"
name: Slot tile selection and breakpoint
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### Selected slot is shown by colour and weight only, and the grid breakpoint is a literal.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility / tokens
> - **Observation:** sf_slot_tile.dart:30-45: selected = tertiary fill + bold; Semantics has `selected` but no `inMutuallyExclusiveGroup`. sf_slot_grid.dart:28 `box.maxWidth < 480 ? 3 : 5` is a magic number. 48dp minimum (SfSizes.minTouchTarget) and the spoken `12:45, full` are correct.
> - **Root Cause:** No non-colour cue (e.g. check icon); screen readers do not hear a single-choice group.
> - **Impact:** Low-vision users rely on contrast of the fill; minor.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a check icon on the selected tile, exclusive-group semantics, and a token for the breakpoint.
