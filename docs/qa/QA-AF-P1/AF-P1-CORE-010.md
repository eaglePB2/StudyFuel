---
issue_id: "AF-P1-CORE-010"
name: Debt: invite POST timing differs for unknown email
type: Wishlist
status: Open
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
