---
issue_id: "SF-P1-CORE-016"
name: Healthcheck works and reports healthy
type: Verification
status: Closed
module: "CORE"
---
### The container builds, starts and reports healthy through the new curl healthcheck on /up.
> [!check]  Detailed Verification
> - **Test Case:** docker compose up -d --build app; docker compose ps; docker inspect Config.Healthcheck and State.Health.Status; curl inside container.
> - **Result:** Build ok (FrankenPHP v1.14.0, PHP 8.5.13, Caddy v2.11.9); status Up (healthy); check is curl -fsS http://localhost:8000/up, interval 10 s, timeout 3 s, start period 60 s, 3 retries; curl present in image; base image admin-port check correctly overridden (admin endpoint disabled by php-server). entrypoint.sh still runs first.
> - **Conclusion:** backend/Dockerfile:14-15 is correct for this image.
