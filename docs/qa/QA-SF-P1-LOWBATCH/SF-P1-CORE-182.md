---
issue_id: "SF-P1-CORE-182"
name: "Footage test commands match the test"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The new Test bullet in `docs/demo/footage.md:39-48` uses paths that agree with `DemoFootageTest` and the compose mount (closes SF-P1-CORE-174).

**Test case:** Compare the commands with `backend/tests/Feature/Demo/DemoFootageTest.php:208-220`, `docker-compose.yml:17-18` (`./backend:/var/www/html`) and the 174 / RECMAIL facts.

**Result:** `base_path('../tools/demo-footage/compose.rec.yml')` is `/var/www/html/../tools/...` = `/var/www/tools/demo-footage/compose.rec.yml`; `dirname($file, 3)` is `/var/www`, where the test reads `docker-compose.yml`. Both copy targets match. The counts (9 passed 0 skipped; 8 passed 1 skipped with `APP_ENV=testing` only; 1 failed without it) match 174's recorded runs, and the doc says it was assembled, not re-run. Not checked: `mkdir -p /var/www/tools/...` permission for the exec user, `docker compose -p rec1 exec` without `-f` files, the command itself (rec1 not started).

**Conclusion:** Pass on paths and counts; the command is unrun.
