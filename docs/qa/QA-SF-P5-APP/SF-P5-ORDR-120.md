---
issue_id: "SF-P5-ORDR-120"
name: Spoken code hides text selection
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The order-code semantics wrapper hides the selectable text from the screen reader, so copy and select actions are lost.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility
> - **Observation:** order_pickup_panel.dart:32-34 wraps `SelectableText(orderCode)` in `Semantics(label: spokenCode(...), excludeSemantics: true)`. The excluded child carries the text-selection and copy actions. order_details_body.dart:79-82 does the same for plain Text (no loss there).
> - **Root Cause:** excludeSemantics drops the child's actions along with its label.
> - **Impact:** A screen-reader user hears the code spelled (good) but cannot use select/copy on it. Small, since the code is meant to be read out.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Keep the child's actions (merge semantics instead of excluding), or accept and note the trade-off.
