---
issue_id: "SF-P4-CHKO-114"
name: Compact label, format, double dialog
type: Wishlist
status: Closed
severity: Low
module: "CHKO"
---
### Three small gaps in the audit delta: the compact checkout label drops the word "Subtotal", the progress view is not dart-formatted, and two quick Back presses can stack two dialogs.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility / polish
> - **Observation:** (1) cart_screen.dart:131-133: below 480dp height the screen reader hears only "Checkout · RM 24.50"; the price is present but not labelled as the subtotal. (2) payment_progress_view.dart:18-39: the new SingleChildScrollView nesting is not indented; `dart format` reports the file as changed (analyze is clean). (3) payment_web_view_page.dart:30-33: `_back` awaits `goBack()` before showing the dialog, so two Back presses in that gap both call `_confirmCancel` and stack two dialogs; there is no in-flight guard.
> - **Root Cause:** No semantic label on the compact button; format not run; no in-flight guard.
> - **Impact:** Minor. A TalkBack user may not know what the amount is; formatting noise; a rare double dialog (both resolve safely because cancel is idempotent).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap the compact button in Semantics with a label like "Checkout, subtotal RM 24.50"; run `dart format`; ignore Back while a dialog is open.

> [!check] 2026-12-01 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** (1) cart_screen.dart:132-146: compact bar now exposes one node "Checkout, subtotal RM 24.50" with button role and tap action (checked with a scratch semantics test, one match for "Checkout", button=true, tap=true; deleted after); wide layout unchanged. Note: `excludeSemantics` drops the child's enabled-state flag, harmless here because the button is always enabled. (2) payment_progress_view.dart:18-39 is formatted (`dart format` reports 0 changed over checkout and cart). (3) `_dialogOpen` guard at payment_web_view_page.dart:37-38 and :64, covered by the "second Back" test (payment_web_view_page_test.dart:157-169).
> - **Sign-off:** 
