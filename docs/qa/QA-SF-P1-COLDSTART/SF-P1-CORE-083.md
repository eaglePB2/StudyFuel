---
issue_id: "SF-P1-CORE-083"
name: "Fresh clone needs second up"
type: "Wishlist"
status: "Resolved"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# A fresh clone's first `docker compose up -d` aborts as unhealthy while composer still runs.

## Summary

### Description

With an empty `backend/vendor/`, the entrypoint runs `composer install` before the server starts. On the Windows bind mount this took about 22 min, far longer than the 300 s start-period. Docker marks `app` unhealthy and `up -d` exits with an error. The container keeps working and turns healthy later.

### Expected behavior

* The first `docker compose up -d` on a fresh clone finishes with exit 0, or the README says to expect a second run.

### Actual behavior

* `up -d` aborts at about 341 s with "unhealthy"; a second `up -d` starts the queue.

### Potential Impact

* Every new developer's first run looks like a failure. Not a regression: the old 60 s start-period failed sooner.

### Suggested Action Items

- [ ] `Decision`: accept the second `up -d`, or install vendor in a separate one-off step (`docker compose run --rm app composer install`)?
- [ ] `Docs`: backend/README.md:11-16 should state that a fresh clone may need `up -d` twice.

## Detail

**Issue classification:** Wishlist, Medium. Residual limitation of the cold-start fix, disclosed in the brief. Medium because it hits every fresh clone.

**Root cause:** backend/Dockerfile:20 start-period is a fixed 300 s, while backend/docker/entrypoint.sh:7 runs composer before the server listens and has no upper bound (timeout now 0).

**Evidence:**

- Brief measurement: empty vendor/, composer about 22 min, `up -d` aborted at 341 s, second `up -d` started the queue. Not re-run by QA.

**Not checked:** Behaviour on a faster disk (WSL2 filesystem) where composer may finish inside 300 s.

## History

- 2026-12-22: Resolved. One-shot `composer` compose service installs vendor before `app` starts (PO decision). Fresh-clone `up -d` exit 0 in 947 s, app healthy. Report: docs/qa/QA-SF-P1-COMPOSER1SHOT/QA-SF-P1-COMPOSER1SHOT-P00-Report.md (PASS).
