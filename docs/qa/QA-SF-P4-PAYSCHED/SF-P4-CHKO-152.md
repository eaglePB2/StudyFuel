---
issue_id: "SF-P4-CHKO-152"
name: "Seeder flake is independent of this diff"
type: "Verification"
status: "Closed"

module: "CHKO"
github_issue: "None"
---
# PartnerSalesDemoSeederTest 'it is idempotent' fails only intermittently and unrelated to these changes.

**Test case:** The diff touches no seeder, factory or test under Partner/. The seeder (PartnerSalesDemoSeeder.php:55) picks random hours with mt_rand and the test compares counts and revenue; it uses no payments or expiry code. QA ran it alone and in a filtered 9-test run: pass.

**Result:** Passed twice; failure not reproduced.

**Conclusion:** Consistent with a random or time-of-day flake in existing code; not attributable to this diff. Root cause not proven.

**Correction 2026-12-24 (SF-P1-CORE-168):** "picks random hours with mt_rand" is incomplete: the stream is seeded (`mt_srand(20261203)`, seeder line 50), so the hours are the same on every run. The test already freezes the clock; see SF-P4-CHKO-153 for the checked facts.
