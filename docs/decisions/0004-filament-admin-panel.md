# 0004. Admin dashboard as a Filament panel inside the Laravel backend

- Status: Accepted
- Date: 2026-12-03 (AF decisions agreed; [docs/admin/af-p1-accounts.md](../admin/af-p1-accounts.md), "Decisions (agreed 2026-12-03)", and commit `1a328b2` "AF-P1: add AdminFuel phases and accounts spec"; the panel itself landed in `c4537bb` on 2026-12-04)
- Scope: the admin web surface (AdminFuel, QA code AF). Mobile roles are covered by [0003](0003-one-role-based-flutter-app.md).

## Context

The legacy admin was a Laravel Blade website with its own screens for admins, members, partners, orders and products ([legacy reference](../reference/legacy-fyp/README.md), "Admin website"). The rebuild needed an admin surface for accounts, catalogue, orders and refunds, and a dashboard ([CLAUDE.md](../../CLAUDE.md), AdminFuel phases).

## Decision

Build the dashboard as a **Filament** panel inside `backend/` at `/admin`. It replaces the legacy Blade admin ([CLAUDE.md](../../CLAUDE.md), "phase (AdminFuel)").

- **No separate app, no new mobile API.** The panel lives in the Laravel project ([af-p1-accounts.md](../admin/af-p1-accounts.md)). Filament is `^5.12` in [backend/composer.json](../../backend/composer.json).
- **Session login, not tokens.** The panel path and login are set in [backend/app/Providers/Filament/AdminPanelProvider.php](../../backend/app/Providers/Filament/AdminPanelProvider.php). The mobile API keeps Sanctum tokens ([0002](0002-sanctum-email-password-auth.md)); both use the same `users` table.
- **Access rule.** Only role `admin`, with a verified email and not deactivated, may enter ([backend/app/Models/User.php](../../backend/app/Models/User.php)::canAccessPanel). Students and partners cannot log in even with a correct password.
- **Super admin enforced by policy.** Super-admin-only actions use server policies, not hidden buttons ([backend/app/Policies/AdminPolicy.php](../../backend/app/Policies/AdminPolicy.php)).
- **Testing.** Pest (Filament and Livewire helpers) and Playwright for panel flows ([af-p1-accounts.md](../admin/af-p1-accounts.md); [CLAUDE.md](../../CLAUDE.md), Testing).
- **Phases:** P1 Accounts, P2 Catalogue, P3 Orders and refunds, P4 Dashboard, with a later slot column (AF-P5, [0008](0008-fifteen-minute-pickup-slots.md)). Specs are in [docs/admin/](../admin/).
- **Dropped legacy features:** payment types, the 5% "profit" figure and Firebase ([af-p1-accounts.md](../admin/af-p1-accounts.md); [CLAUDE.md](../../CLAUDE.md)). The "payment types" line says PayPal was the only method when written; PayPal and Stripe are both gateways today ([0005](0005-server-side-payments-behind-gateway.md)).

## Alternatives rejected

- **Keep the Blade admin.** Replaced; the sources do not record reasons beyond the replacement itself.
- **Admin screens inside the Flutter app.** The app shows admins a redirect page to the web dashboard instead ([app/lib/core/router/redirect.dart](../../app/lib/core/router/redirect.dart)::redirectFor). No comparison of effort or UX is recorded.
- Other admin frameworks: none recorded in the sources.

## Consequences

- One deployable backend serves the API and the admin; admin writes go through services in `backend/app/Services/Admin/` and are audited (every admin write action is recorded from P1, [af-p1-accounts.md](../admin/af-p1-accounts.md)).
- The admin follows the Filament major version the backend allows; the spec fixed it as "current stable major that supports Laravel 13".
- Filament's built-in login limiter caps attempts at 5 per minute ([af-p1-accounts.md](../admin/af-p1-accounts.md), "Access").
- Admin accounts cannot self-reset a password in the panel; they get an invite link ([0006](0006-invite-links-for-new-accounts.md)).
