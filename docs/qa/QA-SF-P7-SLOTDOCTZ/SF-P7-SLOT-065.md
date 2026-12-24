---
issue_id: "SF-P7-SLOT-065"
name: "handedOverLabel campus logic untested"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "SLOT"
github_issue: "None"
---
# The changed "today" comparison in handedOverLabel has no test, and neither has statsLine's campus month.

## Summary

### Description

handover_result_sheet.dart:12-22 now compares campus dates for both sides and prints `today at HH:MM`. No test reaches the `today` branch: merchant_scan_screen_test.dart:232-234 only checks an old date ("Mar"). statsLine (profile_header.dart:19) gets campus time but profile_data_test.dart:36 uses 15 Nov 02:00 UTC, which gives the same month in any zone.

### Expected behavior

* Tests cover `today` vs a campus-midnight rollover (for example `when` 15:59 UTC and `now` 16:01 UTC give a date, not "today") and a non +08:00 input for both functions.

### Actual behavior

* A regression to `toLocal()` or to comparing one side only would pass all 1765 tests.

### Suggested Action Items

- [ ] `App`: add handedOverLabel tests (same campus day, across campus midnight, -07:00 input) and a statsLine test at 30 Nov 16:00 UTC (reads Dec).

## Detail

**Issue classification:** Missing test on changed logic.

**Root cause:** Tests were added for clockLabel/dateLabel/campusTime only.

**Evidence:**

- `grep -rn "handedOverLabel\|statsLine" app/test` finds only the statsLine test above; handedOverLabel is exercised only through the old-date scan test.

**Not checked:** None

## History

**Re-audit 2026-12-24 (uncommitted on 2063c26):** Closed. Tests only, no change in app/lib. app/test/features/merchant_orders/handed_over_label_test.dart:25-47 covers same campus day ("today at 12:30"), same UTC day but different campus days (23:30 vs 00:30, not "today"), and a -07:00 input. app/test/features/profile/profile_data_test.dart:53-70 covers statsLine at 30 Nov 16:00 UTC (Dec), 15:59 UTC (Nov) and a -07:00 input. Inputs are correct on any zone; the machine zone is +08:00, so a toLocal() regression is not caught here, but a toUtc() mutation made all new tests fail (reverted) and a non +08:00 CI would catch toLocal().

**Closed 2026-12-24:** Fixed by adding the missing tests, as the audit suggested. No pull request yet, commit pending. Checked by: reading the tests, `flutter analyze` (no issues), `flutter test` (1769 passed, 0 failed). Not tested: behaviour on a non +08:00 machine.
