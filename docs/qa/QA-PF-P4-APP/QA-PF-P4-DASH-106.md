---
issue_id: "QA-PF-P4-DASH-106"
name: Refresh, races, export and pagination are safe
type: Verification
status: Closed
module: "DASH"
---
### Read sales_providers.dart, partner_sales_repository.dart, export_action.dart and the existing PagedNotifier; targeted widget tests for fetch counts, no polling, double tap and throttling.
> [!check]  Detailed Verification
> - **Test Case:** Dashboard is a FutureProvider.family keyed by range, so a slow old response cannot overwrite the newer range. Failed refresh keeps old data with a banner. No timers. Export: guarded by a busy flag plus a disabled button, bearer token via the shared dio client, bytes response keeps the BOM, temp file via path_provider, share_plus sheet, 429 shows a throttle message, share failure shows a snackbar. Reviews pagination reuses PagedNotifier (generation guard, no load-more while loading). No token or body logging found (no LogInterceptor or print in lib). No Android manifest or iOS changes in the diff.
> - **Result:** Conforms, apart from -101.
> - **Conclusion:** 
