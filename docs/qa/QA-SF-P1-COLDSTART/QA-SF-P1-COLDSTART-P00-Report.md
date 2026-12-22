---
phase: "P1"
module: "Foundation (CORE) - healthcheck and cold start"
date: "2026-12-22"
auditor: Ian
bugs: 0
wishlists: 3
passes: 3
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core

**Verdict: PASS.** Uncommitted diff to three dev-container files: HEALTHCHECK start-period 60 s to 300 s with a 5 s start-interval, composer install with no process timeout, and `max_execution_time=300` in the dev ini. Flag syntax is valid and live in the running container. The ini is used only by the dev image, and the queue (CLI) keeps limit 0. No Bug. Three Wishlist items: a fresh clone with empty vendor/ still needs a second `up -d` (composer outlasts the start-period), the margin over the measured 244 s cold start is thin, and ADR 0001 line references are stale. No UI changed, so no axe run.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-083](SF-P1-CORE-083.md) | A fresh clone's first `docker compose up -d` aborts as unhealthy while composer still runs | Medium | None |
| [SF-P1-CORE-084](SF-P1-CORE-084.md) | ADR 0001 has stale line references and a wrong opcache value | Low | None |
| [SF-P1-CORE-085](SF-P1-CORE-085.md) | The 300 s start-period leaves about 56 s of margin over the measured cold start | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-086](SF-P1-CORE-086.md) | HEALTHCHECK flags are valid and applied to the running container |
| [SF-P1-CORE-087](SF-P1-CORE-087.md) | The dev ini is baked only into the dev image, and the 300 s limit does not reach the queue |
| [SF-P1-CORE-088](SF-P1-CORE-088.md) | COMPOSER_PROCESS_TIMEOUT applies to the composer call only and the script parses |

## 4. Scope and method

Uncommitted diff vs HEAD 46a6f90: backend/Dockerfile:17-20, backend/docker/entrypoint.sh:6-7, backend/docker/php-dev.ini:7-8. Read-only checks against the running sfhc stack (`docker inspect`, `php -i`, `php -r` in sfhc-app-1 and sfhc-queue-1), `sh -n`, and a grep of docs and compose files. Timing figures (244 s cold first request, ~22 min composer, 45-47 s cold `up`) come from the brief and were not re-measured. No automated test suite covers these files. Diff is under 200 lines, so no second pass.

## 5. Not checked

- Cold-reboot and empty-vendor timings (supplied by the brief).
- Whether PHP's timer on FrankenPHP counts wall-clock or CPU time. The measured log line supports the change either way.
- Windows Docker Desktop versions other than Engine 29.10.2 (`--start-interval` needs 25.0 or later).

## 6. Re-audits

None.
