---
issue_id: "SF-P4-CHKO-101"
name: Pay disabled after Back during create
type: Bug
status: Open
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
