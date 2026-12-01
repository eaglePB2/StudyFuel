---
issue_id: "SF-P5-ORDR-003"
name: Dev command gating test checks only a predicate
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The test for 'command not registered outside local/testing' calls the static predicate, not the real registration.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** backend/tests/Unit/OrderStatusTest.php:33-35 asserts AppServiceProvider::devCommandsEnabled($env); the only registration check (backend/tests/Feature/Orders/DevAdvanceTest.php:9-11) runs in the testing env. If boot() stopped using the predicate, both would still pass. The code itself (backend/app/Providers/AppServiceProvider.php:38-40) is correct, and App/Console/Dev is not auto-discovered.
> - **Root Cause:** The predicate is tested, the wiring is not.
> - **Impact:** Low: a regression could expose orders:dev-advance in production unnoticed.
> - **Action Items:**
>   - [ ] `Backend`: Boot a fresh app with APP_ENV=production (e.g. subprocess `php artisan list`) and assert the command is absent.
>   - [ ] `Frontend`: None
