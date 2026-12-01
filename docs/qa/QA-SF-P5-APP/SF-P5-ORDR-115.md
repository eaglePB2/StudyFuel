---
issue_id: "SF-P5-ORDR-115"
name: Poll during loadMore collapses pages
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### A poll tick while a next page is loading, or after it failed, falls back to refresh and throws the extra pages away.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Race condition / pagination UX
> - **Observation:** paged_notifier.dart:85 sends poll() to refresh() whenever status is not loaded. With status loadingMore, refresh bumps _generation (line 57) so the running loadMore answer is dropped (lines 128, 144) and state becomes page 1 only (line 66). With loadMoreError the failed-page banner and the earlier extra pages vanish the same way. The tests only cover a poll on a loaded list.
> - **Root Cause:** The non-loaded fallback in poll() is meant for the empty or error list, but it also matches loadingMore and loadMoreError.
> - **Impact:** Needs more than one page of active orders (page size 15) and a tick landing mid-load, so it is rare. The list jumps back to the top and the scroll position is lost.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: In poll(), return when status is loadingMore or loadMoreError; call refresh() only for loading or error with no rows. Add a test with a slow loadMore and a poll.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 
