---
issue_id: "SF-P5-ORDR-102"
name: Detail refresh can apply stale response
type: Wishlist
status: Closed
severity: Medium
module: "ORDR"
---
### The order detail poll and the post-rating reload have no ordering guard, so an older response can overwrite a newer one.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Race condition
> - **Observation:** OrderDetailNotifier.refresh (orders_providers.dart:62-69) sets state when its request finishes. The 15 s poll and rate() (line 75) can overlap on a slow network; a poll sent before the change can return after a newer reload. PagedNotifier has a generation counter (paged_notifier.dart:44); this notifier does not.
> - **Root Cause:** No sequence number on refresh.
> - **Impact:** Status text or the QR could step back briefly (ready to preparing) until the next poll. The rating line keeps its own copy, so a saved rating stays visible.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a request counter in refresh and drop answers from older calls, as PagedNotifier does.


> [!check] 2026-12-01 Re-Audit
> - **Status:** Fixed
> - **Resolution:** OrderDetailNotifier has a sequence counter: build() and refresh() bump _seq and refresh applies its answer only if ref.mounted and seq == _seq (orders_providers.dart:202-221). rate() reloads through refresh, so it is covered. Test: orders_providers_test.dart:215 (overlapping loads, newer wins). Residual, not worth an item: a refresh that finishes before the first build future could be overwritten by it; polling starts only after the first load.
> - **Sign-off:** 
