---
issue_id: "SF-P3-SRCH-118"
name: Query cap and sliver results verified
type: Verification
status: Closed
module: "SRCH"
---
### The 100 character cap works in the normal flow and the sliver search screen keeps its previous behaviour.
> [!check]  Detailed Verification
> - **Test Case:** Read the diff of sf_search_bar.dart, search_notifier.dart, search_screen.dart; ran the full suite; mutated the clamp; wrote a scratch widget test for onChanged calls (deleted afterwards).
> - **Result:** The formatter runs once per edit (a 5-char limit on 'abcdefgh' gave one onChanged call, text 'abcde'), there is no loop, and with no formatters (Home, read-only) onChanged passes straight through. Cursor and composing are clamped by Flutter's own truncate. The notifier clamp splits no surrogate pair, the debounce is unchanged, and removing the clamp failed 2 notifier tests. Slivers: `_scroll` stays on the CustomScrollView with AlwaysScrollableScrollPhysics, so pull-to-refresh, infinite scroll (including the not-scrollable case, search_screen.dart:51-57), footer retry, keyboard dismiss on drag, the maxContentWidth cap and the live-region count are unchanged; existing tests for infinite scroll, footer retry, empty, error, loading and overflow all pass. The comment at search_screen.dart:152 overstates things: the header is still disposed when scrolled far off screen, as before (text survives in the external controller). Pull-to-refresh has no test.
> - **Conclusion:** Behaviour matches the previous screen apart from SF-P3-SRCH-114.
