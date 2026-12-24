CLOSED: fixed in 2063c26 and verified by QA-SF-P7-SLOTDOCTZ. Do not post.

# Wishlist: remaining toLocal time labels (SF-P7-SLOT)

**Description:** Time labels other than pickup slots still use `toLocal()`: payment_success_view.dart:81 "Ready around", orders_format.dart `clockLabel` and `dateLabel`, handover_result_sheet.dart:13.

**Expected:** Campus-related times follow `kCampusUtcOffset`, like `slotTime`.

**Action items:**

- [ ] Decide which labels are campus time
- [ ] Route them through the campus offset
- [ ] Add a test with non +08:00 input

Finding: SF-P7-SLOT-041 (Low).
