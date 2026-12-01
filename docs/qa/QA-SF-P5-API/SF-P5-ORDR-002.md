---
issue_id: "SF-P5-ORDR-002"
name: Migration calls the Order model
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The migration generates tokens through App\Models\Order::newPickupToken(), tying a frozen migration to live app code.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Maintainability
> - **Observation:** backend/database/migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php:3 imports App\Models\Order and line 25 calls Order::newPickupToken(). If the model method is renamed or its format changes, old migrations break or backfill differently.
> - **Root Cause:** A migration must not depend on code that keeps changing.
> - **Impact:** Low: a later refactor breaks migrate:fresh.
> - **Action Items:**
>   - [ ] `Backend`: Inline the one-line base64url generator in the migration.
>   - [ ] `Frontend`: None
