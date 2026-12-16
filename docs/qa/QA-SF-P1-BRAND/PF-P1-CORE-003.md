---
issue_id: "PF-P1-CORE-003"
name: Coral and red appear nowhere in UI code; Widgetbook shows both brands
type: Verification
status: Closed
module: "CORE"
---
### Grep for `ff5757`, `ff3131`, `coral` in app/lib, widgetbook, backend app and resources.
> [!check]  Detailed Verification
> - **Test Case:** Only hit is the comment at `sf_palette.dart:39`. A test pins that the partner primary and error are not coral. `app/widgetbook` gets Partner Light and Partner Dark themes and a `partner-theme` foundation page (`catalogue.dart:89-97`, `foundations.dart`); analyze is clean.
> - **Result:** Logo colours stay in the SVGs only.
> - **Conclusion:** Verified.
