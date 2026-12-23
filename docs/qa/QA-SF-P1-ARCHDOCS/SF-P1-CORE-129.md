---
issue_id: "SF-P1-CORE-129"
name: "Deployment matches compose files"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Diagram 09 shows the compose services, ports and the it1 and rec1 stacks as the config defines them.

**Test case:** Compared 09-deployment.svg with `docker-compose.yml`, `tools/integration/compose.it.yml` and `run.mjs`, `tools/demo-footage/compose.rec.yml` and `record.mjs`, `backend/Dockerfile`, `app_config.dart` and the root README.

**Result:** Services composer (one-shot), app, queue, db (postgres:18, pgdata, healthcheck), mailpit, adminer. Ports 127.0.0.1:8000, 5432, 8025 (UI), 8080; SMTP 1025 not published. App runs `frankenphp php-server` on :8000, queue `queue:work --tries=3 --sleep=1` on the same image. it1 ports 8107, 5447, 8130, 8131 and rec1 ports 8106, 5446, 8129 match the runners; both override PAYMENT_DRIVER=fake. Emulator default `http://10.0.2.2:8000/api` and `adb reverse tcp:8000 tcp:8000` match. Start-order and TCP arrows match depends_on.

**Conclusion:** Pass.
