---
issue_id: "AF-P1-ADMN-011"
name: Debt: session sweep only for database driver
type: Wishlist
status: Open
severity: Low
module: "ADMN"
---
### shortcut: ending an admin's sessions only works with the database session driver (ponytail-debt).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Logged shortcut
> - **Observation:** Accounts.php:215. Other drivers rely on canAccessPanel() per request, which is verified to return 403.
> - **Root Cause:** Declared.
> - **Impact:** None while the driver is database (.env.example default).
> - **Action Items:**
>   - [ ] `Backend`: Revisit if the session driver changes.
>   - [ ] `Frontend`: None
