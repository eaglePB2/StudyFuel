---
issue_id: "PF-P3-STOR-002"
name: Shop name unique only in code
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### Shop name uniqueness is checked only in the request; there is no unique index, so two concurrent renames can both succeed.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data integrity (Should-fix, non-blocking). Severity judged Low.
> - **Observation:** StoreRequest.php:37-43 runs a lower(name) = ? exists() query. database/migrations/2026_11_29_100000_create_merchants_table.php has only a unique on user_id, no index on name. Two different merchants saving the same new name within the same few milliseconds would both pass.
> - **Root Cause:** Check-then-write race with no database backstop.
> - **Impact:** Low: it needs two different stalls to pick the same name at the same instant, only self-edits are exposed, nothing is lost or exposed, and the worst case is two stalls with one display name (admin can rename in AF). Not a Bug. The case-insensitive check also uses mb_strtolower in PHP against Postgres lower(), which can differ for non-ASCII names on a non-UTF8 collation.
> - **Action Items:**
>   - [ ] `Backend`: Add a unique index on lower(name) once AF merchant creation also enforces it (check seed and existing data for clashes first), or catch the unique-violation and return the same 422.
>   - [ ] `Frontend`: None
