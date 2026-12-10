---
issue_id: "SF-P4-CART-007"
name: Quote exposes foods of a hidden stall
type: Wishlist
status: Closed
severity: Low
module: "CART"
---
### A quote for an inactive merchant still returns its food names, prices and stock.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Information exposure
> - **Observation:** backend/app/Services/CheckoutQuoter.php:29-34 loads is_active foods for any merchant, including one with is_active false (blocking is merchant_unavailable), while browse hides such merchants and their foods (404). Any student can read name, price and stock of a hidden stall's foods by guessing ids.
> - **Root Cause:** Lines are built before the merchant rule is applied.
> - **Impact:** Low: only active foods of a deliberately hidden stall; the contract says problems are data, so not a contract violation.
> - **Action Items:**
>   - [ ] `Backend`: When blocking is merchant_unavailable, return lines with name, price and stock null (as for unavailable).
>   - [ ] `Frontend`: None, the app already handles null name and price
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (found already fixed, evidence only). `backend/app/Services/CheckoutQuoter.php:29` loads foods through `Food::visibleToStudents()`, which requires an active merchant (`backend/app/Models/Food.php:45`), so a hidden stall's foods come back as 'unavailable' with null name, price and stock (CheckoutQuoter.php:60-63).
> - **Sign-off:** 
