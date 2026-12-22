---
issue_id: "PF-P2-MENU-121"
name: "Photo button matches 160dp preview"
type: "Verification"
status: "Closed"
module: "MENU"
github_issue: "None"
---
# The photo button is exactly as wide as the 160dp preview in both the food form and the store form, with no overflow at 2.0x text.

**Test case:** Read the diff of food_photo_field.dart:68-78 (SizedBox width _size around SfButton with fullWidth true) and sf_button.dart:104-106 (fullWidth gives SizedBox width double.infinity, which the outer 160 box tightens to 160). Checked both callers: food_form.dart:367 and store_form.dart:226 (pickedPath null, imageUrl store.imageUrl). Ran food_photo_field_test.dart.

**Result:** Button width equals preview width (160) for Add photo and Change photo at text scale 1.0 and 2.0; no exception. At 2.0x the label wraps inside the Flexible text, so no horizontal overflow. The store form uses the identical widget and column, so it gets the same fix; store_form_test.dart still passes. The key food-photo-button, the label text and onPressed are unchanged, so existing finders keep working.

**Conclusion:** Works. Not run: a device or emulator check, and a screenshot comparison.
