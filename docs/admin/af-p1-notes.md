# AF-P1 Accounts: implementation notes

How the AdminFuel accounts slice is built and run. The behaviour itself is in `af-p1-accounts.md`.

## Run it
```
docker compose up -d --build        # app, queue, db, mailpit, adminer; migrations are not automatic
docker compose exec app php artisan migrate
docker compose exec app php artisan studyfuel:make-admin you@example.com "Your Name"
```
The command mails an invite (Mailpit at http://localhost:8025, needs the `queue` service). Open the link, set a password, then sign in at http://localhost:8000/admin/login.

Local demo super admin (optional): set `ADMIN_DEMO_PASSWORD` in `backend/.env` to a value of your choice and run `php artisan db:seed`. It creates `admin@studyfuel.test`, already verified. Empty or unset = skipped with a warning. There is no default password anywhere.

Tests: `docker compose exec app php -d memory_limit=1G vendor/bin/pest` (the default 128M runs out in the old `PickupTokenTest` backfill once Filament is loaded; admin tests are in `backend/tests/Feature/Admin`).

## Env vars
| Var | Purpose |
|---|---|
| `ADMIN_DEMO_PASSWORD` | password of the local demo super admin; local/testing only; empty = not seeded |
| `STUDYFUEL_TIMEZONE` | existing; the panel shows all times in it |

## Stack choices
- Filament v5 (`filament/filament ^5.12`), needs PHP `intl` and `zip` (both added to `backend/Dockerfile`).
- Assets are published to `backend/public/{css,js,fonts}` with `php artisan filament:assets` and committed, so nothing loads from a CDN. Filament v5 ships Inter itself and serves it locally. The stock avatar provider calls ui-avatars.com, so `InitialsAvatarProvider` replaces it. After a Filament upgrade run `filament:assets` again and commit.
- The invite page (`resources/views/invite`) uses the same Inter file and the brand mark in `public/brand/`.
- Colours are set in `AdminPanelProvider`: primary `#004AAD` at shade 600, success `#7ED957` at 400 (darker shades carry text), grey scale below.
- **Decision: #808080 is a brand token, not a text colour.** It is 3.6:1 on dark surfaces (`#2a2a2a`) and 3.9:1 on white. Panel `gray` 400 is `#a1a1a1` (secondary text on dark, 5.4:1 on `#2a2a2a`), 500 is `#6b6b6b` and 600 `#525252` (secondary text on light, 5.3:1 and 7.8:1 on white). Filament uses gray-400 for dark-mode text and gray-500/600 for light-mode text, so one shade cannot do both. Checked by axe in light and dark in the e2e spec.

## How it fits together
- **One service writes accounts**: `App\Services\Admin\Accounts` (create, update, resend invite, send reset, deactivate, reactivate, make super admin). Rules (self, last active super admin, email only while Invited, wrong state) live there and throw `AccountRuleException`; the panel turns that into a red notification (`AccountActions::guard`). Every change runs in one DB transaction with its audit entry and its invite mail.
- **Policies, per resource**: the Admins, Partners and Students resources use `App\Models\Accounts\{Admin,Partner,Student}`, role-scoped views of `users` (they morph as `User`, so Sanctum tokens and audit subjects are unchanged). Each has its own policy (`AdminPolicy` = super admin only). Registered in `AppServiceProvider`. Ability `manage` covers invite/reset/deactivate/reactivate, `export` the CSV.
- **Invites**: password broker `invites` (`config/auth.php`, table `password_reset_tokens`, 72 h). `GET /invite/{token}` always renders the form; `POST /invite` (10/min per IP) answers with the one generic message for every failure. The mobile reset flow uses `email_codes`, not this table, so the two cannot be mixed up. A partner's "Send password reset" reuses `EmailCodes` (the app's code flow); an admin's mails a new invite-page link.
- **Audit**: `App\Services\Admin\Audit::record($action, $subject, $changes)`, always inside the transaction of the change. Secrets (`password`, `remember_token`, `token`, `code`) are stripped there. `AdminAuditLog` refuses update and delete. Actions: `<admin|partner|student>.<created|updated|invite_sent|invite_resent|password_reset_sent|deactivated|reactivated>`, `shop.<created|updated|unlisted>`, `admin.super_admin_changed`, `export.<admins|partners|students>` (changes = `{rows: [null, count]}`). `make-admin` has no signed-in admin, so it writes no audit entry. Automatic actions use `Audit::recordSystem(...)` (`admin_id` null, shown as "System"; the audit log's Admin filter has a "System" option); today that is `order.refunded_automatically`.
- **Sessions**: sessions use the `database` driver. Deactivating an admin deletes that user's rows in `sessions` and rotates the remember token. Independent of the driver, `canAccessPanel()` is checked on every panel request, so an existing session of a deactivated admin gets 403.
- **CSV**: plain streamed download (`App\Support\Csv`), not Filament's export (queued, notification based, no BOM). It exports the current search, filters and sort.
- `bootstrap/app.php`: the JSON 401 for unauthenticated requests is now API-only, so panel guests are redirected to `/admin/login`.
- `tests/TestCase.php`: `actingAs()` is kept across requests (the base class forgets the guards before each call).

## Deferred
- Last-active column of the admins table is the last request of a live session (not the login time); blank when sessions are not in the database.
- CSV export loads the filtered rows in memory (fine at campus scale; see `shortcut:` in `AccountActions`).
- The unknown-email path of `POST /invite` skips the token hash check, so response time could in theory tell (`shortcut:` in `InviteController`).
- No admin MFA, no student edit, no delete anywhere (spec).
- Playwright flows and axe checks: after QA, via `e2e-tester`.
