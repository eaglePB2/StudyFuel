---
issue_id: "SF-P1-CORE-110"
name: "Install ordering and partial install safe"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# `key:generate` always runs after vendor exists, and an interrupted install is retried.

**Test case:** Read `backend/docker/entrypoint.sh` and `docker-compose.yml:14` against Composer's install order; builder's evidence for the real run.

**Result:** `app` starts only after `composer` exits 0, so `artisan key:generate` has vendor (builder's fresh-clone run: app healthy, queue running, `/up` 200). Composer writes `vendor/autoload.php` in its autoloader step after all packages are extracted, so an install killed mid-way leaves no `autoload.php`; the next `up -d` repeats the install (reasoned from Composer's order, not run). The one gap, `post-autoload-dump` failing after `autoload.php` exists, is logged in 107. Two stacks sharing one empty `backend/vendor` could race, but that needs two first starts at once and was not tested.

**Conclusion:** Pass.
