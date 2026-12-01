---
issue_id: "SF-P4-CHKO-115"
name: PayPal Back, load error, landscape
type: Verification
status: Closed
module: "CHKO"
---
### The PayPal Back, load-error and landscape changes behave as intended, apart from the dialog race in SF-P4-CHKO-113.
> [!check]  Detailed Verification
> - **Test Case:** Read the diff and ran payment_web_view_page_test.dart and landscape_test.dart (in the full run). Back with history steps back with no dialog; at the first page it asks; "Keep paying" keeps state and route; "Cancel payment" cancels once and returns to /checkout; the close button always asks (history untouched); Back during capture is ignored. Cancel stays idempotent (payment_notifier.dart:90-91 returns unless AwaitingApproval). Load error: main frame only (payment_web_view.dart:62), "Couldn't load PayPal" with Retry (new ValueKey rebuilds the web view, payment untouched, create count stays 1) and Cancel (direct, no dialog); Back in the error state goes to the dialog, not goBack. Background set to colorScheme.surface. The fake mirrors the real controls (goBack, onLoadError). integration_test/checkout_flow_test.dart analyzes clean; its fake only calls `spec.allowNavigation` and never taps close/Back, so the new required spec fields do not affect it. Progress view scrolls at 800x360 and 2.0x. flutter analyze: app and app/widgetbook clean.
> - **Result:** Pass.
> - **Conclusion:** Meets the stated checks, except CHKO-113. Not run: a real device web view (history, onWebResourceError, background colour), integration_test, TalkBack.
