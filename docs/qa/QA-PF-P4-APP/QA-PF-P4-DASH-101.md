---
issue_id: "QA-PF-P4-DASH-101"
name: Sales tab not refreshed on revisit
type: Wishlist
status: Closed
severity: Medium
module: "DASH"
---
### The Sales numbers are fetched only on first open, not each time the tab is opened again.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Spec deviation (App notes: refresh on open), Medium
> - **Observation:** The shell uses StatefulShellRoute branches (app/lib/core/router/app_router.dart:39-42), which keep the Sales screen mounted, so salesDashboardProvider (app/lib/features/merchant_sales/providers/sales_providers.dart:25-31, autoDispose) stays watched and is never refetched on tab switch. The comment at sales_providers.dart:23-24 says opening the tab again fetches afresh, which is not true while the app stays running. No test covers a tab revisit.
> - **Root Cause:** autoDispose only drops the provider when no widget watches it; an offstage tab branch still watches.
> - **Impact:** A stall that leaves Sales open on the shell and returns hours later sees old totals until it pulls to refresh or changes range. Pull-to-refresh and range change work.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Invalidate salesDashboardProvider when the Sales branch becomes selected (e.g. in the shell's onDestinationSelected / goBranch), add a test that switches tabs and counts fetches, and fix the comment.


> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** app/lib/features/merchant_shell/merchant_shell.dart:27-32 calls `ref.invalidate(salesDashboardProvider)` when the Sales tab (index 2) is selected; the old value stays on screen during the refetch. Comments corrected at sales_providers.dart:23-26 and merchant_sales_screen.dart:20-23. Test merchant_shell_test.dart:138-166 counts fetches (1, then 2 after re-select), holds the second fetch open, and asserts no SalesSkeleton and the old total still shown, then after completion too. Not vacuous: it fails without the invalidate (call count stays 1). Other tabs and the Orders pause chip tests still pass; redirectInputsChanged untouched. Accepted caveat: a deep link to Sales does not refetch.
> - **Sign-off:**
