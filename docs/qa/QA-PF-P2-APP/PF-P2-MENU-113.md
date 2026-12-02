---
issue_id: "PF-P2-MENU-113"
name: Tag rules, normalisation and tags.N placement
type: Verification
status: Closed
module: "MENU"
---
### Max 5, normalisation, suggestions, Create chip and tags.N errors.
> [!check]  Detailed Verification
> - **Test Case:** Read tag_rules.dart, food_tag_input.dart and food_form.dart:207-242; ran the tags group in food_form_test.dart.
> - **Result:** normaliseTag trims, collapses spaces and lowercases; isValidTag needs 2-24 chars matching the server regex; duplicates collapse; the sixth tag is refused and the input locks; removing a chip frees a slot. Suggestions come from GET /partner/tags with the normalised text; Create 'xyz' appears only when the name is not already a suggestion. A 422 tags.N marks chip N and shows its message while other fields stay clean; any tag edit clears the errors so indices cannot go stale.
> - **Conclusion:** Works.
