---
issue_id: "SF-P6-PROF-110"
name: Accessibility, tokens, permissions
type: Verification
status: Closed
module: "PROF"
---
### Checked colours, touch targets, Semantics, text scale, dark mode, image_picker and manifest.
> [!check]  Detailed Verification
> - **Test Case:** Read sf_avatar.dart, sf_list_row.dart, sheets and screens; grepped for Color( and Colors. in the new files; read AndroidManifest.
> - **Result:** No hardcoded colours (grep empty); colours come from the theme and context.sf tokens. SfListRow min height 48 with a wrapping label; sheet rows 56; avatar 80 dp, the whole disc is the button with a Semantics label; row semantics include the value (Appearance, Dark). Tests pump larger text scale and dark mode (profile_harness.dart). image_picker uses maxWidth and maxHeight 1024; no new Android permission. One widget per file, const constructors. No secrets in the diff. flutter analyze clean in app and widgetbook; widgetbook entries for SfAvatar and SfListRow added.
> - **Conclusion:** No finding. The iOS plist gap is SF-P6-PROF-103.
