---
issue_id: "SF-P4-CHKO-104"
name: Unexpected error freezes capture screen
type: Wishlist
status: Closed
severity: Medium
module: "CHKO"
---
### Any non-ApiException error during capture or order creation leaves the unskippable Confirming payment screen forever.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Resilience
> - **Observation:** payment_notifier.dart:131 and :101-114 catch only ApiException (and CartInvalidException). Anything else escapes after state = PaymentCapturing (line 126), leaving PaymentProgressView, which has PopScope(canPop: false) and no buttons (payment_progress_view.dart:15-17). Same for PaymentCreating and PaymentCancelling.
> - **Root Cause:** Catch clauses are narrow and there is no timeout or escape from the progress states.
> - **Impact:** Rare, but the student would have to kill the app, and a paid capture would not show its result.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a catch-all that moves to PaymentFailed with retry capture (capture is idempotent) and a generic message; consider a visible Back/Retry after a long wait.


> [!check] 2026-12-01 Re-Audit
> - **Status:** Fixed
> - **Resolution:** payment_notifier.dart:114-118, 142-144 and 73: create, capture and cancel now catch Object; non-API errors map to ApiServerException(500) (payment_notifier.dart:125-126), giving the generic 'Something went wrong on our side' copy with retry (new order for create, capture retry for capture), and cancel always returns to Idle. Three new tests in payment_flow_test.dart ('a non-API error while capturing / creating / cancelling') fail without the fix (state stuck in progress).
> - **Sign-off:** 
