---
issue_id: "PF-P3-STOR-109"
name: Hours editor rules
type: Verification
status: Closed
module: "STOR"
---
### The hours editor enforces the server rules, copies Monday to Tuesday-Friday, confirms an empty week and maps hours.N.field to the right weekday row.
> [!check]  Detailed Verification
> - **Test Case:** Read hours_draft.dart, hours_editor.dart, hours_day_card.dart; ran hours_editor_test.dart (client rules, copy, empty confirm, server errors, leaving, 200% layout).
> - **Result:** validateDay mirrors the rules (opens<closes, break both-or-neither, opens<start<end<closes). Times are sent as HH:MM with null break fields. Copy touches Tuesday-Friday only and is offered on Monday while it is open. Saving [] asks 'Close every day?' first. The index N is mapped through the sent list of open days (hours_editor.dart:133-160), not the row number: test 'goes to the Nth sent day, not the Nth row' passes. First error row is scrolled into view; a dirty Back asks to discard. 24 h picker forced.
> - **Conclusion:** Correct, including the open-days-only index trap.
