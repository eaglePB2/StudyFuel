---
issue_id: "SF-P7-SLOT-040"
name: "Slot labels use campus time"
type: "Verification"
status: "Closed"
module: "SLOT"
github_issue: "None"
---
# Every slot label renders campus time through slotTime.

**Test case:** Grep of app/lib for slot label sites: checkout_body.dart:183, checkout_pay_bar.dart:53, order_details_body.dart:123, orders_screen.dart:166, merchant_orders_screen.dart:270 all call `slotTime`. The slot wheel and option widgets (sf_slot_wheel.dart, sf_slot_option.dart) take a ready label and format no time. orders_format_test.dart feeds +08:00, UTC and -07:00 instants and a midnight rollover.

**Result:** All inputs for 12:30 campus time give `12:30`; 16:05 UTC gives `00:05`. analyze clean, 1762 tests pass.

**Conclusion:** No slot label bypasses `slotTime`; SF-P7-SLOT-002 is fixed.
