---
issue_id: "SF-P7-SLOT-002"
name: Slot clock follows device time zone
type: Wishlist
status: Open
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
