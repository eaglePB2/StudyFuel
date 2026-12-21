---
issue_id: "SF-P1-CORE-082"
name: App container healthcheck works
type: Verification
status: Closed
module: "CORE"
---
### The Dockerfile HEALTHCHECK has the new timeouts and the running container reports healthy.
> [!check]  Detailed Verification
> - **Test Case:** Read `backend/Dockerfile:17`; `docker inspect sffix-app-1` health config and status.
> - **Result:** Test `curl -fsS --connect-timeout 2 --max-time 8 http://localhost:8000/up`, interval 15s, timeout 10s, start-period 60s, retries 3 (curl max-time 8 < timeout 10); status `healthy`.
> - **Conclusion:** Change is correct. Not verified: the Flutter `orders_flow_test` itself (no emulator run); `forgetOrder` is best effort and swallows a non-2xx answer silently.
