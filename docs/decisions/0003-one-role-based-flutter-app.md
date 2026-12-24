# 0003. One role-based Flutter app instead of separate student and merchant apps

- Status: Accepted
- Date: 2026-11-28 (in the first commit of `CLAUDE.md`, `382b66f`: "Flutter app, ONE app for every role (role picked by the account after login)"; router and role shells in `552ddf8`)
- Scope: the mobile client. Admins use a web panel, not this app ([0004](0004-filament-admin-panel.md)).

## Context

The 2023-24 project had three separate applications: a Flutter student app, a Flutter merchant app and a Laravel Blade admin website ([case study](../case-study.md), comparison table; [legacy reference](../reference/legacy-fyp/README.md)). The rebuild brief names the layout in [CLAUDE.md](../../CLAUDE.md): `app/` is "ONE app for every role".

## Decision

Ship one Flutter app. The role comes from the signed-in account, not from a choice in the app ([app/README.md](../../app/README.md)).

- After login the router sends each role to its own area: students to the menu shell, merchants to the order queue, admins to a page that points them to the web dashboard ([app/lib/core/router/redirect.dart](../../app/lib/core/router/redirect.dart)::redirectFor).
- Each role has its own shell: [student_shell](../../app/lib/features/student_shell/student_shell.dart) and [merchant_shell](../../app/lib/features/merchant_shell/merchant_shell.dart).
- Shared pieces are reused, for example the Profile tab: the partner Profile tab reuses SF-P6 ([CLAUDE.md](../../CLAUDE.md), PartnerFuel phase P1).
- The app only hides screens. The server enforces every role check ([0002](0002-sanctum-email-password-auth.md)).
- Brand names stay per role in the docs and QA codes: StudyFuel (student), PartnerFuel (merchant), AdminFuel (admin dashboard) ([CLAUDE.md](../../CLAUDE.md), QA codes).

## Alternatives rejected

- **Separate student and merchant apps.** This was the legacy layout. The sources record the decision for one app but give no written reasons for rejecting two, so none are claimed here.

## Consequences

- One codebase, one design system and one API client serve students and merchants; the design-system components are shared and a Widgetbook catalogue shows them ([CLAUDE.md](../../CLAUDE.md), "App UI").
- A student and a partner install the same app. Which screens appear depends on the role of the signed-in account ([app/README.md](../../app/README.md)).
- Platform scope is unchanged: Android first, iOS only if Xcode 26 on macOS 15.6+ is available ([CLAUDE.md](../../CLAUDE.md)).
- The admin role signs in to the app but is redirected to a page that sends them to the web dashboard, so the app carries a placeholder for it ([app/lib/features/auth/admin_placeholder_screen.dart](../../app/lib/features/auth/admin_placeholder_screen.dart), routed in [app_router.dart](../../app/lib/core/router/app_router.dart)).
