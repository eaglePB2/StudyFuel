---
issue_id: "SF-P1-CORE-052"
name: No test that the scope keeps the navigator mounted
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### `PartnerThemeScope` documents that toggling `partner` keeps the child mounted, but no test proves it.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test
> - **Observation:** `app/test/core/theme/partner_theme_test.dart:60-85` checks the accent per brightness, each case in a fresh pump. Nothing pumps `partner: false` then `true` and checks a `StatefulWidget` child keeps its state. Reading the code: `Theme` is always built at the same tree position, so it holds today.
> - **Root Cause:** The widget comment names the sign-in/sign-out guarantee, the test only checks colours.
> - **Impact:** A later edit (for example returning `child` directly when not partner) would remount the navigator on sign-in and lose route state, and no test would fail.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add one widget test: pump with partner false, then true, assert a counter state in the child survives.
