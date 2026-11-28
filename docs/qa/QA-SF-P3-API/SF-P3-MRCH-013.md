---
issue_id: "SF-P3-MRCH-013"
name: Flaky query-count test
type: Bug
status: Closed
severity: Medium
module: "MRCH"
---
### The test "uses the same number of queries for 2 and 8 merchants" can fail nondeterministically because Sanctum's last_used_at UPDATE is skipped when two requests land in the same wall-clock second.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Test reliability (flaky)
> - **Observation:** backend/tests/Feature/Browse/MerchantsTest.php:115-143 compares query counts of two requests made with the real clock and no travelTo. It failed once in a full run, passed alone and on 3 further full runs (207 passed each time).
> - **Evidence:** Probe (scratch test outside the repo) with the clock pinned: two identical GET /api/v1/merchants requests inside one second count 3 queries; the same request after the clock moves 2 seconds counts 4. The extra query is the personal_access_tokens UPDATE.
> - **Root Cause:** Sanctum Guard::updateLastUsedAt (vendor/laravel/sanctum/src/Guard.php:162-167) saves last_used_at = now() on every request. Eloquent's dirty check compares datetime casts at second precision (HasAttributes.php:2408-2410), so when the previous request stored the same second, no UPDATE runs. In the test, `$few` (line 138) is measured after the warm-up and `$many` (line 140) after seeding 6 more shops; if seeding is fast and both requests fall in the same second as their predecessor, the counts differ by one. Timing dependent, so it fails under varying load. The warm-up comment (line 117) only covers the null-to-set case.
> - **Impact:** Random red builds in CI that hide real N+1 regressions or waste time. The API itself is correct.
> - **Action Items:**
>   - [ ] `Backend`: Make the count independent of the clock: call `$this->travelTo(...)` forward by at least 1 second before each measured request (or exclude the personal_access_tokens query from the comparison, or disable Sanctum last_used_at tracking in the test via config('sanctum.last_used_at')).
>   - [ ] `Frontend`: None


> [!check] 2026-11-29 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Each measured request is now preceded by `$this->travel(2)->seconds()` (MerchantsTest.php:122, FoodsTest.php:271), so Sanctum's last_used_at UPDATE always runs (the stored second always differs) and both measurements deterministically include it. The final assertions stay strict: `$many` toBe `$few` plus a cap (MerchantsTest.php:143, FoodsTest.php:293). A scratch probe measured 6 queries in both tests (merchants 2 vs 8 shops, foods 1 vs 5 shops), identical few and many. Four serial full runs: 207 passed each.
> - **Sign-off:**
