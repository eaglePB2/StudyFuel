---
issue_id: "AF-P1-CORE-116"
name: Filament branding is wired correctly
type: Verification
status: Closed
module: "CORE"
---
### Primary shades, danger, logo paths and Pest.
> [!check]  Detailed Verification
> - **Test Case:** `AdminPanelProvider.php:50-61`: brandLogo `/brand/adminfuel-wordmark.svg`, favicon `/brand/adminfuel-mark.svg`, both exist in `backend/public/brand`. Primary 50-950 defined (500 #148185, 600 #126F73, 400 #38DAE0); no `danger` key, so it stays Filament red. Ran `php artisan test --filter=Branding` in the sfbrand stack.
> - **Result:** 3 passed (23 assertions): logo/favicon files, AA ratios (500, 600 with white; 400 on #2e2e2e), danger not overridden, login page shows the new logo and not the old one. Axe on the panel is in the e2e-tester spec; not rerun here.
> - **Conclusion:** Verified.
