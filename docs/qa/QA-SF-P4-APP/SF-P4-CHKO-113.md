---
issue_id: "SF-P4-CHKO-113"
name: Cancel dialog outlives payment state
type: Bug
status: Closed
severity: High
module: "CHKO"
---
### If PayPal approves (or the state otherwise changes) while the "Cancel payment?" dialog is open, the dialog stays on top of the Confirming screen and tapping "Cancel payment" throws a StateError.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Race condition / lifecycle
> - **Observation:** `_confirmCancel` (payment_web_view_page.dart:37-57) opens the dialog on the root navigator and then calls `ref.read(paymentProvider.notifier)` after the await (line 51). When the return_url navigation fires while the dialog is open, `allowNavigation` moves the state to PaymentCapturing, `PaymentScreen` swaps `PaymentWebViewPage` for `PaymentProgressView` (payment_screen.dart:25-31) and the page State is disposed, but the dialog is not dismissed. Result: a stale "Cancel payment?" dialog covers "Confirming payment..."; tapping "Cancel payment" pops it, then `ref.read` on the unmounted State throws `Bad state: Using "ref" when a widget is about to or has been unmounted is unsafe` (unhandled async error). `cancel()` would be a no-op anyway (state is not AwaitingApproval), so the student is offered a cancel for a payment already being captured. The same applies to the cancel_url path and any other state change while the dialog is open.
> - **Evidence:** Reproduced with a temporary widget test (deleted after the run; copy at C:/Users/Owner/AppData/Local/Temp/claude/ea869a1bf00deca3/3378f4f1-d8cb-4b11-934a-d22a90651857/scratchpad/zz_qa_race_test.dart): open the dialog via the close button, call `paymentProvider.notifier.allowNavigation('$returnUrl&token=T1&PayerID=P1')`, settle. Output: `STATE PaymentCapturing`, `DIALOG STILL OPEN: true`, `CONFIRMING: true`; tapping "Cancel payment" then raised the StateError from `_PaymentWebViewPageState._confirmCancel (payment_web_view_page.dart:51)`; `cancel calls 0`. Existing tests do not cover this (payment_web_view_page_test.dart only tests Back during capture, not a capture that starts while the dialog is open).
> - **Root Cause:** The dialog is not tied to the payment state; the page does not close it when it leaves AwaitingApproval, and uses `ref` after an await without a `mounted` check.
> - **Impact:** A student who approved on PayPal while the dialog was up sees a misleading dialog during capture and an unhandled exception. Low data risk (the cancel is a no-op), but it breaks "no dialog left open after a state change", which the audit fix targeted.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Read the notifier before the await (or check `mounted`), and dismiss the dialog when the payment state leaves AwaitingApproval (e.g. `ref.listen` on paymentProvider that pops the dialog route). Add a test: dialog open + approve, expect no dialog and no exception.

> [!check] 2026-12-01 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** `_confirmCancel` (payment_web_view_page.dart:36-66) reads the notifier and the root navigator before the await (:39-40), listens with `ref.listenManual` and pops the dialog with `false` when the state leaves AwaitingApproval (:42-44), closes the subscription and clears `_dialogOpen` right after the dialog returns (:63-64), and calls `cancel()` on the pre-read notifier (:65), which is itself a no-op unless the state is AwaitingApproval (payment_notifier.dart:61-62), so no second server cancel after capture. A listener pop returns `false`, so it never counts as a confirm. The three new tests in payment_web_view_page_test.dart:122-171 fail against the HEAD version of the page (2 of 3 hit the exception/dialog assertions; the approval test also guards the dialog) and pass with the fix. Residual, not a bug: the listener pops the top root route, so two state changes in the same synchronous block would pop a second route; no code path does that today (each transition out of AwaitingApproval is one assignment).
> - **Sign-off:** 
