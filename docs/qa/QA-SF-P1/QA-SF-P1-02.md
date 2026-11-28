---
issue_id: "QA-SF-P1-02"
name: Dev ports bound to all interfaces
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### Postgres, Adminer and API ports are published on all host interfaces with trivial credentials.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Dev-environment hardening
> - **Observation:** docker-compose.yml:8, :27, :48 publish `"${PORT}:..."` without a host IP, so db (studyfuel/studyfuel) and Adminer are reachable from the LAN.
> - **Root Cause:** Ports lack the `127.0.0.1:` prefix.
> - **Impact:** On shared university or cafe Wi-Fi, others can reach the dev DB. Android emulator still works via 10.0.2.2 with loopback binding.
> - **Action Items:**
>   - [ ] `Backend`: Prefix published ports with `127.0.0.1:` (db, adminer, mailpit UI; app optional if physical-device testing is not needed).
>   - [ ] `Frontend`: None
