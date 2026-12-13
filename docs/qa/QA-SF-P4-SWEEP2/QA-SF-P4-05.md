---
issue_id: "QA-SF-P4-05"
name: Two new declared shortcuts
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The sweep adds two `shortcut:` comments (ponytail-debt ledger).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Declared debt
> - **Observation:** (1) `OrderController.php:157` clamps stock at 0 after a charge when stock vanished: the stall may owe an item it no longer has, with no flag or alert. (2) `EmailCodes.php:34` keeps the now unused `attempts` column written as 0.
> - **Root Cause:** Deliberate, limits named.
> - **Impact:** (1) oversell is silent for the stall (it shows only as an order for a sold-out food); (2) dead column.
> - **Action Items:**
>   - [ ] `Backend`: (1) mark or log oversold paid orders for the partner or admin; (2) drop the column and its upsert entries in a migration.
>   - [ ] `Frontend`: None
