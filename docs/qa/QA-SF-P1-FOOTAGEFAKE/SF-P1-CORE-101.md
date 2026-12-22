---
issue_id: "SF-P1-CORE-101"
name: "Runner syntax and secret handling"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# record.mjs parses, and no secret is added to argv, logs or docs.

**Test case:** `node --check tools/demo-footage/record.mjs`; read the diff for credentials.

**Result:** syntax OK. The admin password still travels by `-e ADMIN_DEMO_PASSWORD` (value from env) and `redact()` is kept. The override holds only empty secrets and `@footage.example` addresses. The preflight prints the driver name and at most 200 characters of stderr, which carries no env. Abort exits 2 before any shot is recorded.

**Conclusion:** Pass.
