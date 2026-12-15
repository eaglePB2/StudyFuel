---
issue_id: "SF-P1-CORE-026"
name: Runner leaks admin password in errors
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### The runner puts the one-run admin password into the error text and the process list, although its own comment says it is never printed.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security / credential exposure (tooling), `tools/demo-footage/record.mjs`
> - **Observation:** `artisan()` passes `-e ADMIN_DEMO_PASSWORD=<pw>` as a command argument (`record.mjs:39`). `run()` throws `` `${cmd} ${a.join(' ')} failed:...` `` on any non-zero exit (`record.mjs:32`), so a failing `studyfuel:demo-footage base` (or any state call, `record.mjs:43,65`) prints the full argument list, password included, to the console and any CI/terminal log. The comment at `record.mjs:27` says "never printed".
> - **Evidence:** Static trace (no docker run allowed in this audit): `artisan('studyfuel:demo-footage','base')` -> `run('docker', [..., '-e', 'ADMIN_DEMO_PASSWORD=Fp...', ...])` -> `throw new Error(`docker compose ... -e ADMIN_DEMO_PASSWORD=Fp... failed`)`. Reproduce: make the seeder fail (e.g. stop the db container) and read the thrown message.
> - **Root Cause:** Secret travels in argv and the generic error formatter echoes argv.
> - **Impact:** Medium. The password is random, per run and only valid for the throw-away rec1 database, so exposure is limited, but it breaks the stated rule (no credentials printed) and the value is also visible in `ps` on the host/container.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Pass the secret by name only (`-e ADMIN_DEMO_PASSWORD` with the value in `env`, which `docker compose exec` forwards) and redact it in the `run()` error message.

> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `record.mjs:28` puts the password in the spawn env only; `record.mjs:39` passes `-e ADMIN_DEMO_PASSWORD` by name, so the value is in no argv. `run()` error text now prints only the first 4 args (`record.mjs:26`, `a.slice(0, 4)`), and the only other use of the password is the Playwright child env (`record.mjs:119`), never printed. Grep finds no other argv or message use.
> - **Sign-off:** 
