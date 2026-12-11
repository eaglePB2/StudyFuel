---
issue_id: "SF-P1-CORE-029"
name: Overwrite check runs after DB reset
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### The no-overwrite rule is checked only after the database was reset and the shot state built, so a rerun fails late and half way.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Runner correctness (no-overwrite rule)
> - **Observation:** `target()` is called after `stateJson()` in both `recordPhone` (`record.mjs:81-82`) and `recordAdmin` (`record.mjs:112-113`), and after `artisan base` (`record.mjs:65`). With `all` and an existing `S01.mp4` the run resets the whole database, then throws on the first shot. The rule itself works: nothing existing is overwritten (admin ffmpeg `-y` only writes a path just verified absent).
> - **Root Cause:** Guard placed next to the write, not at the start.
> - **Impact:** Wasted minutes (docker up, base reset, emulator setup) before the user is told to move files away.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Check every wanted `Sxx.mp4` once, before the stack comes up.

> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `record.mjs:64` checks every wanted shot with `target()` before `artisan base` resets the database. It runs after `docker compose up` (`record.mjs:54-62`), so the stack still starts first, but nothing is reset or recorded before the refusal.
> - **Sign-off:** 
