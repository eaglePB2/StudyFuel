---
issue_id: "QA-SF-P1-01"
name: Seeder unguarded in production
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### Seeder would create known-password admin on any environment where it is run.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Security hardening
> - **Observation:** `DatabaseSeeder::run()` (backend/database/seeders/DatabaseSeeder.php:17-27) always creates admin@studyfuel.test / admin-password, documented in README.
> - **Root Cause:** No environment guard on the seeder.
> - **Impact:** Running `db:seed --force` in a non-local environment creates a publicly documented admin account.
> - **Action Items:**
>   - [ ] `Backend`: Skip or abort when `app()->isProduction()`; admin creation to come from an admin-only command later.
>   - [ ] `Frontend`: None
