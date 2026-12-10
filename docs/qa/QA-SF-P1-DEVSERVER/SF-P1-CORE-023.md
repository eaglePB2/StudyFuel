---
issue_id: "SF-P1-CORE-023"
name: Queue worker has no restart policy
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### The new `queue` service has no `restart:` policy and failed mail jobs keep the plaintext code with no visible signal.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Reliability of the dev setup
> - **Observation:** (1) docker-compose.yml `queue` service has no `restart:` entry; if `queue:work` exits (fatal error, or after a manual `docker compose stop app` cascade) register still returns 201 and no code mail is ever sent, with no error to the client. (2) Failure test: with Mailpit stopped, register returned 201 in about 0.5 s, the account was committed, the job failed after 3 tries (about 12 s, `Connection could not be established`) and one row stayed in `failed_jobs`; the 6-digit code is in that row's payload in plaintext. The user can recover through the existing resend endpoint, and the old synchronous behaviour (register rolled back on mail failure) no longer applies; this is the intended trade of queueing and is acceptable, but it is a behaviour change worth stating.
> - **Evidence:** Reproduced: `docker compose stop mailpit`, POST /api/v1/auth/register, wait 25 s, `select count(*), exception from failed_jobs` returned 1 row with the TransportException. Cleaned up with `php artisan queue:flush`.
> - **Root Cause:** Minimal queue service; failure path not considered in the diff or README.
> - **Impact:** A silently dead worker looks like "no email arrives"; failed rows hold live codes (they expire in 15 minutes, dev database only).
> - **Action Items:**
>   - [ ] `Backend`: Add `restart: unless-stopped` to the `queue` service; add a README line: "No email? check `docker compose logs queue` and `failed_jobs`", and that register no longer rolls back when mail fails (user uses resend); consider `queue:work --max-time=3600` so the worker also picks up code changes regularly.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `docker-compose.yml:19` has `restart: unless-stopped` on the queue service; `backend/README.md:163-166` explains queued mail, `failed_jobs` and `queue:failed`. The optional `--max-time` was not added.
> - **Sign-off:** 
