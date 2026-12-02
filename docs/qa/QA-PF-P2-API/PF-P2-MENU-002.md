---
issue_id: "PF-P2-MENU-002"
name: q with NUL or bad UTF-8 gives 500
type: Bug
status: Closed
severity: Medium
module: "MENU"
---
### GET /partner/foods?q=... and GET /partner/tags?q=... return 500 when q holds a NUL byte or invalid UTF-8.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Validation gap (Must-fix)
> - **Observation:** backend/app/Http/Controllers/Partner/PartnerFoodController.php:42 binds q into an ILIKE and FoodIndexRequest.php:14 only checks 'string'. PartnerTagController.php:15-19 passes q through Tag::normalise (preg_replace with /u returns null on bad UTF-8) into ILIKE with no check.
> - **Evidence:** Probe: GET MENU?q=%FF gives 500, MENU?q=%00 gives 500, /partner/tags?q=%FF gives 500, /partner/tags?q=%00 gives 500 (PostgreSQL rejects the byte sequence). No test covers it.
> - **Root Cause:** PostgreSQL refuses 0x00 and invalid UTF-8 in text parameters and nothing rejects them first.
> - **Impact:** Any stall user can produce 500s from the search path. The older Browse search may share this; it is not part of this diff.
> - **Action Items:**
>   - [ ] `Backend`: Validate q (food list and tag list) with a rule that rejects NUL and invalid UTF-8, for example regex:/^[^\x00]*$/u (the u flag fails invalid UTF-8), returning 422; add tests for %FF and %00 on both endpoints.
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** FoodIndexRequest.php:12-18 adds qRules() (nullable, bail, string, max:100, valid UTF-8, no control characters 0x00-0x1F and 0x7F), used by FoodIndexRequest.php:26 and PartnerTagController.php:16; ILIKE input is escaped (PartnerFoodController.php:43, PartnerTagController.php:19). Probes on /partner/foods and /partner/tags: q=a%00b, q=%FF, 101 chars, q[]=x, q[a]=x all 422; filter[]=on and filter=zzz 422; q=%5C, q=euro sign, 100 multibyte chars 200. q=%00 alone gives 200 because TrimStrings strips the edge NUL to an empty string (no 500). Test 'validates q on both endpoints' (MenuCrudTest.php:~331) loops %00, %FF, %0A, %7F and 101 chars over both URLs; without the fix these hit Postgres and 500. Behaviour change noted: /partner/tags?q[]=x is now 422 (acceptable).
> - **Sign-off:** 
