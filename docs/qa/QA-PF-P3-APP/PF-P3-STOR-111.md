---
issue_id: "PF-P3-STOR-111"
name: Accessibility and tokens
type: Verification
status: Closed
module: "STOR"
---
### Touch targets, text scale, dark mode, Semantics and Sf component rules hold.
> [!check]  Detailed Verification
> - **Test Case:** Ran the layout groups in pause_test, hours_editor_test, store_form_test, merchant_orders_screen_test and sf_time_range_row_test; grepped the new files for hardcoded colours; ran widgetbook analyze.
> - **Result:** 48 dp checks pass for chip, switches, time fields and rows; 200% text in light and dark shows no overflow; switches and time fields have spoken names ('Monday open', 'Monday opens 08:00'). New colours: none (warning tone reuses context.sf.pending). One widget per file, const constructors, SfTimeRangeRow and the Paused pill are in the shared components with Widgetbook stories. Widgetbook analyze: no issues.
> - **Conclusion:** Passes. Not run: TalkBack on a device.
