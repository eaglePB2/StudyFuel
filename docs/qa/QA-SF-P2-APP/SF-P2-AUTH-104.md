---
issue_id: "SF-P2-AUTH-104"
name: Resend locked 60s on entry
type: Wishlist
status: Open
severity: Low
module: "AUTH"
---
### The verify screen starts a 60 s resend lock on every entry, even when an unverified student arrives via login and no code was just sent.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** initState starts the countdown regardless of how the user arrived. After register this matches the email just sent; after login the code may be old or expired and the user waits a minute for a new one although the server (1/min per user) would accept it.
> - **Root Cause:** app/lib/features/auth/verify_email_screen.dart:41,56
> - **Impact:** Up to 60 s dead time for returning unverified students.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Start the lock only after register (pass a flag) or after an actual resend; otherwise enable Resend at once and rely on the server 429 retry_after.
