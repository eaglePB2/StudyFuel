---
issue_id: "QA-SF-P7-WHEEL-04"
name: Semantics, text scale, reduced motion
type: Verification
status: Closed
module: "SLOT"
---
### Rows announce "<time>, available/full", the group exposes increase and decrease that skip full times, and rows stay at least 48dp at 200% text.
> [!check]  Detailed Verification
> - **Test Case:** Tests "semantics: group value, row labels, increase and decrease" (increase to 12:45, decrease skips full 12:15 to 12:00, selected row `isSelected` + `isButton`), "value says none chosen before a choice", "200% text: no overflow, rows at least 48dp", "reduced motion still selects" (`jumpToItem` branch, `sf_slot_wheel.dart:64-66`), "builds in dark mode". `extent` is `max(48, scaled title * 1.5 + 8)` (`sf_slot_wheel.dart:132-136`).
> - **Result:** Pass.
> - **Conclusion:** Accessibility, scaling and reduced motion behave as specified. Row semantics use `excludeSemantics: true`, so the inner "Full" text is not read twice.
