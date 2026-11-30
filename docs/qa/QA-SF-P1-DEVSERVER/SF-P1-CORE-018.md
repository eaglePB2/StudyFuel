---
issue_id: "SF-P1-CORE-018"
name: Port-only listen does not auto-HTTPS
type: Verification
status: Closed
module: "CORE"
---
### --listen :8000 serves plain HTTP only; nothing listens on 80 or 443 and no certificate is requested.
> [!check]  Detailed Verification
> - **Test Case:** Container logs, /proc/net/tcp and tcp6 listeners, curl -k https://localhost:8000/up.
> - **Result:** Logs: HTTP/2 and HTTP/3 skipped because they require TLS; Caddy serving PHP app on :8000; admin endpoint disabled. Only port 8000 listening. HTTPS request returns nothing.
> - **Conclusion:** Behaviour is correct; only the Dockerfile comment is misleading (SF-P1-CORE-010).
