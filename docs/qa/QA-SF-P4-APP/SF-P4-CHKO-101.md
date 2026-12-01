---
issue_id: "SF-P4-CHKO-101"
name: Pay disabled after Back during create
type: Bug
status: Closed
severity: High
module: "CHKO"
---
### Going back while the order is being created leaves the payment state at AwaitingApproval and the Pay button disabled for the rest of the session.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** State machine / navigation race
> - **Observation:** checkout_pay_bar.dart:17-22: _pay awaits start() and only pushes /checkout/pay if context.mounted. If the student taps Back (or system Back) while the Pay button shows its spinner, the checkout screen is gone, start() still finishes and sets PaymentAwaitingApproval (payment_notifier.dart:98), and nothing pushes the payment screen or resets the state. paymentProvider is a root, non-autoDispose NotifierProvider (payment_notifier.dart:16), so the state survives. On the next visit checkout_pay_bar.dart:35 enables Pay only for idle or PaymentCreating, so Pay is disabled with no message. The order stays pending_payment on the server until it expires.
> - **Evidence:** Static trace of the code paths above. No code resets paymentProvider except the payment screen, failure view and success view. No existing test covers Back during creating (payment_flow_test.dart 'Pay shows a spinner and ignores taps while creating' never pops). Not executed: a QA reviewer may not add a test to app/test.
> - **Root Cause:** Payment state is global and only the payment screen resets it; the checkout screen neither blocks Back while Creating nor resets or resumes an orphaned AwaitingApproval state.
> - **Impact:** A student on a slow network who backs out of checkout can no longer pay until the app is restarted, with no explanation. The orphaned order also holds a stale cart snapshot.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Block Back while PaymentCreating (PopScope on CheckoutScreen), or when start() finishes with the screen unmounted call cancel() / reset(); and make CheckoutPayBar recover from a stale AwaitingApproval. Add a widget test: tap Pay with a gated createOrder, pop, complete the gate, reopen checkout, expect Pay enabled.


> [!check] 2026-12-01 Re-Audit
> - **Status:** Fixed
> - **Resolution:** checkout_pay_bar.dart:18-25: when the screen is unmounted after start() returns, _pay now calls payment.cancel(), so the server order is released (cancel runs after createOrder has returned, so the order id exists) and the state returns to Idle; Pay works on the next visit. Other exits checked: a failed or cart-invalid create ends Idle with a notice (payment_notifier.dart:42-46, 106-113), session expiry rebuilds paymentProvider (payment_notifier.dart:29-33) and the unmounted checkout screen then cancels the late order, Back during Capturing stays blocked. Side effect confirmed: after Back-during-create the next checkout visit shows an info notice 'Payment cancelled' (payment_notifier.dart:76-81); cosmetic, accepted. Test payment_flow_test.dart 'Back while creating: order released, Pay works again' would fail without the fix (state stays AwaitingApproval, cancel count 0).
> - **Sign-off:** 
