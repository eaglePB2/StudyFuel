---
issue_id: "AF-P3-CORE-005"
name: shortcut: down() migration is lossy
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The new migration's down() turns refunded orders into collected, which loses the refund.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Tech debt (ponytail-debt)
> - **Observation:** database/migrations/2026_12_09_100000_add_order_refunds.php:38 carries a shortcut: comment. Rolling back marks refunded orders collected and drops the refund columns.
> - **Root Cause:** A true reverse is not possible once money has moved.
> - **Impact:** Only affects a rollback; the limit is named in the comment, no load reaches it.
> - **Action Items:**
>   - [ ] `Backend`: Accept, or make down() refuse when refunded rows exist.
>   - [ ] `Frontend`: None.
