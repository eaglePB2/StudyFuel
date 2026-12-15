---
issue_id: "SF-P1-CORE-039"
name: footage.md has small drifts from the runner
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### docs/demo/footage.md mentions things that are not in it, or no longer exist as written.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation accuracy
> - **Observation:** (1) `footage.md:33-34` says durations and resolutions are 'below' (ffprobe values), but the table has only the Target column. (2) The flags line lists `--no-up` only; `record.mjs:3` also has `--keep-stack`, which changes nothing but the last message (`record.mjs:146`; the runner never stops the stack). (3) The time window 'about 22:30' is safe but tighter than the code: S03/S04 pick the second slot (`footage_test.dart:238,251`), which exists until about 23:00 (`PickupSlots.php:44-50`: first slot is now+30 min rounded to 15, last slot at or before 23:59:59, and orders stop at 23:29:59 by `CheckoutQuoter.php:87`).
> - **Root Cause:** Doc written before the final runner and the slot picker settled.
> - **Impact:** Low: a re-recorder reads a column that is not there, and a dead flag.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Delete the sentence about ffprobe values or add the column; drop `--keep-stack` from the runner or document it; optionally say '22:30 (to be safe; the second slot disappears about 23:00)'.
