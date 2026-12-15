---
issue_id: "SF-P1-CORE-027"
name: Output folder not gitignored
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### The runner's default output folder footage-out/ is not ignored, so videos and a session cookie file can be committed by accident.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Repo hygiene / secrets
> - **Observation:** `record.mjs:14` defaults OUT to `<root>/footage-out`; `.gitignore` (diff) only adds `e2e/demo/out`, `node_modules`, `test-results`. The admin spec writes `admin-state.json` (a logged-in admin session cookie, `admin-footage.spec.ts:19,46`) and `Sxx-raw/` videos into that folder, and the runner never deletes them (`record.mjs:122-123` removes only the .webm/.offset).
> - **Root Cause:** Ignore list was written for the spec's own default folder, not the runner's.
> - **Impact:** A `git add -A` after a recording run stages hundreds of MB of mp4 plus a session cookie (fictional local admin, still a credential).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add `footage-out/` to `.gitignore`; delete `admin-state.json` and `Sxx-raw` after each admin shot.

> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `.gitignore:27` adds `footage-out/`, covering the default OUT (`record.mjs:14`). `admin-state.json` and raw folders are not deleted after each shot, but they now sit in an ignored folder. A custom FOOTAGE_OUT outside it is not covered (acceptable).
> - **Sign-off:** 
