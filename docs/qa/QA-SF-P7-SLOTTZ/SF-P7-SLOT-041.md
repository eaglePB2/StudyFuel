---
issue_id: "SF-P7-SLOT-041"
name: "Other time labels use device zone"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "SLOT"
github_issue: "None"
---
# Time labels that are not slot labels still use `toLocal()`, so they can disagree with the slot label on a phone outside +08:00.

## Summary

**Description:** payment_success_view.dart:81 "Ready around" uses `ready.toLocal()`. `clockLabel` and `dateLabel` (orders_format.dart:7, :21) and handover_result_sheet.dart:13 also use `toLocal()`.

**Expected:** Stall-related times read in campus time, like slot labels.

**Impact:** Low. Only a phone outside the campus zone sees a different clock time than the slot label.

**Action:** Decide per label whether it is a campus time; if so route it through the campus offset. Add a test with a non +08:00 input.

## Detail

**Issue classification:** UX / time zone, follow-up to SF-P7-SLOT-002.

**Root cause:** The fix was limited to `slotTime`; other labels were out of scope.

**Evidence:**

- grep `toLocal` in app/lib: payment_success_view.dart:81, orders_format.dart:7 and :21, handover_result_sheet.dart:13, profile_header.dart:18 (member-since, a plain date, likely fine).

**Not checked:** Which of these should be campus time (product decision).

## History

None.
