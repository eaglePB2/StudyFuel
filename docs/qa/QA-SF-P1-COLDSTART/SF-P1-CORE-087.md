---
issue_id: "SF-P1-CORE-087"
name: "Dev ini scope and queue unaffected"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The dev ini is baked only into the dev image, and the 300 s limit does not reach the queue.

**Test case:** grep for `php-dev.ini`; read backend/Dockerfile:12 and docker-compose.yml (`app` and `queue` both `build: ./backend`, no target or prod file); `php -i` in sfhc-app-1; `php -r 'echo ini_get("max_execution_time");'` in sfhc-queue-1.

**Result:** Only backend/Dockerfile:12 copies the ini (to conf.d/zz-dev.ini), and only the one dev docker-compose.yml builds that Dockerfile. The container's zz-dev.ini contains the new line. CLI reports `max_execution_time => 0` in both containers, so `queue:work` has no limit; the 300 s applies to web requests.

**Conclusion:** Verified.
