---
issue_id: "SF-P1-CORE-077"
name: Last log line without newline is dropped
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### `record.mjs` keeps an unfinished last line in `carry` but never flushes it when the child closes.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Edge case in the CORE-028 fix.
> - **Observation:** `record.mjs:102-108`: `lineReader` pops the unfinished tail into `carry`; nothing handles it at stream end (`record.mjs:119`). A marker printed as the very last output without a trailing newline is not seen, and the last error line is missing from `log`. Dart `print` always ends a line, so this is unlikely in practice.
> - **Root Cause:** No flush on `close`.
> - **Impact:** Low.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Keep each reader's flush function and call it after `close`, or document the assumption.

## History
**Re-audit 2026-12-22 (24301e6):** Closed. `record.mjs:102-130` keeps each reader's `flush` and calls it after child `close`. `node --check` ok. Commit 24301e6. Not tested: a live emulator run.
