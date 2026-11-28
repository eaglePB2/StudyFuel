---
issue_id: "SF-P3-SRCH-001"
name: Invalid UTF-8 search gives 500
type: Bug
status: Closed
severity: Medium
module: "SRCH"
---
### A malformed (non UTF-8) byte sequence in q or tags[] passes validation and reaches PostgreSQL, so GET /foods answers 500 instead of 422.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Input validation / robustness
> - **Observation:** `GET /api/v1/foods?q=%FF` and `GET /api/v1/foods?tags[]=%FF` (valid token) return HTTP 500. The same bytes in an unused query key (`/merchants?x=%FF`) are harmless; only values bound into SQL fail. The rules for q and tags.* only check string and max length (backend/app/Http/Requests/Browse/FoodIndexRequest.php:14,16). The ILIKE binding is built at backend/app/Http/Controllers/Browse/FoodController.php:28-31 and the slugs go to whereIn at line 36.
> - **Evidence:** Reproduced with a scratch script (outside the repo) that boots the app and handles bearer-authenticated requests against the isolated test DB: `/api/v1/foods?q=%FF` => 500 (APP_DEBUG renders InvalidArgumentException "Malformed UTF-8", thrown while JSON-encoding the PostgreSQL "invalid byte sequence for encoding UTF8" error); `/api/v1/foods?tags[]=%FF` => 500. Controls `q=%00` and `q=%E2%80%8B` return 200. No UI screenshot applies; no test exists for it.
> - **Root Cause:** PostgreSQL rejects invalid UTF-8 in a text parameter and nothing validates the encoding before it is bound.
> - **Impact:** Any authenticated user can trigger an unhandled 500 (error-log noise, wrong status class for the app, stack trace body when APP_DEBUG is on). No data exposure or injection: the value is bound, never interpolated.
> - **Action Items:**
>   - [ ] `Backend`: Reject malformed UTF-8 as 422 for q and tags.* (e.g. a rule built on mb_check_encoding); add Pest tests for `q=%FF` and `tags[]=%FF` expecting 422 and the validation error key.
>   - [ ] `Frontend`: None


> [!check] 2026-11-29 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** backend/app/Http/Requests/Browse/FoodIndexRequest.php:14-19,22,24 adds a closure rule using mb_check_encoding on q and tags.*; tests at backend/tests/Feature/Browse/FoodsTest.php:294-304. Probed live: q=%FF, q=%C0%AF, q=%E2%82, tags[]=%FF and tags[]=%E2%82 all return 422 with the field named; valid multibyte (euro, ramen emoji) returns 200. Odd shapes (q[]=x, tags=abc, tags[][]=x) return 422; q=%00, q=a%00b and tags[]=a%00 return 200 (no 500).
> - **Sign-off:** 
