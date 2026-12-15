---
issue_id: "SF-P1-CORE-028"
name: Failed take leaves screenrecord running
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### A take that misses a marker or crashes leaves adb screenrecord running, and a marker split across two output chunks is missed.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Runner robustness (process handling)
> - **Observation:** `record.mjs:102` throws before `pkill -2 screenrecord` (`record.mjs:103`) when a marker is missing, so `rec` keeps running on the emulator until its 3-minute cap and the next shot's recording can collide with it. `onData` (`record.mjs:92-98`) splits each chunk on newlines but never buffers a trailing partial line, so `@@REC start` cut across two chunks is silently missed; the test then runs unrecorded and the run fails afterwards. The video also only ends when flutter exits (`record.mjs:101-103`), not at the stop marker, so teardown time is recorded.
> - **Root Cause:** No try/finally around the take; line buffering is per chunk.
> - **Impact:** A flaky pipe costs a full re-run (and, with the runner resetting state per shot, a wasted take); stray recorder can corrupt the next take.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap in try/finally that always `pkill`s; keep a carry-over buffer for the partial last line; stop recording on the stop marker, not on process close.

> [!check] 2026-12-11 Re-Audit
> - **Status:** Still open (partly fixed)
> - **Resolution:** Fixed: `record.mjs:103` now stops screenrecord when a take fails after the recorder started. Still open: no carry-over buffer for a marker split across chunks (`record.mjs:93-98`), and the video ends on process close, not on the stop marker (`record.mjs:102`). Severity lowered to Low.
> - **Sign-off:** 

> [!check] 2026-12-15 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged since the last re-audit: `record.mjs` is identical to a3071d3. The failed-take stop is in place (`record.mjs:105`); no carry-over buffer for a marker split across chunks (`record.mjs:95-100`) and the video still ends on process close, not on the stop marker (`record.mjs:104-107`). Low.
> - **Sign-off:** 
