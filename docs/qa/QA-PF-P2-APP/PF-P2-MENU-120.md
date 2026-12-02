---
issue_id: "PF-P2-MENU-120"
name: Refresh physics, no regressions
type: Verification
status: Closed
module: "MENU"
---
### AlwaysScrollableScrollPhysics on the empty and list branches is correct and causes no double refresh or state regression.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_menu_screen.dart:150-175. Ran the full app suite and flutter analyze.
> - **Result:** Both branches that sit inside the single RefreshIndicator now use AlwaysScrollableScrollPhysics, so a drag on a short or empty list reaches the indicator. The error state returns before the RefreshIndicator with its own Try again (onRetry: _menu.refresh), so there is one refresh path per state and no double firing. Existing keys, the 96 dp FAB padding and the empty-state layout are unchanged. flutter analyze: no issues. flutter test: 1285 passed, 0 failed (the 3 new tests included). Not run: a device check of the pull gesture, and the integration test.
> - **Conclusion:** Works.
