---
issue_id: "SF-P1-CORE-174"
name: "DemoFootageTest fails in rec1 container"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# `DemoFootageTest` "refuses without the allow flag, outside local..." fails when run inside the rec1 app container, because the override pins `APP_ENV=local` and the real env beats `phpunit.xml`; nothing documents how to run the test.

## Summary

### Description

In the rec1 app container `php artisan test --filter=DemoFootageTest` gives 7 passed, 1 skipped, 1 failed (`backend/tests/Feature/Demo/DemoFootageTest.php:166`, "0 is identical to 1"). The test comments "APP_ENV is testing here" (line 161) but the container env says `local`. With `-e APP_ENV=testing` it passes (8 passed, 1 skipped). The pin test skips unless `tools/` and `docker-compose.yml` sit next to `backend/`, which the stock container does not have. `docs/demo/footage.md:38` names the test but gives no run command.

### Expected behavior

* The footage doc says how to run the test (APP_ENV=testing, with the repo files mounted).

### Actual behavior

* A plain run in rec1 fails one test and skips the pin test.

### Suggested Action Items

- [x] `Docs`: add one line under `docs/demo/footage.md:38`: run with `-e APP_ENV=testing` and note the pin test needs `tools/` and `docker-compose.yml` beside `backend/`.

### Screenshots

None. Not visual.

## Detail

**Issue classification:** Wishlist, Low. Pre-existing, not caused by this diff (confirmed by the passing run with `APP_ENV=testing`).

**Root cause:** Container env beats `phpunit.xml`; the test assumes it does not.

**Evidence:**

- Test run in rec1 (project rec1, observed by the task session): plain run 1 failed; `-e APP_ENV=testing` 8 passed, 1 skipped; with the two compose files copied into the container 9 passed, 259 assertions, 0 skipped.

**Not checked:** I did not rerun the container myself; the numbers come from the brief.

## History

- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). `docs/demo/footage.md` (Test bullet under "How it works") now gives the exact commands: copy `compose.rec.yml` and `docker-compose.yml` next to `backend/` in the rec1 app container, then `exec -e APP_ENV=testing app php artisan test --filter=DemoFootageTest`, with the expected counts. Not run: rec1 was not started by this batch. Fix commit 661b144 (branch claude/low-wishlist-batch-771197); no PO decision is recorded for this item, QA verified the fix in QA-SF-P1-LOWBATCH on 2026-12-24.
