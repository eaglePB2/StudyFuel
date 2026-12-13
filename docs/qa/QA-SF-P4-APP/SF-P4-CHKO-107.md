---
issue_id: "SF-P4-CHKO-107"
name: Payment route blank when Idle
type: Wishlist
status: Closed
severity: Low
module: "CHKO"
---
### Opening /checkout/pay while the payment state is Idle shows an empty white screen.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / edge case
> - **Observation:** payment_screen.dart:39 renders PaymentIdle as an empty Scaffold, and the pop on Idle (lines 18-23) fires only on a state change, so a restored or deep-linked /checkout/pay never leaves. routes.dart:30 and redirect.dart allow the route for any student.
> - **Root Cause:** The listener reacts to transitions, not to the initial state.
> - **Impact:** A student can land on a blank page; Back still works.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: On build with Idle, go back to checkout (or show a message with a button).


> [!check] 2026-12-11 Re-Audit
> - **Status:** Fixed
> - **Resolution:** payment_screen.dart:20-33 initState goes to Routes.checkout after the first frame when the payment state is Idle; the pay bar only pushes the route when AwaitingApproval (checkout_pay_bar.dart:26-28). Test: payment_idle_test.dart. Report: QA-SF-P4-SWEEP2.
> - **Sign-off:** 
