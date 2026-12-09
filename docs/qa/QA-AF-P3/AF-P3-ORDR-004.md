---
issue_id: "AF-P3-ORDR-004"
name: Refunded orders still show a ready estimate
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### ready_at is still filled for a refunded order in both student and partner JSON.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** API polish
> - **Observation:** Order::estimatedReadyAt (Order.php:49) returns paid_at + prep minutes for any order with paid_at; OrderSummaryResource and PartnerOrderResource send it for refunded orders too.
> - **Root Cause:** No status check in the estimate.
> - **Impact:** The app must ignore ready_at for refunded orders itself (the spec says no QR, notice instead); a careless screen would show a pickup time for a refunded order.
> - **Action Items:**
>   - [ ] `Backend`: Return null from estimatedReadyAt when status is refunded, or document that the app ignores it.
>   - [ ] `Frontend`: Check the app's refunded card does not show the estimate.
