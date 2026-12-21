---
issue_id: "SF-P1-CORE-078"
name: Footage runner fixes 028, 045, 046 confirmed
type: Verification
status: Closed
module: "CORE"
---
### The split-marker buffer, the redaction of both new error paths and the faked storage in the footage test work as described.
> [!check]  Detailed Verification
> - **Test Case:** Read `record.mjs:99-123, 139` and ran `node --check`; read `DemoFootageTest.php:15-20`; ran `tests/Feature/Demo` in `sffix-app-1`.
> - **Result:** One buffer per stream (`lineReader()` called per stream), `carry + chunk` split, tail kept, lines handled in order, so a marker split across chunks is found; stop-on-marker kills the recorder once. Marker failure (`:123`) and Playwright failure (`:139`) pass through `redact()` (`:30`). `Storage::fake('local')` in `footageSeed()`. Syntax ok; Pest 33 passed with the Orders dev test.
> - **Conclusion:** CORE-028 (chunk split), 045 and 046 are fixed. The midnight `shortcut:` comment in 031 is intentionally left (logged as debt; no new `shortcut:` added in this diff).
