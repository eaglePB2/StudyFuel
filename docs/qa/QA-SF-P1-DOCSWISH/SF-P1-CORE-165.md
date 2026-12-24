---
issue_id: "SF-P1-CORE-165"
name: "Citation script skips lowercase short forms"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# tools/docs/check-citations.mjs:19 only matches short PHP cites whose directories start with a capital letter, so a form like `lower/OrderCapture.php::capture` is skipped without a message.

## Summary

### Description

The short-form pattern (PARTIAL, tools/docs/check-citations.mjs:19) requires every directory segment to start with a capital. A cite outside that shape is not matched by it or by CITE (no backend/app/tools/docs prefix), so it passes unchecked.

### Expected behavior

* Every `X.php::name` cite is checked, or an unmatched one is reported.

### Actual behavior

* Today all footers use capitalised Laravel directories, so nothing is missed now. A future typo or a lowercase directory (for example `routes/api.php::x`) would pass silently.

### Suggested Action Items

- [x] `Tooling`: loosen the directory segment to `\w+/`, or report any `.php::` text that no pattern claimed.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Pattern tuned to the current footers.

**Evidence:**

- Scratch test C:\Users\Owner\AppData\Local\Temp\claude\s\255197364654\scratchpad\neg.html: `lower/OrderCapture.php::capture` produced no message; the other five bad cites were reported (exit 1).

**Not checked:** None

## History

- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). `tools/docs/check-citations.mjs` now matches short PHP cites in any directory case (`lower/OrderCapture.php::capture` is checked and reported when it does not resolve), and any `X.php::...` text that neither pattern claims fails loudly. Still dependency-free. Repo run: OK, 200 citations in 43 files (same count as before the change); a scratch file with a lowercase cite, `routes/api.php::x`, a bare `Weird.php::` and a missing method exits 1 with all four reported. Fix commit 661b144 (branch claude/low-wishlist-batch-771197); no PO decision is recorded for this item, QA verified the fix in QA-SF-P1-LOWBATCH on 2026-12-24.
