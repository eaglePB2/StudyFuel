---
issue_id: "SF-P6-PROF-115"
name: "List row chevron flush at trailing edge"
type: "Verification"
status: "Closed"
module: "PROF"
github_issue: "None"
---
# SfListRow with a short value keeps the chevron flush at the trailing edge and still never overflows.

**Test case:** Uncommitted diff 2026-12-22 (app/lib/core/components/sf_list_row.dart:47-72). Value is now a non-flex child capped at half the row width (LayoutBuilder + ConstrainedBox); the label is the only Expanded. Ran test/core/components/sf_list_row_test.dart: new test "chevrons share one right edge at 360dp / 320dp" (rows with no value, short value "Dark", long label plus long value), existing 200% text wrap, 48dp minimum height, single semantics node "label, value", destructive row without chevron. Checked callers (profile_screen.dart, store_form.dart): neither sits under IntrinsicHeight/IntrinsicWidth, so LayoutBuilder is safe. Widgetbook adds a short-value "Theme" row (sf_list_row_component.dart:26-31). const constructor, one widget per file and tokens kept.

**Result:** 10 of 10 tests in sf_list_row_test.dart pass. Per the brief, flutter analyze is clean in app and app/widgetbook and the full suite passes (1757); QA re-ran only the component test file. The new test fails on the old code (273 vs 328, per the brief; not re-run by QA). No axe coverage applies (Flutter app, no web surface changed).

**Conclusion:** No bug, vulnerability or wishlist item. Not tested: real device fonts, TalkBack, golden screenshots.
