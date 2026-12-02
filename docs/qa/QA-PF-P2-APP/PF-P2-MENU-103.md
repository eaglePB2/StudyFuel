---
issue_id: "PF-P2-MENU-103"
name: Form can be left while saving
type: Wishlist
status: Closed
severity: Medium
module: "MENU"
---
### Leaving the form during a save lets the list refresh before the save lands, so the new or edited food is missing until the next pull-down.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Race / UX
> - **Observation:** food_form.dart:312-316: PopScope only blocks leaving when the form is dirty and ignores _saving. A dirty form asks to discard and the user can confirm mid-save; a clean edit that is mid-PATCH pops freely. _openForm (merchant_menu_screen.dart:53-56) refreshes the list as soon as the form pops, possibly before the POST returns. After dispose the result is dropped (food_form.dart:176): no snackbar and no later refresh.
> - **Root Cause:** canPop ignores _saving, and nothing refreshes the list when a save finishes after the form is gone.
> - **Impact:** Rare on a good connection. On slow Wi-Fi a stall may think the food was not saved and add it again, which then fails on the unique name.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Set canPop false while _saving (swallow the back press), or let the notifier own the save so it can refresh when done.

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** food_form.dart:160-163 reads the repo, messenger and menu notifier before the await. :180 refreshes the list after any result except a failure, even when the form is gone, and :181 returns on !mounted before any setState or context use. Delete does the same (:287-296). Test "leaving mid-save" (food_form_test.dart:630) saves a dirty add form, pops the route mid-POST, then completes the POST. It expects no exception, one create, and more list calls after the pop than before. On the old code the result was dropped after dispose with no refresh, so the list count would not grow and it fails there. Passes now. Note: the save is still not blocked from being left (the user can leave mid-save by design); the fix makes the list catch up. Untested edge: a save that finishes while the Discard dialog is open calls context.pop at :185, which could pop the dialog instead of the form; not logged as it needs a very narrow timing.
> - **Sign-off:** 
