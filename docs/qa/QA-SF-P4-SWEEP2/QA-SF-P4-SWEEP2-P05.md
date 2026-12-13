---
issue_id: "QA-SF-P4-SWEEP2-P05"
name: Closed flashes after pause ends
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### Between the local pause expiry and the refetch, the stall can read Closed or Stall closed.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Transient state (student side)
> - **Observation:** merchant_status.dart:28-34 returns paused=false at expiry, but the snapshot is_open_now is still false (it was false only because of the pause), so merchantStatusPill and add_to_cart_bar.dart:43-44 show Closed / Stall closed until the refetch lands. FoodMerchantRow (food_merchant_row.dart:20) passes no onEnded; it relies on AddToCartBar on the same page. A phone clock ahead of the server shows Closed for the same reason while the stall is still paused.
> - **Root Cause:** is_open_now is a server snapshot that folds the pause in; the app cannot recompute it.
> - **Impact:** A moment of wrong label, no wrong order (server decides at checkout).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Optional: show neutral "Checking..." or keep Paused until the refetch lands.
