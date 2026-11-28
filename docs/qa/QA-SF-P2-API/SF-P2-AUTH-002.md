---
issue_id: "SF-P2-AUTH-002"
name: Login timing reveals unknown emails
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### Login does about 2.4x more hashing work for an unknown email than for a known one, so response time reveals which emails have accounts.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security: account enumeration (timing)
> - **Observation:** Measured in the app image at bcrypt cost 12: Hash::make plus a check about 0.42 s versus one check about 0.18 s. AuthController::login (backend/app/Http/Controllers/Auth/AuthController.php:35-39) calls Hash::make('x') (a full hash) and then Hash::check on the missing-user path, but only Hash::check for an existing user.
> - **Root Cause:** The dummy hash is generated per request instead of using one precomputed constant hash, so the equalising step adds work instead of matching it.
> - **Impact:** Defeats the 'same response for both' goal (docs/api/auth-v1.md:61; CLAUDE.md no enumeration). The 5/min throttle limits but, given 001, does not stop it.
> - **Action Items:**
>   - [ ] `Backend`: Compare against a static precomputed dummy bcrypt hash of the configured cost so both paths do exactly one Hash::check.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Login does exactly one hash check on every path (unknown: DummyHash::check, backend/app/Http/Controllers/Auth/AuthController.php:40-44; known: Hash::check line 45; deactivation checked after the hash, line 48). DummyHash at backend/app/Support/DummyHash.php:16 uses the configured hasher.
> - **Sign-off:** 
