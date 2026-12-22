---
issue_id: "SF-P1-CORE-109"
name: "Compose graph and overlay correct"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The composer service, app dependency and rec overlay resolve as intended.

**Test case:** `docker compose config -q` and the merged `-f docker-compose.yml -f tools/demo-footage/compose.rec.yml config`, read against `docker-compose.yml:7-30`.

**Result:** Valid. `app` depends on `composer` (`service_completed_successfully`) and `db` (`service_healthy`); `queue` waits for `app` healthy, so it also waits for vendor. `composer` overrides the entrypoint to `sh -c`, so the `.env` copy and `key:generate` do not run in it, and its healthcheck is disabled. Under the overlay `composer` has no environment (it never needs a payment or mail pin) and `app`/`queue` keep `PAYMENT_DRIVER: fake`. Three services build the same context; the image is built from the same cache and `app` and `queue` already did this. Image names differ per service, no clash. A failed install makes `up -d` return an error naming `composer`, which is clearer than the old unhealthy abort.

**Conclusion:** Pass.
