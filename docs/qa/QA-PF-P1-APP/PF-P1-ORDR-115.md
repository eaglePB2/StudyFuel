---
issue_id: "PF-P1-ORDR-115"
name: Accessibility, components, Widgetbook
type: Verification
status: Closed
module: "ORDR"
---
### Semantics, touch sizes, text scale 2.0, dark mode and component structure follow the brief.
> [!check]  Detailed Verification
> - **Test Case:** Read sf_partner_order_card.dart and sf_result_sheet.dart; tests merchant_orders_screen_test.dart:102-116 and :366-398, merchant_scan_screen_test.dart:316.
> - **Result:** One merged node per card with its action as its own node; 56 dp actions (SfSizes.primaryAction); 48 dp segments; live-region banner and result sheet; no truncation; scale 2.0 in light and dark without overflow; colours from tokens; const constructors; one public widget per file. Widgetbook entries (catalogue.dart) and the Playwright list (28 components) updated.
> - **Conclusion:** Meets the brief.
