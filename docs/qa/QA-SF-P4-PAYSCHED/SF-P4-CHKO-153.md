---
issue_id: "SF-P4-CHKO-153"
name: "Flaky PartnerSalesDemoSeederTest idempotency test"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# PartnerSalesDemoSeederTest "it is idempotent" failed once in the full Pest suite and passes alone, so it is flaky.

## Summary

### Description

On 2026-12-23 `PartnerSalesDemoSeederTest` "it is idempotent" failed once in the full Pest suite. It passed when run alone and in a filtered 9-test run (see [SF-P4-CHKO-152](SF-P4-CHKO-152.md)). The seeder picks order hours with `mt_rand` (`PartnerSalesDemoSeeder.php:55`) and the test compares counts and revenue after seeding twice.

### Expected behavior

* The test passes on every run, in any order and at any time of day.

### Actual behavior

* One failure in one full-suite run; not reproduced since.

## Detail

**Issue classification:** Wishlist, Low (flaky test, no production code involved).

**Root cause:** Not proven. Suspect: random hours (`mt_rand`) landing on a time-of-day or date boundary, or state left by another test in the full run. Both are unverified.

**Evidence:**

- Failed once in the full suite on 2026-12-23; passed alone and in a 9-test filter.
- The failing assertion text was not kept.

**Not checked:** A repeat loop of the single test, a run with a fixed `mt_srand`, and the full suite run several times. Neither the test nor the seeder was changed.

## History

- 2026-12-23: Logged by QA-SF-P1-ARCHREFRESH.
