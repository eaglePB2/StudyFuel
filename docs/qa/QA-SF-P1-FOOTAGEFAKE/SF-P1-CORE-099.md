---
issue_id: "SF-P1-CORE-099"
name: "Pins beat backend .env"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Container env set by the override wins over backend/.env, and the driver is read from env, not a cached config.

**Test case:** read `backend/config/services.php:32` (`env('PAYMENT_DRIVER')`, no default), `backend/bootstrap/cache/` (only packages.php, services.php, no config.php), Dockerfile (no `config:cache`).

**Result:** Laravel loads `.env` with an immutable repository, so variables already in the process env are not overwritten, including empty strings. No cached config can freeze a value. Both `app` and `queue` use the same anchor (`environment: *rec-env`). The `-e PAYMENT_DRIVER=fake` on exec was redundant and removal is safe; the preflight reads the resolved config in both containers.

**Conclusion:** Pass. Reported end-to-end preflight results (abort exit 2 on a stripe stack, pass on fake) match this reading. Not run by me (no stacks).
