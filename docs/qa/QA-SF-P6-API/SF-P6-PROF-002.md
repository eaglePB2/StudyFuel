---
issue_id: "SF-P6-PROF-002"
name: 16 MP pixel cap not in contract
type: Wishlist
status: Open
severity: Low
module: "PROF"
---
### A valid large photo is refused with a 422 that the contract does not describe.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Known deviation (`shortcut:` comment, debt) and contract gap
> - **Observation:** backend/app/Http/Requests/Profile/AvatarRequest.php:12-16 and :33 reject images over 8000 px per side or 16 MP ("The avatar is too large in pixels."). docs/api/profile-v1.md lists only type, 5 MB and 128 px minimum. The 20000x20000 header case is tested; the exact 16 MP boundary is not.
> - **Root Cause:** GD needs about 4 bytes per pixel and the container `memory_limit` is 128M.
> - **Impact:** Low: a 50 MP phone photo under 5 MB is refused if the app does not downscale. The app notes ask for 1024 px, so normally fine.
> - **Action Items:**
>   - [ ] `Backend`: Add one line to docs/api/profile-v1.md (max 16 MP / 8000 px); optional boundary test.
>   - [ ] `Frontend`: Keep `maxWidth`/`maxHeight` 1024 on the picker.
