---
issue_id: "SF-P2-AUTH-103"
name: Code input screen-reader semantics
type: Wishlist
status: Open
severity: Medium
module: "AUTH"
---
### SfCodeInput hides its real TextField with Opacity 0, which also drops its semantics, so TalkBack may not expose a focusable editable field.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility
> - **Observation:** Outer Semantics(textField: true, label) wraps a Stack: cells under ExcludeSemantics and the real TextField under Opacity(opacity: 0). RenderOpacity at 0 excludes the subtree from semantics, so the outer node may have no focus, setText or tap actions. Not verified on a device; unit tests check only the label text.
> - **Root Cause:** app/lib/core/components/sf_code_input.dart:182-189
> - **Impact:** Possible blocker for screen-reader users entering verification and reset codes (PRODUCT.md a11y).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Verify with TalkBack. If broken, rely on the transparent text style already set instead of Opacity, or use Opacity(alwaysIncludeSemantics: true). Add a semantics test for focus and setText actions.
