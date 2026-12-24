# Decision records

One record per decision that shaped the project: context, the choice, alternatives rejected, consequences. Where a source does not record a reason or an alternative, the record says so instead of guessing.

| No. | Title | Status | In one line |
|---|---|---|---|
| [0001](0001-frankenphp-dev-server.md) | Serve the backend in dev with FrankenPHP | Accepted | `php artisan serve` truncated responses through the emulator; FrankenPHP frames them properly. |
| [0002](0002-sanctum-email-password-auth.md) | Laravel Sanctum with email and password, no Firebase | Accepted | Server-side roles, verified university email for students, no self-registration for merchants and admins. |
| [0003](0003-one-role-based-flutter-app.md) | One role-based Flutter app | Accepted | One app for every role; the account's role picks the shell after login. |
| [0004](0004-filament-admin-panel.md) | Filament admin panel inside the backend | Accepted | `/admin` in `backend/` replaces the legacy Blade admin. |
| [0005](0005-server-side-payments-behind-gateway.md) | Server-side payments behind a PaymentGateway interface | Accepted | `PAYMENT_DRIVER` picks Stripe, PayPal or fake; the server computes totals and holds all secrets. |
| [0006](0006-invite-links-for-new-accounts.md) | One-time invite links for new admins and partners | Accepted | No default or admin-typed passwords; a 72-hour set-password link instead. |
| [0007](0007-late-payment-refund-sweep.md) | Late-payment refund sweep | Accepted | `payments:sweep-late` runs every 5 minutes; the Stripe webhook is only a faster path. |
| [0008](0008-fifteen-minute-pickup-slots.md) | Fifteen-minute pickup slots | Accepted | Today only, ASAP stays default and uncapped, partner-set capacity per slot. |
