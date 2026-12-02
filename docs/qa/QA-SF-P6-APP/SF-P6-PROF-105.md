---
issue_id: "SF-P6-PROF-105"
name: Log out has no confirmation
type: Wishlist
status: Open
severity: Low
module: "PROF"
---
### One tap on Log out signs the student out at once.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** profile_screen.dart:62 calls logout() directly from the last row, below Appearance and FAQ.
> - **Root Cause:** No confirm step.
> - **Impact:** An accidental tap drops the session; a student who forgot the password is locked out.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Confirm in a small dialog, or accept as is.
