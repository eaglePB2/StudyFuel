---
issue_id: "SF-P1-CORE-108"
name: "App without composer fails opaquely"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Starting `app` without its dependencies on an empty vendor ends in a PHP fatal error instead of a clear message.

## Summary

### Description

The entrypoint no longer installs vendor, and `artisan key:generate` (`backend/docker/entrypoint.sh:9`) needs it. `docker compose up -d` and `run app` start the `composer` service first, so the normal paths work. `docker compose up -d --no-deps app` or `run --no-deps app` on a fresh clone skips it. With `set -e` the container then exits with a missing `vendor/autoload.php` error.

### Expected behavior

* The entrypoint prints one line saying to run `docker compose up -d` (or `run --rm composer`) when `vendor/autoload.php` is missing.

### Actual behavior

* A PHP "failed to open stream" fatal error and a restart-less exit.

### Potential Impact

* Rare, developer-only. Before this change the entrypoint installed vendor itself, so this is a small new failure mode.

### Suggested Action Items

- [ ] `Backend`: add a `[ -f vendor/autoload.php ] || { echo ...; exit 1; }` check before `key:generate`, or accept.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** The install moved out of the entrypoint; nothing checks that the dependency ran.

**Evidence:** `docker-compose.yml:26-29` (depends_on only guards Compose-driven starts), entrypoint.sh:9. Reasoned, no container started.

**Not checked:** The exact error text.

## History
