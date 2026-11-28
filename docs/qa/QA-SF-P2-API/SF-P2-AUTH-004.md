---
issue_id: "SF-P2-AUTH-004"
name: Forgot password timing reveals accounts
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### Forgot-password hashes and sends mail synchronously only for real accounts, so latency reveals which emails exist.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security: account enumeration (timing)
> - **Observation:** PasswordResetController::forgot (backend/app/Http/Controllers/Auth/PasswordResetController.php:20-24) returns immediately for unknown or deactivated emails, but for active ones EmailCodes::send (backend/app/Services/EmailCodes.php:24-38) runs Hash::make (bcrypt about 0.2 s), an upsert and a synchronous notify (EmailCodeNotification does not implement ShouldQueue, backend/app/Notifications/EmailCodeNotification.php:9).
> - **Root Cause:** Work is done inline on only one branch.
> - **Impact:** Body is uniform (202) but response time differs by hundreds of ms, enabling enumeration at 3 requests/min per IP and more across IPs.
> - **Action Items:**
>   - [ ] `Backend`: Queue the notification (ShouldQueue) and perform the hash work on both branches, or dispatch the whole send as a queued job so the request path is identical for known and unknown emails.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** forgot now defers lookup, hashing and mail until after the response (backend/app/Http/Controllers/Auth/PasswordResetController.php:22-26), so the request path is identical for every email. Mail failures in the deferred closure are reported, not surfaced to the client (acceptable for an always-202 endpoint).
> - **Sign-off:** 
