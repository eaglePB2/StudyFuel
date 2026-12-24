---
issue_id: "SF-P7-SLOT-002"
name: Slot clock follows device time zone
type: Wishlist
status: "Closed"
severity: Medium
module: "SLOT"
---
### Slot labels are drawn with `toLocal()`, so a phone outside +08:00 shows another clock time than the stall's.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / time zone
> - **Observation:** orders_format.dart:10-15 `slotTime` calls `time.toLocal()`; `DateTime.parse` drops the +08:00 offset the server sent. The same label is used in the grid, pay bar, orders list/detail and the partner card.
> - **Root Cause:** Campus wall-clock times are rendered in the device zone. Matches existing `clockLabel` but a slot is a campus time.
> - **Impact:** A device in another zone (travel, emulator in UTC) shows 04:30 for the 12:30 slot; the student and the stall read different times. Tests use local `DateTime` so they cannot catch it.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Show the slot in the campus zone (carry the offset from `pickup_at`, or a config zone) and add a test with a non +08:00 device zone.

## History

**Re-audit 2026-12-24 (af69171 + working tree):** Closed. `slotTime` now uses `time.toUtc().add(kCampusUtcOffset)` (orders_format.dart:13-14, app_config.dart:13). All slot label sites call it. New test orders_format_test.dart covers +08:00, UTC and -07:00 inputs.

**Closed 2026-12-24:** Fixed offset chosen over carrying the raw `pickup_at` string, because `DateTime.parse` drops the offset and three models would need the raw value. Checked by: flutter analyze clean, flutter test 1762 passed, test/features 1107 passed; report docs/qa/QA-SF-P7-SLOTTZ/SF-P7-SLOT-00-Report.md. Not tested: constant against backend STUDYFUEL_TIMEZONE; a real device in another zone.
