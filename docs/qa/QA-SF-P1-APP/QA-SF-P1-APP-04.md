---
issue_id: "QA-SF-P1-APP-04"
name: Text field a11y and controller swap
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### SF-P1-CORE-004: The above-position label of SfTextField is not linked to the field for screen readers, and SfSearchBar ignores a changed controller.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility / robustness
> - **Observation:** In `app/lib/core/components/sf_text_field.dart:99-108`, with `SfLabelPosition.above` the label is a separate `Text` and the `TextField` has no `labelText`, so TalkBack reads an unlabelled field. `app/lib/core/components/sf_search_bar.dart:35-44` lazily creates `_own` and has no `didUpdateWidget`, so swapping `widget.controller` between null and non-null leaves a stale controller.
> - **Root Cause:** The label is rendered outside the decoration, and the state class never reacts to widget updates.
> - **Impact:** Screen-reader users get unlabelled fields wherever the above variant is used (login and register will use it). The controller swap is an edge case.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap the above variant in `Semantics(label: widget.label, textField: true)` and exclude the visual Text from semantics. Add `didUpdateWidget` to SfSearchBar.

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** SfTextField hides the visual label with ExcludeSemantics and gives the field Semantics(label, textField) (app/lib/core/components/sf_text_field.dart:98-108), verified by sf_text_field_test.dart new test; SfSearchBar.didUpdateWidget disposes the owned controller on swap (app/lib/core/components/sf_search_bar.dart:36-44), covered by new swap test.
> - **Sign-off:** 
