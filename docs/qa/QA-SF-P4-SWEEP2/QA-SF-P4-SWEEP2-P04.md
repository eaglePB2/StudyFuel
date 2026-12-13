---
issue_id: "QA-SF-P4-SWEEP2-P04"
name: Student pause expires on time
type: Verification
status: Closed
module: "STOR"
---
### A stall page open past paused_until stops saying Paused and enables Add to cart, then refetches the stall.
> [!check]  Detailed Verification
> - **Test Case:** PF-P3-STOR-101. merchant_status.dart:11-37: pauseEndedProvider(until) compares until with clockProvider and arms a Timer (cancelled on dispose); isPausedNow() returns false after expiry and runs onEnded once, which invalidates the stall provider (home_partners_section.dart:91, merchant_details_body.dart:28, add_to_cart_bar.dart:101, cart_stall_header.dart:51). A pause with no paused_until stays paused. Already-expired at load never fires onEnded, so no refetch loop; a wrong phone clock only changes the badge and the Add button, and the server still decides at checkout. merchant_paused_test.dart (+102 lines): past, future-then-expiry, no-until.
> - **Result:** Pass; no pending timer left in tests.
> - **Conclusion:** Fixed; design point (b) accepted.
