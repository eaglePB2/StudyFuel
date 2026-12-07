---
issue_id: "AF-P2-FAQ-006"
name: FAQ writes not safe against races
type: Wishlist
status: Open
severity: Low
module: "FAQ"
---
### Two admins creating or deleting at once can give duplicate positions or a raw database error.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Concurrency
> - **Observation:** Faq.php:24-25 reads max(position)+1 without a lock, so two simultaneous creates get the same position. Faq.php:38 checks `entries()->exists()` without a lock; a racing entry insert hits the restrictOnDelete foreign key and surfaces as an unhandled QueryException instead of the friendly message. Two to three admins on campus make this unlikely.
> - **Root Cause:** No row lock on the siblings or the category.
> - **Impact:** Rare duplicate order numbers (self-heal on the next move) or an error page.
> - **Action Items:**
>   - [ ] `Backend`: Lock the category row (`lockForUpdate`) in save and delete.
>   - [ ] `Frontend`: None
