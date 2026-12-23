---
issue_id: "SF-P1-CORE-130"
name: "Context and component diagrams match"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Diagrams 01, 02, 03a, 03b and 03c match the code, apart from the two HTTPS labels in 02.

**Test case:** Compared with `routes/api.php`, `web.php`, `bootstrap/app.php`, middleware, `PaymentServiceProvider`, `PaymentGateway`, `composer.json`, `pubspec.yaml`, the Filament resources, policies, `Services/Admin`, `Notifications` and `.env.example`.

**Result:** Five route groups with the right middleware (throttle, auth:sanctum, active, verified, student, merchant) and controllers; web group off except /invite; one PaymentGateway interface with Fake, Stripe and PayPal drivers, provider binds one and refuses unknown or fake outside local and testing; PayPal hosts api-m[.sandbox].paypal.com; versions Dart ^3.14, Laravel ^13.17, Filament ^5.12, postgres:18; queue, cache and session use the database; four queued notifications; no scheduler and no app/Jobs; Filament panel at /admin with web guard and admin, verified, active access; admin services Accounts, Audit, Faq, Moderation, Refunds, Tags, PlatformSales.

**Conclusion:** Pass, except SF-P1-CORE-123.
