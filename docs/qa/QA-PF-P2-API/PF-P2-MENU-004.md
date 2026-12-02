---
issue_id: "PF-P2-MENU-004"
name: Shortcut debt: 16 MP image cap
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### ponytail-debt: one shortcut marker, now in the shared image service.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Debt ledger (Should-fix, non-blocking)
> - **Observation:** backend/app/Services/ImageService.php:12 'shortcut: 16 MP cap keeps GD under the 128M memory_limit; raise it together with the limit.'
> - **Root Cause:** Deliberate limit, now shared by avatars and food images (800 px output).
> - **Impact:** Fine at current load; lifting it needs the memory limit raised too.
> - **Action Items:**
>   - [ ] `Backend`: Keep on the debt list and revisit with memory_limit. Food photos at maxWidth 1600 are far below the cap.
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged by design (ImageService.php:12 shortcut stays on the debt list). Low wishlist, non-blocking.
> - **Sign-off:** 
