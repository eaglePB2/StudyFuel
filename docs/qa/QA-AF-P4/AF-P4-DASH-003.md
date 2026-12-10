---
issue_id: "AF-P4-DASH-003"
name: Demo seeder reseeds global RNG
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### DashboardDemoSeeder calls mt_srand(20261210), which fixes PHP's global random sequence for the rest of the process.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test hygiene
> - **Observation:** backend/database/seeders/DashboardDemoSeeder.php:44 seeds the global mt_rand. DashboardDemoSeederTest runs it twice in the Pest process; later tests that use mt_rand (Faker, factories) then repeat a sequence.
> - **Root Cause:** Fixed seed chosen for a repeatable demo, done with the global generator.
> - **Impact:** No failure seen (database is rolled back per test; the targeted run of 61 tests passed), but unique-value collisions in later factories are possible in principle.
> - **Action Items:**
>   - [ ] `Backend`: Use a local Random\Randomizer with a seeded engine (PHP 8.2+) or mt_srand(random_int(...)) after the run; low priority.
>   - [ ] `Frontend`: None.
