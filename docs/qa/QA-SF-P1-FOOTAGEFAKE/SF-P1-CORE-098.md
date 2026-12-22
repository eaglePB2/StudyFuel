---
issue_id: "SF-P1-CORE-098"
name: "Dev stack unchanged"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The dev stack (`docker-compose.yml`) is untouched and never loads the override.

**Test case:** `git status --short`; read `docker-compose.yml`; grep for `compose.rec` and `PAYMENT_DRIVER`.

**Result:** `docker-compose.yml` is not in the diff and has no `PAYMENT_DRIVER`. Only `tools/demo-footage/record.mjs:19` (`COMPOSE`) references `compose.rec.yml`. Services `app` and `queue` named in the override exist in the base file.

**Conclusion:** Pass. Plain `docker compose -p studyfuel up` behaves as before.
