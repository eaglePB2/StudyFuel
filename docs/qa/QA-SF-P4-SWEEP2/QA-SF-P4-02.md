---
issue_id: "QA-SF-P4-02"
name: Code guess limit depends on client IP
type: Wishlist
status: Open
severity: Medium
module: "AUTH"
---
### The per-IP, per-code attempt budget (SF-P2-AUTH-006) is only as strong as `request()->ip()` and the cache store behind RateLimiter.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Abuse resistance / deployment dependency
> - **Observation:** Key is `email-code:` + sha1(user|purpose|code_hash|ip) (`backend/app/Services/EmailCodes.php:61`), counted with `RateLimiter::hit` (`:73`). (a) No `trustProxies` anywhere in `backend/bootstrap/app.php` or `app/`: behind a reverse proxy every client shares the proxy IP, so an attacker again burns the owner's code (the AUTH-006 bug returns); if proxies are later trusted too widely, a spoofed X-Forwarded-For gives unlimited guesses. (b) 5 guesses per IP: with IPv6 (a /64 is 2^64 addresses) or a botnet the total is 5 x N guesses per 1,000,000 codes; the route throttles `auth-reset` / `auth-verify` are per IP too. No global cap per code. (c) RateLimiter uses the default cache: `CACHE_STORE=database` (`.env.example:39`) works and the hit is committed with consume's transaction (callers return, not throw: `PasswordResetController.php:42-44`, `EmailVerificationController.php:22`); `array` in production counts nothing (fresh per request), `cache:clear` resets budgets. The old DB `attempts` counter had none of these dependencies.
> - **Root Cause:** Attempt state moved from the code row to IP-keyed cache.
> - **Impact:** Verified-correct on the stated rule, but production hardening is open (see CHKO-004 for the same proxy gap).
> - **Action Items:**
>   - [ ] `Backend`: Configure trusted proxies with the real proxy list; key IPv6 by /64; add a generous global per-code cap (for example 50) so many IPs still cannot brute force; refuse boot or log when the cache store is `array` outside testing; document the trade-off in `docs/api/auth-v1.md`.
>   - [ ] `Frontend`: None
