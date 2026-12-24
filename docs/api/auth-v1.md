# Auth API v1 (SF-P2)

The contract between `backend/` and `app/` for phase SF-P2 Auth. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1/auth` (the app's `API_BASE_URL` already ends in `/api`).

## Rules
- Every request and response is JSON. Clients send `Accept: application/json`.
- Authenticated calls send `Authorization: Bearer <token>`. Tokens are Sanctum personal access tokens, one per device, expiring after 30 days (`sanctum.expiration = 43200`).
- Only students self-register. `register` never accepts a `role`; partners and admins are created by an admin (AF phase) and arrive already verified.
- Roles are enforced on the server. The app only uses `user.role` to pick a shell.

## Errors
| Status | Body | When |
|---|---|---|
| 422 | Laravel default `{message, errors: {field: [msg]}}` | Field validation |
| 401 | `{message, code: "unauthenticated"}` | Missing, expired or revoked token |
| 403 | `{message, code}` | `account_deactivated`, `email_unverified` |
| 422 | `{message, code}` (no `errors`) | `invalid_credentials`, `invalid_code`, `code_expired`, `too_many_attempts` |
| 429 | `{message, code: "throttled", retry_after}` | Rate limit hit; `retry_after` in seconds |

The app shows its own copy per `code`; `message` is a fallback for unknown codes.

## User resource
```json
{
  "id": 12,
  "name": "Aina Rahman",
  "email": "aina@student.example.edu",
  "phone": "+60123456789",
  "role": "student",
  "email_verified": false,
  "created_at": "2026-11-28T10:00:00Z",
  "avatar_url": null
}
```
`role` is `student | merchant | admin`. `phone` is E.164 or `null` (admin-created accounts may have none). `avatar_url` is an absolute URL built from the request host (`url('/avatars/<file>')`, so the emulator's `10.0.2.2` works) or `null` when no avatar is set; see [profile-v1.md](profile-v1.md).

## Email codes
Verification and password reset use the same mechanism: a 6-digit code sent by email (Mailpit locally). No links, so the app needs no deep-link handling.
- One table `email_codes`: `user_id`, `purpose` (`verify | reset`), `code_hash`, `attempts`, `expires_at`, `created_at`. A new code for the same user and purpose replaces the old one.
- The code is stored hashed, expires after 15 minutes, and allows 5 wrong attempts **per client IP** before it is burned for that IP (`too_many_attempts`; request a new one). Counting per IP means a stranger's wrong guesses cannot lock the real owner out from another IP. Trade-off: an attacker with N IPs gets 5N guesses per code out of 1,000,000 (and every `/password/forgot` issues a fresh code), so the real limits are the per-IP throttles below. The `email_codes.attempts` column is no longer used.
- A used code is deleted.

## Endpoints

### `POST /register` (guest)
```json
{ "name": "Aina Rahman", "email": "aina@student.example.edu", "phone": "012-345 6789",
  "password": "...", "password_confirmation": "...", "device_name": "Pixel 8" }
```
- `email`: required, trimmed and lower-cased before validation, valid, max 255, unique, and its domain (after `@`, case-insensitive) must equal one of `config('studyfuel.allowed_student_email_domains')` or be a subdomain of one (`graduate.utm.my` passes with `utm.my`; `evilutm.my` does not). Error key `email`, message names it as "a university email".
- `phone`: required, Malaysian mobile. Strip spaces and dashes; accept `01XXXXXXXX(X)`, `601…`, `+601…`; store `+601…`.
- `password`: min 8, at least one letter and one number, confirmed.
- `name`: required, max 100. `name` and `device_name` (here and on login) reject NUL and other control characters with 422.
- A concurrent register that races past the unique check hits the unique index and gets the same 422 on `email` (never a 500).

**201** `{ "token": "...", "user": User }` with `email_verified: false`. A verify code is emailed.

### `POST /login` (guest), throttled 5/min per email+IP
```json
{ "email": "...", "password": "...", "device_name": "Pixel 8" }
```
**200** `{ "token": "...", "user": User }`. An unverified student still gets a token; the app sends them to the verify screen.
**422** `invalid_credentials` (wrong email or password, same response for both). **403** `account_deactivated`.

### `POST /logout` (auth)
Revokes the current token only. **204**.

### `GET /me` (auth)
**200** `{ "user": User }`. The app calls this on start-up to restore the session; **401** means drop the stored token.

### `POST /email/verify` (auth), throttled 10/min per user
```json
{ "code": "483920" }
```
**200** `{ "user": User }` with `email_verified: true`. Already verified: **200**, no-op.
**422** `invalid_code` / `code_expired` / `too_many_attempts`. **429** `throttled` past 10 requests a minute.

### `POST /email/resend` (auth), throttled 1/min per user
**202** `{ "message": "..." }`. Already verified: **202**, nothing sent.

### `POST /password/forgot` (guest), throttled 3/min per IP
```json
{ "email": "..." }
```
**202** always, whether or not the account exists (no account enumeration). Sends a reset code only to an existing, active account.

### `POST /password/reset` (guest), throttled 5/min per IP
```json
{ "email": "...", "code": "483920", "password": "...", "password_confirmation": "..." }
```
**204**. Revokes **all** the user's tokens; the user signs in again. **Every** failure on this guest route is `invalid_code`: unknown or deactivated account, wrong, expired or burned code (`code_expired` and `too_many_attempts` are never returned here, only by `/email/verify`; otherwise they would reveal that the account exists). The app shows one "wrong or expired code, request a new one" message.
Resetting also marks the email verified (receiving the code proves inbox control).

## Account states
- `deactivated_at` (nullable timestamp) on `users`. A deactivated account cannot log in (403), and any authenticated call with an old token returns 403 `account_deactivated`. Setting it (AF phase) also revokes the user's tokens.
- `User implements MustVerifyEmail`, with `sendEmailVerificationNotification()` overridden to send a code. The `verified` middleware alias is `EnsureEmailIsVerified`, which answers 403 `email_unverified` as JSON. Browse, checkout, orders and the partner routes use it; the auth and profile routes do not.

## Out of scope for P2
Profile edit and change password (P6), admin-created accounts and set-password emails (AF), Google sign-in (dropped).
