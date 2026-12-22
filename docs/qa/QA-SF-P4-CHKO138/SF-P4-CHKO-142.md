---
issue_id: "SF-P4-CHKO-142"
name: "Repo carries server minimum"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The repository turns a 422 amount_too_small with minimum_sen into AmountTooSmallException.

**Test case:** checkout_repository_test.dart:179-183 (minimum_sen 200); code at checkout_repository.dart:125-127.

**Result:** Passed (flutter test test/features/checkout: 152 passed).

**Conclusion:** No minimum is hard-coded in the app; grep of app/lib finds no 200 or RM 2.00 for this.
