---
issue_id: "SF-P1-CORE-100"
name: "Demo student email config safe"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The demo student email now comes from config with an unchanged default, and the `base` guard is untouched.

**Test case:** read the controller and config diff; grep other users of `demo-student@`; `git diff` shows no change to the DemoFootage guard.

**Result:** `config('studyfuel.dev_demo_student_email')` defaults to `demo-student@studyfuel.test`, the old constant, so `DevDemoOrderTest` sees the same value (it asserts literal `demo-student@` strings in `backend/tests/Feature/Partner/DevDemoOrderTest.php`). The route stays dev-only. The new S08 test sets the config to the footage domain and asserts no non-footage user remains. Pest was not run by me (no PHP on host, no stacks allowed); the brief reports Demo and DevDemoOrder suites passing.

**Conclusion:** Pass.
