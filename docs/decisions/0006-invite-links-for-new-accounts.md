# 0006. One-time set-password invite links for new admins and partners

- Status: Accepted
- Date: 2026-12-03 ([af-p1-accounts.md](../admin/af-p1-accounts.md), "Decisions (agreed 2026-12-03)"; [CLAUDE.md](../../CLAUDE.md), AdminFuel decisions, added in `1a328b2`). Implemented in `c4537bb` (2026-12-04).
- Scope: creating admin and partner accounts. Student self-registration is covered by [0002](0002-sanctum-email-password-auth.md).

## Context

Merchants and admins are created by an admin, never self-registered ([CLAUDE.md](../../CLAUDE.md)). In the legacy dashboard new admins got a shared default password and had to change it ([legacy reference](../reference/legacy-fyp/README.md), figure 06; "Known flaws"). The spec calls it a hard-coded one: "never repeat it" ([af-p1-accounts.md](../admin/af-p1-accounts.md)).

## Decision

New admins and partners receive a one-time set-password invite link. Nobody types, sees or sets a known password, and no default password exists anywhere ([CLAUDE.md](../../CLAUDE.md); [af-p1-accounts.md](../admin/af-p1-accounts.md), "Invites").

- **Account creation.** [backend/app/Services/Admin/Accounts.php](../../backend/app/Services/Admin/Accounts.php)::create stores a random 64-character password that nobody knows, leaves the email unverified and queues the invite.
- **Token.** A second password broker, `invites`, reuses the `password_reset_tokens` table with a 4320-minute (72-hour) expiry and a 60-second throttle ([backend/config/auth.php](../../backend/config/auth.php)). The mail is [backend/app/Notifications/InviteNotification.php](../../backend/app/Notifications/InviteNotification.php).
- **Set-password page.** `GET /invite/{token}` and `POST /invite` ([backend/routes/web.php](../../backend/routes/web.php), [backend/app/Http/Controllers/InviteController.php](../../backend/app/Http/Controllers/InviteController.php)::store). The same password rules as `register` apply. On success the token is burned, other tokens of the user are revoked and the email is marked verified (the link proves control of the inbox). Admins go to `/admin/login`; partners are told to sign in on the app.
- **No enumeration.** An unknown email, deactivated account, or bad, expired or used token all show one generic message, and a dummy hash check keeps response time even.
- **Operations.** Admins can resend an invite (the old token dies) and trigger a password reset; they never set the password ([af-p1-accounts.md](../admin/af-p1-accounts.md)). An invited account is simply one whose `email_verified_at` is null; the status is derived, not stored.
- **First super admin.** `php artisan studyfuel:make-admin` creates or promotes one and sends an invite; it never prints a token ([backend/app/Console/Commands/MakeAdmin.php](../../backend/app/Console/Commands/MakeAdmin.php)). The local demo admin gets its password from `ADMIN_DEMO_PASSWORD`; unset means the seeder skips the account ([backend/config/studyfuel.php](../../backend/config/studyfuel.php)).

## Alternatives rejected

- **Shared default password (legacy).** Rejected in the spec text above.
- **Admin-typed passwords.** Excluded by "No admin ever types, sees or resets someone's password to a known value" ([af-p1-accounts.md](../admin/af-p1-accounts.md)).
- **The mobile email-code flow for admins.** The spec sends partners to the app's own forgot-password code but admins to the invite page with a new token, because admins sign in on the web panel. No other comparison is recorded.

## Consequences

- An account is Invited until the link is used. A link older than 72 hours needs a resend.
- Resetting an admin's password also goes through the invite page, since the panel has no self-service reset ([backend/app/Providers/Filament/AdminPanelProvider.php](../../backend/app/Providers/Filament/AdminPanelProvider.php) carries this note at the login line).
- Local development needs a mail catcher (Mailpit) to read invite links ([af-p1-accounts.md](../admin/af-p1-accounts.md); [CLAUDE.md](../../CLAUDE.md)).
- Tests: [backend/tests/Feature/Admin/InviteTest.php](../../backend/tests/Feature/Admin/InviteTest.php), [MakeAdminTest.php](../../backend/tests/Feature/Admin/MakeAdminTest.php).
