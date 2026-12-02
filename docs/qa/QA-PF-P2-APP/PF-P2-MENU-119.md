---
issue_id: "PF-P2-MENU-119"
name: Tag chip delete target and label
type: Verification
status: Closed
module: "MENU"
---
### The tag chip delete control is 48 dp wide, 48 dp tall by the padded tap target, labelled once, and the test fails without the fix.
> [!check]  Detailed Verification
> - **Test Case:** Read food_tag_input.dart:117-135. Checked the theme: sf_theme.dart:80 sets materialTapTargetSize padded on the app ThemeData (and sf_chip.dart:47); the test harness (partner_menu_harness.dart:251) pumps SfTheme.light(), so the test uses the real theme, not a test-only one. Reverted the two lib files to HEAD, ran `food_form_test.dart --plain-name "48 dp"`: it failed (+1 -1). Restored the files and re-ran: passes.
> - **Result:** Height claim is true because the theme is padded. The tap 22 dp below centre removes the tag with the fix. Semantics: inner Semantics has excludeSemantics, and bySemanticsLabel 'Remove tag spicy' finds exactly one widget, so the label is not duplicated with the tooltip. Keys food-tag-N and the onDeleted behaviour are unchanged; the other 17 tag tests still pass. Which assertion failed without the fix was not isolated.
> - **Conclusion:** Works.
