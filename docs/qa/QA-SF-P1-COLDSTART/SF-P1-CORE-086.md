---
issue_id: "SF-P1-CORE-086"
name: "Healthcheck flags valid and live"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# HEALTHCHECK flags are valid and applied to the running container.

**Test case:** `docker inspect sfhc-app-1 --format '{{json .Config.Healthcheck}}'` and a read of backend/Dockerfile:20.

**Result:** Interval 15 s, Timeout 10 s, StartPeriod 300 s, StartInterval 5 s, Retries 3. The curl `--max-time 8` stays under the 10 s timeout. `--start-interval` is accepted by Engine 29.10.2 (needs 25.0 or later). Container status: healthy.

**Conclusion:** Verified.
