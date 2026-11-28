---
issue_id: "SF-P3-MRCH-003"
name: No DB checks on hours or rating range
type: Wishlist
status: Open
severity: Low
module: "MRCH"
---
### merchant_hours accepts a closing time before opening, and foods.rating_average accepts up to 9.99.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data integrity
> - **Observation:** On a migrated scratch database, inserting (weekday 7, opens 18:00, closes 09:00) succeeded and rating_average = 9.99 was accepted. The weekday CHECK (backend/database/migrations/2026_11_29_100100_create_merchant_hours_table.php:25) and the price, stock and count CHECKs exist, but nothing covers closes_at > opens_at, a break inside the day, break both-or-neither, or 0 <= rating_average <= 5 (backend/database/migrations/2026_11_29_100200_create_foods_table.php:21).
> - **Root Cause:** Constraints were added only for the obvious columns.
> - **Impact:** Such rows silently evaluate as closed (OpeningHours never treats an overnight range as open). Harmless in P3 (no writers); the PF and P5 writers will rely on the DB as the last guard.
> - **Action Items:**
>   - [ ] `Backend`: Add CHECKs for closes_at > opens_at, (break_starts_at is null) = (break_ends_at is null), break inside opening range, and rating_average between 0 and 5. May wait for PF/P5 if noted.
>   - [ ] `Frontend`: None
