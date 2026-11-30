---
issue_id: "SF-P3-SRCH-114"
name: Search cap restores stale text after Clear
type: Bug
status: Closed
severity: Medium
module: "SRCH"
---
### After Clear, pasting a long query puts the old 100-character text back instead of the pasted text.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Functional / state sync
> - **Observation:** SfSearchBar keeps `_previous` (sf_search_bar.dart:42) and only updates it inside `_changed` (:52). The Clear button (sf_search_bar.dart:100-101) and SearchScreen._clearFilters (search_screen.dart:61) call `_controller.clear()` without updating it. On Android and Windows the formatter default is `enforced`: when oldValue has exactly 100 characters and a collapsed selection it returns oldValue (Flutter text_formatter.dart, LengthLimitingTextInputFormatter.formatEditUpdate), so the stale 100-char `_previous` wins over the new input.
> - **Evidence:** Scratch widget test (deleted afterwards): enter 100 x 'a', tap tooltip 'Clear search' (controller text becomes ''), then enterText 150 x 'b'. Result: controller text length 100, first char 'a'; onChanged saw ['a100', '', 'a100']. The pasted text is lost and the old query is searched again. No UI screenshot (not run in a browser).
> - **Root Cause:** The component caches the previous value instead of tracking the controller, so programmatic changes (Clear, Clear filters) desync it. A real TextField formatter always receives the true previous value.
> - **Impact:** Type or paste 100 characters, tap Clear, then paste something long: the field shows the old text and the old search reruns. Rare, but silent data loss in the field the new cap was added to.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Reset `_previous` to the controller value whenever the text changes outside `_changed` (Clear button, or a controller listener); add a widget test: 100 chars, Clear, paste 150, expect the pasted text truncated to 100.

> [!check] 2026-11-30 Re-Audit
> - **Status:** Fixed
> - **Resolution:** SfSearchBar now tracks the controller itself: a listener `_onControllerChange` (sf_search_bar.dart:66-92) keeps `_last` current on every change (typing, Clear, programmatic), runs the formatters against the true previous value, skips while an IME composition is active (:71-72) and guards re-entry with `_formatting` (:67, :82-88). Attach/detach happens in initState (:47), didUpdateWidget (:107-112) and dispose (:116); `_previous` is gone. onChanged fires once with the clamped `_ctrl.text` (:96). Verified: type 100, Clear, paste 150 gives 100 chars of the NEW text and onChanged `['b'x100]`; paste 150 into empty; paste over a selection (len 100); backspace flow; controller swap (old controller no longer rewritten); external `controller.clear()`; cursor stays at offset 100 after clamp; no loop or onChanged storm; SearchNotifier clamp (search_notifier.dart:44-50) still protects q. Home's read-only SfSearchBar passes no formatters, so the listener only tracks `_last`. Mutation fail-before: keeping `_last` stale (updated only in onChanged) makes 'type 100, Clear, paste 150', 'external controller cleared in code' and search_screen 'Clear filters then pasting 150' FAIL; removing the composing check makes the IME test FAIL; source restored (md5 verified). Accepted known limit: programmatically setting over-long text while the field holds exactly 100 characters with a collapsed cursor is rejected back to the old value (LengthLimitingTextInputFormatter enforced rule); no code path in the app does this, so it is not a bug.
> - **Sign-off:** 
