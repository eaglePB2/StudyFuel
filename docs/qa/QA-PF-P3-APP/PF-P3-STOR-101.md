---
issue_id: "PF-P3-STOR-101"
name: Student pause badge never expires
type: Wishlist
status: Closed
severity: Medium
module: "STOR"
---
### A student who keeps a stall page open past paused_until still sees Paused and a disabled Add to cart until the page reloads.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Stale state (student side)
> - **Observation:** merchant_status.dart:6-17 and add_to_cart_bar.dart:41 read MerchantSummary.isPaused as loaded; nothing compares pausedUntil with the clock. Case: a food page loaded at 14:00 with paused_until 14:15 still says 'Paused, back at 14:15' and the button stays disabled at 14:20, while the stall is taking orders. The merchant side handles this (partner_store_providers.dart:25-30 treats an expired pause as not paused); the student side does not.
> - **Root Cause:** The student models carry is_paused as a fixed bool with no expiry check or refetch.
> - **Impact:** The student cannot add to cart until they leave and reopen the page. Checkout is still correct because the server decides, so no wrong order is possible. Medium because it looks like the stall is still busy.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Treat isPaused as false when pausedUntil is in the past (one getter on MerchantSummary using a clock), or refetch once at pausedUntil. Add a test with a past paused_until.


> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** merchant_status.dart:11-37 pauseEndedProvider (clockProvider + Timer) and isPausedNow; used by home_partners_section.dart:91, merchant_details_body.dart:28, add_to_cart_bar.dart:101, cart_stall_header.dart:51, food_merchant_row.dart:20; the stall is refetched at expiry. Test: merchant_paused_test.dart. Remaining Low note: QA-SF-P4-SWEEP2-P05.
> - **Sign-off:** 
