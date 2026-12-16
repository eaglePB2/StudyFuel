---
issue_id: "PF-P1-CORE-006"
name: No test pins logo semantics
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### No test asserts the merchant header semantic or that the form-scaffold logo is now announced.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** `merchant_shell_test.dart:88-98` checks the asset and brand finders but not the `header: true` / "PartnerFuel orders" label (`merchant_orders_screen.dart:88-94`). `sf_form_scaffold.dart:91-97` used to wrap the wordmark in `ExcludeSemantics`; the logo is now announced as "StudyFuel" before the heading on every auth screen (probably fine, but a behaviour change that nothing pins).
> - **Root Cause:** Tests assert widgets, not the semantics tree.
> - **Impact:** A later edit can drop the header or label unnoticed.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add `tester.getSemantics(...)` assertions: header flag + label on the merchant AppBar; one "StudyFuel" label on the login screen.
