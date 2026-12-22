---
issue_id: "SF-P1-CORE-117"
name: "Isolation and fake driver enforced"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The it1 stack cannot touch `studyfuel` or `rec1`, and the fake payment driver is enforced and checked.

**Test case:** Ran `docker compose -p it1 -f docker-compose.yml -f tools/integration/compose.it.yml config` with the runner's ports (config only, no container started). Read every command in `run.mjs`.

**Result:** Project name `it1`; volumes and network `it1_pgdata`, `it1_default`; published ports 8107, 5447, 8130, 8131 (not 8000/5432/8025/8080/8106/5446/8129; all bound to 127.0.0.1 by the base file). Every docker call in `run.mjs` carries `-p it1`; none touches another project. `PAYMENT_DRIVER: fake` and empty Stripe/PayPal secrets on `app` and `queue`. Preflight reads the resolved `config('services.payment_driver')` (key exists, `backend/config/services.php:32`) and exits 2 unless `fake`; the queue is checked after the reset because it crash-loops until `jobs` exists. Dev DB and cache are per project (`CACHE_STORE=database`), so `cache:clear` does not hit `studyfuel`. Nothing prints a secret: only the driver name and failed-command output are printed, and the compose values are dev test values. Shared: the `./backend` bind mount (vendor, `storage/`), same as `rec1`.

**Conclusion:** Pass.
