---
issue_id: "SF-P6-PROF-106"
name: Theme saving shares cart prefs
type: Wishlist
status: Open
severity: Low
module: "PROF"
---
### ThemeModeNotifier imports sharedPreferencesProvider from the cart feature and does not handle a failed write.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Structure
> - **Observation:** theme_mode_notifier.dart:3 imports features/cart/cart_notifier.dart for sharedPreferencesProvider; set() at :16-19 sets state, then awaits setString with no error handling (called without await from appearance_sheet.dart:175).
> - **Root Cause:** The shared prefs provider lives in the cart feature.
> - **Impact:** A profile-to-cart dependency that grows; a failed write is lost silently (theme reverts next launch).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Move sharedPreferencesProvider to core and ignore a write failure on purpose.
