---
issue_id: "SF-P1-CORE-107"
name: "Vendor guard never refreshes stale vendor"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The composer service skips install whenever `vendor/autoload.php` exists, so a changed `composer.lock` after a pull is never applied.

## Summary

### Description

`docker-compose.yml:14` runs `[ -f vendor/autoload.php ] || composer install`. After `git pull` brings a new `composer.lock`, the service does nothing and `app` boots on old packages (missing class errors). The same limit existed in the old entrypoint, so this is not a regression. It also leaves a failed `post-autoload-dump` (exit non-zero after `autoload.php` is written) unrepaired on the next start.

### Expected behavior

* After a pull that changes `composer.lock`, `docker compose up -d` brings vendor up to date, or the README says to run `docker compose run --rm composer composer install`.

### Actual behavior

* Nothing is installed; the README mentions only `up -d --build` after `composer install/update` (`backend/README.md:164`).

### Potential Impact

* Developers see confusing 500 errors after dependency changes until they run composer by hand.

### Suggested Action Items

- [ ] `Decision`: always run `composer install` (it is a few seconds when vendor matches the lock; measure), or keep the guard and document the manual command.
- [ ] `Docs`: add the update command to `backend/README.md` near line 164.

## Detail

**Issue classification:** Wishlist, Low. Pre-existing behaviour carried into the new service, not a regression.

**Root cause:** The guard tests one file, not lock freshness.

**Evidence:** `docker-compose.yml:14`; `git show 29b2356^:backend/docker/entrypoint.sh` had the same guard. Reasoned, not run.

**Not checked:** The actual run time of `composer install` on an up-to-date vendor on the Windows bind mount.

## History
