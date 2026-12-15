---
issue_id: "SF-P1-CORE-045"
name: Playwright failure output not redacted
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### A failing admin shot prints Playwright's output unredacted, and it can contain the one-run admin password.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Secrets hygiene (tooling), defence in depth
> - **Observation:** `record.mjs:123` throws `${r.stdout}\n${r.stderr}` of the Playwright run without `redact()` (the redaction added at `record.mjs:30,34` covers only `run()`). The spec fills the password with `.fill(process.env.ADMIN_PASSWORD!)` (`admin-footage.spec.ts:43`); Playwright's call log and error context can echo a filled value (likely, not run here: static review). The Flutter log at `record.mjs:106` holds only the public fictional `demo-footage-pass`.
> - **Root Cause:** `redact()` is applied in one error path, not all.
> - **Impact:** Low: the value is random, per run, and valid only for the throw-away rec1 database, and it goes only to the owner's own console.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap the message at `record.mjs:123` (and `:106`) in `redact()`.
