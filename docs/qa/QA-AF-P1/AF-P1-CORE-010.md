---
issue_id: "AF-P1-CORE-010"
name: Debt: invite POST timing differs for unknown email
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### shortcut: POST /invite skips the token hash check for unknown emails (ponytail-debt).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Logged shortcut
> - **Observation:** InviteController.php:39. Response time could reveal whether an email is an active admin or partner; rate limited to 10/min/IP and the invites are admin-created.
> - **Root Cause:** Declared in a shortcut comment.
> - **Impact:** Theoretical account enumeration.
> - **Action Items:**
>   - [ ] `Backend`: Add a dummy hash check on the unknown path.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 4b36bee. `backend/app/Http/Controllers/InviteController.php:19,43` runs `Hash::check($token, DUMMY_HASH)` when no invite user matches. Proof: `Admin/InviteTest.php::does a dummy hash check for an unknown email so both paths do the same work` (Hash::spy, check called once; without the fix it is called zero times).
> - **Sign-off:** 
