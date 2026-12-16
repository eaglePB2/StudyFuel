---
issue_id: "PF-P1-CORE-008"
name: Lockfile: xml downgraded, versions differ
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The flutter_svg lockfile change downgrades a transitive package and the Widgetbook lock resolves other versions than the app.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Dependency hygiene
> - **Observation:** `app/pubspec.lock` "6 changes": new `flutter_svg 2.5.1` (direct), `path_parsing 1.1.0`, `vector_graphics 1.3.2`, `vector_graphics_codec 1.2.0`, `vector_graphics_compiler 1.3.4`; and `xml` DOWNGRADED 7.1.0 to 7.0.1 (transitive, solver-driven; the cause was not traced). `app/widgetbook/pubspec.lock` resolves `flutter_svg 2.6.0`, `vector_graphics_compiler 1.3.9`, plus new `petitparser 7.3.0`, `cli_util 0.6.2`, `xml 7.0.1`.
> - **Root Cause:** Two separate lock files solved independently.
> - **Impact:** Low: analyze and the 185 targeted tests pass. The catalogue renders a newer SVG engine than the shipped app.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Record in the PR that `xml` moved 7.1.0 to 7.0.1; optionally align the Widgetbook lock with the app (`flutter pub upgrade --precise`).
