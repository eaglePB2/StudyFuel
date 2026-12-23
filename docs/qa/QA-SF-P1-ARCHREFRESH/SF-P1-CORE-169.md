---
issue_id: "SF-P1-CORE-169"
name: "Compose overrides trimmed safely"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Removing the scheduler blocks from compose.it.yml and compose.rec.yml is safe and the wording added is true.

**Test case:** `run.mjs:87,89` and `record.mjs:59,65` start only `app queue db mailpit`; `docker compose -f docker-compose.yml -f <override> config -q` on both files; grep for other references to the removed blocks in tools, docs/demo, app.

**Result:** Both configs parse (exit 0). No other reference to the blocks. `scheduler` depends on `app`, not the reverse, so starting only those four services cannot pull it in. The notes in `docs/demo/footage.md:20` and `app/README.md:129` match the runners. The edit to `app/README.md` is outside docs/ but is the integration README as the brief allows.

**Conclusion:** Closure of SF-P4-CHKO-146 is correct. Closing note form: see SF-P1-CORE-167.
