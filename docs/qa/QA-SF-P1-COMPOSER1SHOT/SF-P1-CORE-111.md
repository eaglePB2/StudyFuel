---
issue_id: "SF-P1-CORE-111"
name: "record.mjs flow and docs accurate"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The footage recorder works unchanged and the new comments and README match the behaviour.

**Test case:** Read `tools/demo-footage/record.mjs:58-68` and the docs the commit touched.

**Result:** `up -d --build app queue db mailpit` pulls `composer` in as a dependency, so on an empty vendor it now blocks until the install ends. The call is `allowFail`, followed by a health poll and a second `up -d`, so it behaves the same, only the first call runs longer. The `docker-compose.yml` comment (about 22 min, no-op in seconds), the Dockerfile comment and `backend/README.md:15-19` agree with the code and with the builder's timings (0.86 s no-op run, 947 s fresh). `git grep` finds no other doc saying the entrypoint runs composer.

**Conclusion:** Pass.
