---
issue_id: "SF-P1-CORE-123"
name: "Containers diagram labels HTTPS, repo shows HTTP"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# Diagram 02 labels the app-to-API and admin-browser-to-API arrows "HTTPS", but nothing in the repo configures or documents TLS; the repo's own 09 diagram shows HTTP.

## Summary

### Description

Two arrows at the top of `02-containers.svg` carry the label "HTTPS". The repo only serves plain HTTP: `frankenphp php-server --listen :8000` (the Dockerfile comment says "plain HTTP with no auto-HTTPS"), the app default is `http://10.0.2.2:8000/api`, and diagram 09 draws `HTTP:8000`. The README itself says no production deployment is documented.

### Expected behavior

* The arrows say HTTP (or just "JSON API" and "browser"), or the note says "HTTPS in production, not configured in this repo".

### Actual behavior

* Two arrows say "HTTPS" with no source; 02 and 09 disagree on the same link.

### Potential Impact

* The diagram states a transport guarantee the repository cannot back up.

### Suggested Action Items

- [ ] `Docs`: change both labels to "HTTP" (local) or add a footer line that TLS is a deployment matter outside this repo; keep 02 and 09 consistent.

### Screenshots

None. Label text only; see `docs/architecture/src/02-containers.html` lines 50-51.

## Detail

**Issue classification:** Bug, Medium. Unsupported claim in a diagram under the "nothing invented" rule. The HTTPS labels on the Stripe/PayPal arrows are fine (the gateways call `https://` URLs).

**Root cause:** Generic C4 wording copied in without a source.

**Evidence:**

- `backend/Dockerfile:24-25` (plain HTTP, no auto-HTTPS), `app/lib/core/config/app_config.dart:5` (`http://10.0.2.2:8000/api`), `docker-compose.yml` (no TLS service), `09-deployment.svg` text "HTTP:8000", README "No production deployment is documented in the repo".

**Not checked:** Any deployment outside the repo.

## History

None yet.
