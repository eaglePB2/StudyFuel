---
issue_id: "SF-P1-CORE-116"
name: "compose.it.yml has no pinning test"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Nothing tests that `compose.it.yml` keeps the fake driver pin and that `docker-compose.yml` stays free of it; `rec1` has such a test.

## Summary

### Description

`backend/tests/Feature/Demo/DemoFootageTest.php:209-219` asserts the recorder override pins `PAYMENT_DRIVER` and that the dev stack file does not. No equivalent covers `tools/integration/compose.it.yml`. The runtime preflight (`run.mjs:60-83`) is the only guard.

### Expected behavior

* A test fails if `compose.it.yml` loses `PAYMENT_DRIVER: fake` or an empty Stripe/PayPal key on `app` or `queue`.

### Actual behavior

* Only the runtime preflight checks it.

### Potential Impact

* A refactor of the override could drop the pin; the preflight would still catch it, but only when someone runs the suite.

### Suggested Action Items

- [ ] `Tests`: add a Pest test beside `DemoFootageTest` reading `tools/integration/compose.it.yml` (it skips in the stock container like the rec one).

## Detail

**Issue classification:** Wishlist, Low. Missing test; the preflight covers the risk at run time.

**Root cause:** The override was added with a runtime guard but no static guard.

**Evidence:**

- `git diff main...HEAD --stat` shows no backend test file; `docker compose config` with the override resolves `PAYMENT_DRIVER: fake` on both services.

**Not checked:** Pest not run (no backend change).

## History

None yet.
