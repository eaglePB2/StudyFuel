---
issue_id: "SF-P7-SLOT-066"
name: "Lock wording and campus time verified"
type: "Verification"
status: "Closed"
module: "SLOT"
github_issue: "None"
---
# The API doc lock modes match code, and no app/lib label renders in device time.

**Test case:** docs/api/pickup-slots-v1.md:36-38 vs Checkout/OrderController.php:73 (`lockForNoKeyUpdate`), OrderCapture.php:176 (`lockForUpdate`) and ADR 0008 line 19. `grep -rn "toLocal(" app/lib` returns nothing. Every formatTimeOfDay / formatMediumDate / `.hour` / `.month` site in app/lib was read: clockLabel, dateLabel, slotTime, handedOverLabel, statsLine go through campusTime; sales_chart_data uses `wallClock` (already campus), relativeDate and now comparisons are untouched.

**Result:** Doc, code and ADR agree. orders_format_test.dart covers UTC, -07:00 and +08:00 inputs and a campus midnight rollover. `flutter analyze` no issues; `flutter test` 1765 passed, 0 failed.

**Conclusion:** SF-P7-SLOT-015 and SF-P7-SLOT-041 are fixed, apart from the test gap in SF-P7-SLOT-065.
