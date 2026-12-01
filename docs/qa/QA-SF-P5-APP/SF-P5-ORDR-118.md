---
issue_id: "SF-P5-ORDR-118"
name: Edit button loses focus semantics
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The named Edit button hides its focus state from the screen reader, so the focus move after Save is only proven for keyboard focus.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility
> - **Observation:** sf_button.dart:100-111 sets `excludeSemantics: true` when semanticLabel is set. That drops the button's own focusable/focused flags and sets only label, button, enabled and onTap. order_item_rating_line.dart:105-108 then calls `_editFocus.requestFocus()`. The test (order_details_screen_test.dart, "save announces and moves focus to Edit") checks `hasPrimaryFocus` on the TextButton, not the semantics node.
> - **Root Cause:** The replacement Semantics node does not set `focusable`/`focused`.
> - **Impact:** TalkBack may not move to Edit; the spoken "Rating saved" announcement is the only cue. Not tested on a device.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Set `focusable: true` and `focused: focusNode?.hasFocus` on the SfButton Semantics, or avoid excludeSemantics. Check on a device with TalkBack.
