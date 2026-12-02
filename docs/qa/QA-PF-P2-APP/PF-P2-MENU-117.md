---
issue_id: "PF-P2-MENU-117"
name: Accessibility, tokens and component rules
type: Verification
status: Closed
module: "MENU"
---
### Semantics, 48 dp, 2.0x text, dark theme, tokens, secrets, legacy and Widgetbook.
> [!check]  Detailed Verification
> - **Test Case:** Read the widgets; ran the accessibility groups in menu_list_test.dart and food_form_test.dart and sf_stock_line_test.dart; grepped for legacy, secrets and shortcut markers.
> - **Result:** A row reads as one sentence; switch and overflow are labelled and at least 48 dp; the stock line uses an icon and text, never colour alone; colours come from the theme (pending.bg/fg, scheme.error); no overflow at 2.0x text; dark theme renders. SfPhotoSheet and SfStockLine have Widgetbook entries and tests; the Warning banner variant has a use case. No secrets and no legacy imports. ponytail-debt: no shortcut: or ponytail: markers in the changed files, so no debt items. One widget per file has one exception (MENU-109).
> - **Conclusion:** Works.
