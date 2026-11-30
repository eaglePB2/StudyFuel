---
issue_id: "SF-P1-CORE-011"
name: Browse test needs same-day seed
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### browse_flow_test.dart asserts "Mamak Express (demo)" is Closed, which is only true if BrowseDemoSeeder ran today, and nothing in the test or README says so.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test robustness
> - **Observation:** app/integration_test/browse_flow_test.dart expects the "Closed" badge on Mamak Express. backend/database/seeders/BrowseDemoSeeder.php:43 builds its hours with NO row for the current weekday, so "closed today" is only correct on the weekday the seeder last ran (the seeder says hours are rebuilt on every run). The test also assumes the demo shops exist at all and uses fixed copy (addresses, descriptions).
> - **Root Cause:** The test reads seeded data but does not seed it or state the precondition.
> - **Impact:** The test fails the day after seeding with an error that looks like an app regression (missing Closed badge), costing debug time.
> - **Action Items:**
>   - [ ] `Backend`: Document in backend/README.md (or the test header) that `php artisan db:seed --class=BrowseDemoSeeder` must be run the same day before the browse integration test.
>   - [ ] `Frontend`: Add a header comment to browse_flow_test.dart naming the precondition; optionally fail fast with a clear message if "Kopi Corner (demo)" is not found.
