# AdminFuel P1 Accounts: spec v1

The spec for phase AF-P1 Accounts: the first slice of the admin dashboard. It is a **Filament** panel inside `backend/`, with no separate app and no new mobile API. Phase and module tables are in `CLAUDE.md` (AdminFuel). Conventions for the existing API are in `docs/api/auth-v1.md`.

## Decisions (agreed 2026-12-03)
- **Stack**: Filament (current stable major that supports Laravel 13) at `/admin`, session login, Livewire. Tested with Pest (Filament/Livewire testing helpers) and Playwright for the panel flows.
- **Onboarding by invite link**: an admin enters a name and email, and the person receives a one-time set-password link. No admin ever types, sees or resets someone's password to a known value. There are no default passwords anywhere (the legacy dashboard had a hard-coded one; never repeat it).
- **Two admin levels**: admins, and super admins who also manage admins.
- **Audit log**: every admin write action is recorded from P1 on.
- **CSV export** of the admins, partners and students tables.
- Legacy features not carried over: payment types (PayPal is the only method), the 5% "profit" figure, and Firebase.

## Access
- The panel is for users with role `admin`, `email_verified_at` set and `deactivated_at` null (`User::canAccessPanel()`). Anyone else gets Filament's 403 or the login page. Students and partners cannot log in to it even with a correct password.
- Super-admin-only screens and actions are enforced with **policies** on the server, not only by hiding buttons.
- Panel sessions use the `web` guard and the existing `users` table. The mobile API (Sanctum tokens) is unchanged.
- The login form is rate-limited (Filament's built-in limiter, at most 5 attempts per minute).

## Data model
| Table | Change |
|---|---|
| `users` | add `is_super_admin` (boolean, default false). Meaningful only for role `admin`. |
| `admin_audit_logs` | new: `id`, `admin_id` (FK users, restrictOnDelete), `action` (string, e.g. `partner.created`), `subject_type`, `subject_id` (nullable morph), `changes` (jsonb, nullable: `{field: [old, new]}`), `ip` (string 45, nullable), `created_at` (indexed). No `updated_at`; rows are never edited or deleted, and there is no UI to do so. |
| `password_reset_tokens` | reused by a second password broker `invites` (see below). No schema change. |

**Invite status** is derived, not stored: an account with `email_verified_at` null is **Invited**; otherwise it is **Active** or **Deactivated** (by `deactivated_at`).

## Invites
- A new password broker `invites` in `config/auth.php`, using the same table, with `expire` = **4320** minutes (72 h) and its own throttle (60 s).
- **Creating** an admin or partner account:
  - `password` is set to a random 64-character string, hashed, that nobody knows;
  - `email_verified_at` stays null;
  - an invite mail is queued (Mailpit locally) with a link to `GET /invite/{token}?email=…`.
- **`GET /invite/{token}`**: a small Blade page in the brand style. It has a set-password form (password + confirmation, the same rules as `register` in `auth-v1.md`) and works on a phone browser.
  - **`POST /invite`** validates the token through the `invites` broker, then sets the password, sets `email_verified_at = now()` (the link proves control of the inbox), and deletes the token.
  - After that, an admin is sent to `/admin/login`; a partner sees "Your account is ready. Sign in on the StudyFuel app".
  - An invalid or expired token shows one generic message: "This link has expired. Ask an admin to send a new one." It never says whether the email exists.
- **Resend invite**: an action on Invited accounts. It issues a fresh token, which invalidates the old one.
- **Send password reset**: on Active accounts, an admin can trigger the existing forgot-password email (the app's code flow for partners; for admins, the invite page with a new token). The admin never sets the password.
- **First super admin**: `php artisan studyfuel:make-admin {email} {name}` creates a super admin account (or promotes an existing admin) and, if the account is still Invited, sends the invite link. It prints only "Invite sent to {email}", never a token. It is idempotent: running it again on an Invited account resends the invite.
  - `DatabaseSeeder` creates a local demo super admin `admin@studyfuel.test` **only** in `local`/`testing`, with the password from the `ADMIN_DEMO_PASSWORD` env var. If the variable is unset, the seeder skips it with a warning; it never uses a hard-coded password.

## Screens

### Admins (super admin only)
- **Table**: name, email, status (Invited/Active/Deactivated), Super admin badge, last login (from the session, if available; otherwise omit), created. Search by name and email; filter by status.
- **Create**: name and email (unique among users) and a "Super admin" toggle → invite sent.
- **Edit**: name; email only while Invited (changing it resends the invite); the super admin toggle.
- **Actions**:
  - Resend invite.
  - Send password reset.
  - Deactivate / Reactivate. Deactivating also ends that admin's panel sessions.
- **Guards**, enforced server-side:
  - you cannot deactivate yourself or remove your own super admin flag;
  - the last active super admin cannot be deactivated or demoted.

### Partners (all admins)
A partner is a `merchant`-role user plus their one shop (`merchants.user_id` unique).
- **Table**: shop name, partner name, email, status, shop listed (`merchants.is_active`, read-only here; it is managed in P2), number of foods, created. Search shop, partner and email; filter by status.
- **Create**, one form saved in one transaction:
  - partner name and email (account);
  - shop name (2–80, unique case-insensitive among merchants, the same rule as `partner-store-v1.md`), phone, email, address and description (optional);
  - → the account and shop are created and the invite is sent. The new shop starts `is_active = true` with no hours and no food, so students don't see it as open until the partner sets it up.
- **Edit**: partner name; email only while Invited; shop fields as above. The shop photo and hours stay the partner's (PF-P3) and are shown read-only.
- **Actions**:
  - Resend invite.
  - Send password reset.
  - **Deactivate**: sets `deactivated_at`, revokes all the partner's Sanctum tokens, and also sets the shop's `is_active = false`, so nobody can order from an unmanned stall. These are recorded as two audit entries.
  - **Reactivate**: clears `deactivated_at` only. The shop stays hidden until an admin lists it again (P2); the form says so.
- No delete: orders reference users and merchants with `restrictOnDelete`.

### Students (all admins)
- **Table**: name, email, phone, verified (yes/no), status, orders collected, joined. Search name, email and phone; filter verified and status.
- **View**: the same fields plus the 10 most recent orders (code, stall, total, status, paid time), read-only.
- **Actions**:
  - **Deactivate**: sets `deactivated_at` and revokes all tokens. The existing `account_deactivated` 403 then applies.
  - **Reactivate**.
- No create, edit or delete. Students self-register. Editing a student's email or name is not in scope.

### Audit log (all admins, read-only)
- **Table**: time, admin, action, subject (a link when it still exists), and changes shown as "field: old → new". Filter by admin, action and date range. Newest first.
- **Recorded actions**: every create, update (only changed fields), invite sent/resent, password reset sent, deactivate, reactivate and super admin change in this phase. The entries are written in the same DB transaction as the change.
- **Never logged**: passwords, tokens, or remember tokens.

### CSV export
- Admins (super admin), partners and students tables export the **current filtered rows**.
- Use Filament's export action if it can apply the CSV-injection rule below, otherwise use a plain streamed download.
- **CSV injection**: cells starting with `=`, `+`, `-`, `@`, tab or carriage return are prefixed with `'`. UTF-8 with a BOM.
- Each export is an audit entry (`export.students`, with the row count).

## Look
- **Brand**: primary `#004AAD` (the secondary brand blue, which has enough contrast on white for buttons and links); accent `#7ED957` only for success states; neutral grey `#808080`; font Inter. Panel name "AdminFuel" with the StudyFuel mark from `brand/`.
- Light and dark mode (Filament's built-in switch).
- **Navigation groups**: Accounts (Partners, Students, Admins), System (Audit log). P2–P4 add Catalogue, Orders and Dashboard.
- Dates and times are shown in `config('studyfuel.timezone')`.
- It is an Operate surface: Filament's defaults, kept consistent; no decoration.

## Infrastructure notes
- Filament needs PHP `intl`. Add it to `backend/Dockerfile` if missing, and rebuild.
- Panel assets are published or built so the container serves them. Nothing is loaded from a CDN at runtime.
- Mail is sent through the queue (the `queue` service). Locally it lands in Mailpit.

## Tests
- **Pest feature/Livewire**:
  - panel access per role and state;
  - policies (a non-super admin cannot list, create or edit admins, even with direct requests);
  - the self/last-super-admin guards;
  - invite create, accept, expire, resend and reuse;
  - the generic invalid-token message;
  - partner create as one transaction with a unique shop name;
  - partner deactivation hides the shop and revokes tokens, and reactivation leaves the shop hidden;
  - student deactivation revokes tokens;
  - audit entries for every action, with no secrets in `changes`;
  - CSV escaping and the BOM;
  - `make-admin` idempotency;
  - the demo seeder without `ADMIN_DEMO_PASSWORD`.
- **Playwright** (via `e2e-tester`, after QA PASS):
  - super admin logs in, creates a partner, opens the invite from Mailpit, sets the password, and sees the "ready" page;
  - deactivates a student and sees the audit entry;
  - a non-super admin does not see Admins;
  - include `@axe-core/playwright` on the main screens.

## Out of scope for AF-P1
Shop listing, food, tags, ratings and FAQ (P2); orders and refunds (P3); dashboard (P4); admin MFA; editing student details; deleting any account.
