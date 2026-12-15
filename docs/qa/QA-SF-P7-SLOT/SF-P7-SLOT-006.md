---
issue_id: "SF-P7-SLOT-006"
name: Docs lag in checkout contract and code comment
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### checkout-v1.md only links to pickup-slots-v1.md and the capture comment names a user lock capture does not take.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation
> - **Observation:** checkout-v1.md request/quote JSON has no `pickup_at` or `slots`; OrderController.php:146 says `user -> order -> merchant -> foods` but capture locks order -> merchant -> foods (create takes user first, so the order holds).
> - **Root Cause:** Docs updated by pointer only.
> - **Impact:** A reader of checkout-v1 misses two fields.
> - **Action Items:**
>   - [ ] `Backend`: Reword comment at :146.
>   - [ ] `Frontend`: None
