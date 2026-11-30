---
issue_id: "SF-P3-MRCH-015"
name: Query-count cap far above real count
type: Wishlist
status: Open
severity: Low
module: "MRCH"
---
### The 15-query cap in the two query-count tests is 2.5x the real count of 6, so a small N+1 regression with a constant row count would slip through.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test strictness
> - **Observation:** MerchantsTest.php:143 and FoodsTest.php:293 assert `toBeLessThanOrEqual(15)`. A scratch probe (outside the repo) measured exactly 6 queries on GET /merchants and on GET /foods (token lookup, user, token last_used_at UPDATE, merchants, hours, tags).
> - **Root Cause:** The cap was chosen as a generous ceiling. The `$many` toBe `$few` assertion is what catches N+1 growth; the cap only catches a constant-factor increase, and 15 leaves 9 spare queries.
> - **Impact:** Low. Per-row N+1 is still caught. Adding up to 9 extra fixed queries would not fail.
> - **Action Items:**
>   - [ ] `Backend`: Tighten the cap to 7 or 8 (real count plus a small margin).
>   - [ ] `Frontend`: None
