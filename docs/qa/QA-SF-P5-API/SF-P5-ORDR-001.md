---
issue_id: "SF-P5-ORDR-001"
name: Migration backfill skips rows over 1000
type: Bug
status: Closed
severity: Medium
module: "ORDR"
---
### The pickup_token backfill loop skips paid orders once there are more than 1000, so the following CHECK constraint fails and the migration aborts.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Data migration / PostgreSQL
> - **Observation:** backend/database/migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php:24-26 runs `where status=paid whereNull(pickup_token) orderBy(id) each(...)` and updates pickup_token inside the loop. each() is offset-paged chunk(1000); every update removes the row from the whereNull filter, so the next page's offset jumps over unprocessed rows. Line 27 then adds CHECK orders_pickup_token_check, which fails on the skipped rows.
> - **Evidence:** Reproduced in the sfp5api DB inside a rolled-back transaction (temp table, 2500 paid rows, same each()+update pattern): 1000 rows were left NULL. The existing test (backend/tests/Feature/Orders/PickupTokenTest.php:55-62) backfills one row only, so it cannot see this.
> - **Root Cause:** Offset paging over a result set that the loop itself shrinks (the documented chunk() vs chunkById() pitfall).
> - **Impact:** Any database with more than 1000 paid orders cannot run this migration (PG DDL is transactional, so it rolls back cleanly, but the deploy is blocked). Fine on today's small dev data, fails at the first real deploy.
> - **Action Items:**
>   - [ ] `Backend`: Use `chunkById(500, ...)` (or `lazyById()`) instead of each(). Add a test that backfills more than one chunk.
>   - [ ] `Frontend`: None

> [!success] Re-audit 2026-12-01
> - **Status:** Fixed
> - **Resolution:** backend/database/migrations/2026_12_01_100000_add_order_pickup_and_food_ratings.php:26-31 now uses chunkById(500), which pages by id so updated rows no longer shift the page. New test backend/tests/Feature/Orders/PickupTokenTest.php:64-81 backfills 2500 legacy paid orders (rolls down(), inserts, runs up()) and asserts 2500 unique 43-char tokens; it fails on the old each() code. PickupToken tests 6 passed; full suite 489 passed (1905 assertions).
> - **Sign-off:**
