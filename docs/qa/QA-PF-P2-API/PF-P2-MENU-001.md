---
issue_id: "PF-P2-MENU-001"
name: Array name causes 500
type: Bug
status: Closed
severity: Medium
module: "MENU"
---
### POST/PATCH /partner/foods with a non-string name (e.g. an array) returns 500 instead of 422.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Validation gap (Must-fix)
> - **Observation:** backend/app/Http/Requests/Partner/FoodRequest.php:18 lists `string` then the closure uniqueInShop (:39-47) with no `bail`. Laravel still runs the closure after `string` fails, and mb_strtolower($value) at :42 receives an array and throws TypeError.
> - **Evidence:** Probe (Pest, scratch file outside the repo): postJson(MENU, ['name'=>['a'],'price_sen'=>850,'stock'=>1]) gives 500; patchJson(MENU/{id}, ['name'=>['x']]) gives 500. name=12345 gives 422 and name=null on PATCH gives 422. No existing test sends a non-scalar name (MenuCrudTest.php).
> - **Root Cause:** Rules run without bail, so the unique closure sees a value the string rule already rejected.
> - **Impact:** Any authenticated stall (or a buggy client) can trigger server errors and error-log noise; the contract promises field validation 422.
> - **Action Items:**
>   - [ ] `Backend`: Add 'bail' as the first rule of name (or guard is_string in uniqueInShop) and add Pest cases for name=['a'] on POST and PATCH.
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** FoodRequest.php:18-19 now put `bail` before `string` on name and description, so the unique closure (:39) never sees an array. Probes: POST and PATCH with name=['x'] and description=['x'] give 422; tags=[['x']], tags='x', tags with an array item give 422 (tags.N). Regression test 'rejects non-string name, description and tags with a 422' (MenuCrudTest.php:~318) covers POST and PATCH; without the fix the name case would TypeError in mb_strtolower, so it fails there. Residual NUL-byte input is logged separately as PF-P2-MENU-012.
> - **Sign-off:** 
