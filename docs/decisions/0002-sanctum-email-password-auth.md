# 0002. Laravel Sanctum with email and password, no Firebase

- Status: Accepted
- Date: 2026-11-28 (present in the first commit of `CLAUDE.md`, `382b66f`, "Initial commit: project rules and gitignore"; the auth API followed in `f0c7e4f` the same day)
- Scope: how users prove who they are and how roles are enforced, for the API and the app. The admin panel uses the same `users` table with a session login (see [0004](0004-filament-admin-panel.md)).

## Context

The 2023-24 system used Firebase for members and partners, and the Laravel API trusted a Firebase uid sent in the request body ([legacy reference](../reference/legacy-fyp/README.md), "Known flaws"; [case study](../case-study.md), comparison table). Members, partners and admins were separate tables with separate logins. The legacy student login also offered Google sign-in.

The rebuild needed one account model for three roles, with the server as the only place that decides what a role may do.

## Decision

Laravel Sanctum personal access tokens, email and password only. No Firebase anywhere ([CLAUDE.md](../../CLAUDE.md), Stack decisions, "Auth").

- **Tokens.** One token per device, expiring after 30 days (`sanctum.expiration = 43200`). Logout revokes the current token only ([auth-v1.md](../api/auth-v1.md), Rules and `POST /logout`).
- **Students self-register, and only students.** `register` never accepts a `role`. The email domain must equal an entry of `config('studyfuel.allowed_student_email_domains')` or be a subdomain of one (`graduate.utm.my` for `utm.my`, never `evilutm.my`), which comes from the `STUDYFUEL_STUDENT_EMAIL_DOMAINS` env variable, not from code ([backend/config/studyfuel.php](../../backend/config/studyfuel.php), [backend/app/Http/Requests/Auth/RegisterRequest.php](../../backend/app/Http/Requests/Auth/RegisterRequest.php)::universityEmail).
- **Email must be verified before ordering.** `User` implements `MustVerifyEmail` and sends a 6-digit code instead of a link, so the app needs no deep-link handling ([backend/app/Models/User.php](../../backend/app/Models/User.php), [auth-v1.md](../api/auth-v1.md), "Email codes"). The `verified` route alias points to [backend/app/Http/Middleware/EnsureEmailIsVerified.php](../../backend/app/Http/Middleware/EnsureEmailIsVerified.php), which answers a JSON 403 `email_unverified` instead of the stock redirect. The domain check alone proves nothing; verifying proves the student controls the inbox (CLAUDE.md).
- **Merchants and admins are never self-registered.** An admin creates them ([0006](0006-invite-links-for-new-accounts.md)).
- **Every role check is on the server.** Route groups stack `auth:sanctum`, `active`, `verified` and `student` or `merchant` middleware ([backend/routes/api.php](../../backend/routes/api.php), [backend/bootstrap/app.php](../../backend/bootstrap/app.php) for the aliases). Admin screens use policies, for example [backend/app/Policies/AdminPolicy.php](../../backend/app/Policies/AdminPolicy.php)::superAdmin. The app reads `user.role` only to choose a shell ([auth-v1.md](../api/auth-v1.md)).

## Alternatives rejected

- **Firebase auth.** Named as excluded ("No Firebase anywhere") in CLAUDE.md. The legacy design trusted a Firebase uid sent by the client; the reference notes list that as a flaw not to repeat. No further comparison is recorded.
- **Google sign-in.** Listed as "dropped" in the auth contract's out-of-scope section ([auth-v1.md](../api/auth-v1.md)); no reason is recorded.
- **Domain check without verification.** CLAUDE.md states it proves nothing about the person, which is why `MustVerifyEmail` is required.
- **Separate tables and logins per role.** Replaced by one `users` table with a role ([legacy reference](../reference/legacy-fyp/README.md)).

## Consequences

- One token mechanism for the mobile app and one account table for all roles; the Filament panel reuses the same table with the `web` guard.
- Unverified students get a token at login and are sent to the verify screen; the server, not the app, blocks browse, checkout and orders until verification ([auth-v1.md](../api/auth-v1.md), "Account states").
- A deactivated account is refused at login and on any later call with an old token (403 `account_deactivated`).
- Verification and password reset use per-IP attempt limits and route throttles instead of lockout per account; the trade-off is written in [auth-v1.md](../api/auth-v1.md), "Email codes".
- Allowed domains are configuration: deployments must set `STUDYFUEL_STUDENT_EMAIL_DOMAINS`. The code default is an empty list ([backend/config/studyfuel.php](../../backend/config/studyfuel.php)); with an empty list no student can register. `backend/.env.example` seeds the list with `student.example.edu` plus Malaysian university domains taken from the PO's own notes (not verified by us); further candidates are listed there as comments, not enabled (decided 2026-12-24).
