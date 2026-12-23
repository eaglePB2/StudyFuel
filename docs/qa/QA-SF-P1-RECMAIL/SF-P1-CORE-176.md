---
issue_id: "SF-P1-CORE-176"
name: "No other footage text depends on old pins"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Nothing else under `tools/demo-footage/`, `docs/demo/footage.md` or `record.mjs` depends on the old empty `MAIL_*` values.

**Test case:** grep for `MAIL_` in `tools/demo-footage/` and `docs/demo/footage.md`; read `docs/demo/footage.md:20` and the Mailpit use in `record.mjs`.

**Result:** `MAIL_` appears only in `compose.rec.yml:13-19`. `footage.md:20` says "mail host, port and mailer pinned to the stack's own Mailpit": still true. `record.mjs:20` uses only the Mailpit UI port 8129; no code reads the removed variables. The diff is 4 lines in one file, so the ponytail second pass was not needed.

**Conclusion:** No stale text. Not checked: `record.mjs` end to end, any video, any shot (not run on purpose).
