---
issue_id: "SF-P3-CORE-117"
name: SfInfoRow announces label and value
type: Verification
status: Closed
module: "CORE"
---
### SfInfoRow is now one semantics node whose label contains both the label and the value.
> [!check]  Detailed Verification
> - **Test Case:** Read sf_info_row.dart:24-27 and the updated sf_info_row_test.dart and merchant_details_screen_test.dart. Mutation: changed the label back to `label` only.
> - **Result:** Node label is 'Phone: +60312345678', childrenCount 0, no tap action. The mutation made 3 tests fail (two in sf_info_row_test, one in merchant_details_screen_test); file restored. `excludeSemantics: true` hides the SelectableText from assistive tech, so a screen reader cannot use its copy action; touch selection still works. Acceptable since the value is now announced.
> - **Conclusion:** Fix is correct and tested.
