---
issue_id: "QA-SF-P7-WHEEL-07"
name: Chosen slot silently moves when taken
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### When the student's chosen slot becomes full or passed on a quote refresh, the notifier now moves to the first free slot without telling them.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX (checkout "Pick a time")
> - **Observation:** `pickup_choice_notifier.dart:50-53`: a dropped chosen slot is replaced by `free.first` (before the fix it was cleared and Pay waited for a tap). The wheel re-centres and the footer text changes to "Pickup at ...", but nothing says the time changed.
> - **Root Cause:** `_resolve` treats a lost choice the same as no choice.
> - **Impact:** Low: the footer and wheel both show the new time, but a student who glances only at the Pay button could pay for a time they did not pick.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Show a one-line inline notice (for example "12:30 is no longer free, moved to 12:45") when an explicitly chosen slot is replaced.
