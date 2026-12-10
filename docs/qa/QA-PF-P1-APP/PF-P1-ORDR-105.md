---
issue_id: "PF-P1-ORDR-105"
name: Shortcut debt and unformatted line
type: Wishlist
status: Fixed
severity: Low
module: "ORDR"
---
### One new shortcut: comment names no upgrade trigger, and one changed line is not dart-formatted.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Ponytail debt ledger / hygiene
> - **Observation:** ponytail-debt ledger, 3 markers, 2 with no trigger. new_order_alert.dart:35 'a missing audio device or a disabled haptic is silent' (ceiling: errors swallowed; upgrade: none named, no-trigger; this diff). Pre-existing and untouched by this diff: paged_notifier.dart:108 'a failed poll is silent; the next tick retries' (no-trigger, see ORDR-101) and orders_providers.dart:74 'add a stale banner if QA wants one'. Also paged_list_view.dart:84 is over 80 columns (dart format would change it).
> - **Root Cause:** The swallow is deliberate (an alert must never break the screen) but nothing records a trigger or logs it.
> - **Impact:** Failures of sound or haptics are invisible in debug builds.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a debugPrint under kDebugMode and a trigger in the comment; run dart format on paged_list_view.dart.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit b9aa416. new_order_alert.dart:50-62,64-66 logs haptic and sound failures via debugPrint in debug; shortcut comment removed. Test device_alert_player_test.dart 'a failing haptic or sound is logged in debug and never thrown' checks both log lines and no throw (old code swallowed silently, so no logs).
> - **Sign-off:** 
