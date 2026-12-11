---
issue_id: "SF-P1-CORE-022"
name: opcache timestamps off hides edits
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### `opcache.validate_timestamps=0` makes the speed-up safe only for plain PHP edits; the docs say "restart" but do not name the other cases that silently serve stale code.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Developer experience / documentation
> - **Observation:** backend/docker/php-dev.ini:1-4 turns timestamp checks off. Measured effect is real: register 0.48 to 0.55 s (6 of 6 requests) against 1.5 to 4.3 s before. Edits are not seen until `docker compose restart app queue` (backend/README.md:147-149). Two gaps: (1) php-dev.ini:3 says only "restart app", the README says "app queue"; the queue worker also keeps code in memory and needs the restart. (2) The README says "After editing PHP", but compiled Blade views (mail templates such as the code email) are PHP files that Laravel rewrites in place, and `composer install/update` adds or changes vendor files; with timestamps off both are served stale until restart. The failure is silent: the old behaviour keeps running.
> - **Root Cause:** The 1.8 s spike comes from opcache re-statting every PHP file over the Windows bind mount each `revalidate_freq` (2 s) interval; switching validation off removes it completely, at the cost of any automatic reload.
> - **Impact:** Medium for dev speed of iteration: a developer edits a controller, sees no change and debugs the wrong thing. Not a correctness bug in the shipped behaviour.
> - **Recommendation:** Keep the setting (it fixes a measured 1.5 to 4 s per request that was breaking the emulator tests). A larger `opcache.revalidate_freq` (for example 60) would cut the spikes to one per minute but leaves a 60 s stale window, which is the worse trade; it is not recommended. Instead: make the README line list the cases (PHP, Blade views, composer changes, config), fix the php-dev.ini comment to "restart app queue", and offer an opt-out (for example `OPCACHE_VALIDATE` env feeding `opcache.validate_timestamps`) for a developer on WSL2 where stat is cheap.
> - **Action Items:**
>   - [ ] `Backend`: Align backend/docker/php-dev.ini:3 with README (restart app and queue); extend README.md:147-149 with Blade views, composer and `.env`/config changes; optionally add an env-driven opt-out.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 404384f. `backend/docker/php-dev.ini:6` sets `opcache.validate_timestamps=1` (dev ini only); `backend/README.md:160-162` says only the queue worker needs a restart and a php-dev.ini change needs a rebuild. Config-only: an ini value in the image, no behaviour to unit test.
> - **Sign-off:** 
