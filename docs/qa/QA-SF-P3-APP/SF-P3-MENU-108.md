---
issue_id: "SF-P3-MENU-108"
name: Home sections load and fail independently
type: Verification
status: Closed
module: "MENU"
---
### Home sections load, fail and retry on their own.
> [!check]  Detailed Verification
> - **Test Case:** Read home_screen.dart, home_partners_section.dart, home_popular_foods_section.dart, browse_providers.dart and home_screen_test.dart; mutated perPage 5 to 6.
> - **Result:** Read-only search bar opens /search (button semantics); partners row via merchantsProvider; Popular foods via sort=popular and per_page=5; each section has its own skeleton, typed error and Try again; pull to refresh invalidates both and never throws; no banner; _noRetry makes errors show at once. The perPage mutation made merchant_details_screen_test fail.
> - **Conclusion:** Meets the Home requirements.
