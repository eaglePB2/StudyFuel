---
issue_id: "SF-P5-ORDR-105"
name: List poll resets pages; error screen flashes
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The 30 s poll replaces the list with page 1 only, and on an error screen it flashes the skeleton.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Pagination / polling UX
> - **Observation:** paged_notifier.dart:66-71 replaces state with page 1 on every refresh, so a student scrolled into page 2 is thrown back. Lines 59-61: with an empty list and status error, every poll sets status loading, so the error view blinks to a skeleton every 30 s.
> - **Root Cause:** refresh serves both poll and pull-to-refresh with no page memory; firstLoad also matches the error state.
> - **Impact:** Active orders beyond 15 are unlikely, so the first point is small. The error flash is visible on a bad connection.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Skip the poll when status is error, and do not enter loading from error; refetch loaded pages or skip poll when more than one page is loaded.


> [!check] 2026-12-01 Re-Audit
> - **Status:** Still open
> - **Resolution:** Half fixed. Pagination is fixed: poll() re-fetches every loaded page in place and fails silently (paged_notifier.dart:84-110; test orders_providers_test.dart:168). The error flash is not: on an empty error list poll() sees status != loaded and calls refresh() (line 85), where firstLoad is true (line 59) and the status is set to loading (line 61), so the skeleton still replaces the error view every 30 s. Keep open as Low; fix by returning from poll() when status is error (the user has Retry).
> - **Sign-off:** 


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 
