---
issue_id: "SF-P5-ORDR-013"
name: Dev hook guard and exposure
type: Verification
status: Closed
module: "ORDR"
---
### The unauthenticated dev hook is registered only when APP_ENV is local or testing, and is absent from a production boot.
> [!check]  Detailed Verification
> - **Test Case:** backend/routes/web.php:14-16 registers the route only if AppServiceProvider::devCommandsEnabled(app()->environment()) (strict in_array of local/testing, AppServiceProvider.php:44-47), the same predicate as the command and the fake PayPal page (FakeGateway.php:37). Test DevAdvanceHttpTest.php:85-90 runs `artisan route:list` as a subprocess with APP_ENV=production (route absent) and local (present), which tests the real wiring (this also closes the gap of SF-P5-ORDR-003 for the HTTP hook). Route sits in withoutMiddleware('web'): no session or CSRF, and no auth by design; it can only advance a paid order forward and exposes only code and status (assertExactJson). Code constraint SF-[2-9A-HJ-NP-Z]{6} equals OrderCode::ALPHABET (23456789 A-H J-N P-Z).
> - **Result:** Pass. Residual risk (accepted, same as the fake PayPal page): a deployment mistakenly run with APP_ENV=local would expose it; a route cache built under local would too.
> - **Conclusion:** No auth-bypass exposure beyond local/testing.
