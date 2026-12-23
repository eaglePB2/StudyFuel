---
issue_id: "SF-P1-CORE-168"
name: "CHKO-153 root cause says random hours"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# SF-P4-CHKO-153 blames random hours and suggests a fixed seed, but the seeder already seeds mt_rand, so the suspect is the moving clock.

## Summary

### Description

`PartnerSalesDemoSeeder.php:50` calls `mt_srand(20261203)` before every `mt_rand` (lines 54, 55, 81-86, 110), so the hours are the same on each run. What changes between runs is `$now` (line 51): orders later than `$now` are skipped (line 56). A full-suite run that crosses an hour or midnight between the two `seed` calls in the test (`PartnerSalesDemoSeederTest.php:55,57`) can give different counts.

### Expected behavior

* The item names the clock as the first suspect and does not propose a fixed seed, which already exists.

### Actual behavior

* 153 says "random hours (`mt_rand`)" and lists "a run with a fixed `mt_srand`" as not checked; its issue draft line says "e.g. repeat it with a fixed seed". PAYSCHED-152 repeats "picks random hours".

### Suggested Action Items

- [ ] `Docs`: reword 153 and the ISSUE-paysched-wishlist.md action item: suspect the date-relative `$now`; try `Carbon::setTestNow` in the test (a suggestion, not tested).

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low. The cited line 55 is correct; the inference is not. The clock theory is also unproven.

**Root cause:** The `mt_srand` at line 50 was missed.

**Evidence:**

- `backend/database/seeders/PartnerSalesDemoSeeder.php:50,51,55,56`; `backend/tests/Feature/Partner/PartnerSalesDemoSeederTest.php:54-60`. Test and seeder unchanged on this branch.

**Not checked:** I did not run the test in a loop.

## History

None yet.
