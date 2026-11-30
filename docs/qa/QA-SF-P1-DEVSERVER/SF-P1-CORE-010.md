---
issue_id: "SF-P1-CORE-010"
name: Dockerfile listen comment is inaccurate
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### The Dockerfile comment says "http:// listen address" but the CMD passes `:8000`, which is a different thing (though the behaviour is correct).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation accuracy
> - **Observation:** backend/Dockerfile:18 reads "http:// listen address: plain HTTP only, no auto-HTTPS." but backend/Dockerfile:19 is `--listen :8000` with no `http://` scheme. Checked on the running container: Caddy logs "HTTP/2 skipped because it requires TLS" and "HTTP/3 skipped because it requires TLS" for addr ":8000"; /proc/net/tcp6 shows only port 0x1F40 (8000) listening (no 80 or 443); `curl -k https://localhost:8000/up` returns nothing. So `:8000` does NOT trigger auto-HTTPS: Caddy only auto-provisions certificates for site addresses with a hostname, and a bare port has none.
> - **Root Cause:** The comment describes an `http://:8000` form that was not used (or was dropped) in the final command.
> - **Impact:** A reader may think the scheme is what disables TLS and "fix" the CMD to a hostname (e.g. `localhost:8000`), which would turn on auto-HTTPS and a certificate prompt on the dev server.
> - **Action Items:**
>   - [ ] `Backend`: Reword backend/Dockerfile:18 to "`:8000` is a port-only address: plain HTTP, Caddy does not auto-HTTPS. Do not add a hostname." (or use `http://:8000` so comment and command match).
>   - [ ] `Frontend`: None

> [!check] 2026-11-30 Re-Audit
> - **Status:** Fixed
> - **Resolution:** backend/Dockerfile:19-20 now says `--listen :8000` is a bare port, plain HTTP, no auto-HTTPS; matches the verified behaviour.
> - **Sign-off:** 
