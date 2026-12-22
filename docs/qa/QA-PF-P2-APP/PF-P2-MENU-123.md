---
issue_id: "PF-P2-MENU-123"
name: "Width test skips height and tap target"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "MENU"
github_issue: "None"
---
# The new test checks width only, so a button that grows too tall or shrinks below 48dp at 2.0x text would pass.

## Summary

### Description

food_photo_field_test.dart asserts width 160 and no exception, but not the button height. At 2.0x the label "Change photo" wraps in a 160dp button. The default minimum is 48dp, and nothing guards it.

### Expected behavior

* The test also asserts the button height is at least 48 at both scales.

### Actual behavior

* Only width and overflow are asserted. The preview finder (food_photo_field_test.dart:22-25) also depends on a single ClipRRect under the InkWell.

### Suggested Action Items

- [ ] `Backend`: None
- [ ] `Frontend`: Add expect(t.getSize(button).height, greaterThanOrEqualTo(48)). Optionally a store_form test that the button is 160 wide.

## Detail

**Issue classification:** Test gap

**Root cause:** Test written for the width regression only.

**Evidence:**

- food_photo_field_test.dart:19-27 asserts widths and takeException only. No axe tool applies (Flutter app); Flutter a11y guideline checks (androidTapTargetGuideline) are not used here.

**Not checked:** Actual rendered height at 2.0x (not measured; no code edits allowed).

## History

<!-- None yet. -->
