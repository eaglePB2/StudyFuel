---
issue_id: "QA-SF-P1-APP-08"
name: Widget hygiene
type: Verification
status: Closed
module: "CORE"
---
### SF-P1-CORE-008: Controllers and animations are disposed, there are no stray TODOs, and the lint rules are met.
> [!check]  Detailed Verification
> - **Test Case:** Inspected sf_search_bar, sf_skeleton and sf_text_field, and grepped for TODO/FIXME, unawaited and fontSize:.
> - **Result:** SfSearchBar disposes its own controller (`sf_search_bar.dart:38-41`), SfSkeleton disposes its AnimationController and respects disableAnimations (`sf_skeleton.dart:46-60`), and SfTextField owns no controller. There are no TODO/FIXME and no `fontSize:` outside tokens. The only unawaited call is the intentional SystemChrome one (`main.dart:10`). Semantics are present on SfButton, SfPrice, SfQrPanel, SfQuantityStepper, SfRatingInput and SfStatusBadge.
> - **Conclusion:** Meets the design rules, apart from the notes in SF-P1-CORE-002 and SF-P1-CORE-004.
