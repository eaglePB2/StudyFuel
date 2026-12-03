---
issue_id: "PF-P4-DASH-003"
name: Demo seeder edge cases
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### The demo seeder leaves the global mt_rand seeded and would create empty orders if the shop has no active foods.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Dev-only robustness
> - **Observation:** backend/database/seeders/PartnerSalesDemoSeeder.php:50 calls mt_srand(20261203) and never restores randomness; line 99 picks min(rand,foods count) so with 0 active foods it creates orders with no lines and total 0 (BrowseDemoSeeder always provides foods, so only reachable by hand-edited data).
> - **Root Cause:** Later code in the same process (for example a test calling the seeder, then using mt_rand) becomes deterministic; empty demo orders would show as zero-value sales.
> - **Impact:** Negligible: dev and test only.
> - **Action Items:**
>   - [ ] `Backend`: Throw a RuntimeException when $foods is empty, and optionally call mt_srand() with no argument after the transaction.
>   - [ ] `Frontend`: None
