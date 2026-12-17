---
issue_id: "SF-P4-CHKO-130"
name: webRoutedIn checks only web.php
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The new in-process helper proves production has no dev routes in routes/web.php only, where the old subprocess saw the whole booted app.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage
> - **Observation:** backend/tests/Pest.php:181-203 requires routes/web.php into a throwaway Router. A dev route added in routes/api.php, a provider or a package would no longer be caught. State leaks were checked: Route facade and app env are both restored in finally (Facade::swap also rebinds the container 'router'); web.php has no top-level functions, classes or named duplicates that break a second require; devCommandsEnabled(app()->environment()) reads the swapped env, so production returns false and local/testing true.
> - **Root Cause:** Speed fix replaced a boot-level check with a file-level one.
> - **Impact:** Low: the route is only defined in web.php today.
> - **Action Items:**
>   - [ ] `Backend`: Add one assertion that the real app's route collection (production env test, or app()->make Router) has no uri containing dev/ ; or document the limit in the docblock.
>   - [ ] `Frontend`: None
