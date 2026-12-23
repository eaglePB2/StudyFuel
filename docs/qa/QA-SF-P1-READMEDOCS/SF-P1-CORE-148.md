---
issue_id: "SF-P1-CORE-148"
name: "ADR 0001 matches the Dockerfile and compose"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# ADR 0001 matches backend/Dockerfile, php-dev.ini and docker-compose.yml, and meets the acceptance of SF-P1-CORE-084.

**Test case:** Read each claim in the diff of docs/decisions/0001-frankenphp-dev-server.md against backend/Dockerfile (24 lines), backend/docker/php-dev.ini, docker-compose.yml, backend/.env.example and EmailCodeNotification.php.

**Result:** FROM is line 1 and CMD line 24; HEALTHCHECK is line 21 with `--start-period=300s --start-interval=5s`; the 244 s cold start is in the Dockerfile comment (lines 17-20); php-dev.ini:6 `opcache.validate_timestamps=1` and :8 `max_execution_time=300`; the one-shot `composer` service gates `app` with `service_completed_successfully`; `queue` runs `queue:work --tries=3 --sleep=1` with `restart: unless-stopped`; `QUEUE_CONNECTION=database` at .env.example:37; EmailCodeNotification lines 12 and 21 unchanged and correct; SF-P1-CORE-022 and -023 are Closed. 084 acceptance: line refs fixed (yes), validate_timestamps superseded (yes), 300 s start-period and max_execution_time sentence (yes).

**Conclusion:** Pass. The three acceptance points of SF-P1-CORE-084 are met by the text; the issue file itself was not edited (see wishlist SF-P1-CORE-145 for a drift risk).
