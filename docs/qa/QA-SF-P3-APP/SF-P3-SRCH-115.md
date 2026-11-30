---
issue_id: "SF-P3-SRCH-115"
name: Virtualisation test cannot fail
type: Wishlist
status: Closed
severity: Medium
module: "SRCH"
---
### The new "results are virtualised" test also passes on the old ListView code, so it proves nothing about the change.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** search_screen_test.dart:96-111 asserts fewer than 30 FoodSummaryCard are built. Mutation: restored the previous `ListView(children: [...])` screen from HEAD and ran `--plain-name virtualised`: it passed. A `ListView` with a children list already builds elements lazily, so the test does not distinguish it from `SliverList.builder` (search_screen.dart:174-178). The only real gain is that card widgets are now created lazily too.
> - **Root Cause:** The assertion measures built elements, which both structures keep small.
> - **Impact:** The P2 item "virtualised results" is not guarded by a failing test; the switch to slivers is a small improvement rather than a fix. Pull-to-refresh on the CustomScrollView also has no test.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Assert on the builder (find a SliverList whose delegate is a SliverChildBuilderDelegate) or drop the claim; add a pull-to-refresh test.

> [!check] 2026-11-30 Re-Audit
> - **Status:** Fixed
> - **Resolution:** search_screen_test.dart:~96 now asserts a SliverChildBuilderDelegate exists, no SliverChildListDelegate exists, built cards under 30 and that scrolling disposes the first items. Mutation: replacing `SliverList.builder` (search_screen.dart:~175) with `SliverList(delegate: SliverChildListDelegate([...]))` makes it FAIL. A new 'pull to refresh reloads page 1' test (RefreshIndicator onRefresh, search_screen.dart:139) FAILS when onRefresh is replaced by a no-op. Both restored (md5 verified).
> - **Sign-off:** 
