---
issue_id: "AF-P2-FAQ-005"
name: Integration tests unrun, seed-dependent
type: Wishlist
status: Open
severity: Low
module: "FAQ"
---
### New integration tests rely on backend seed names and were not run.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Process / verification
> - **Observation:** app/integration_test/profile_flow_test.dart (FAQ category 'Ordering & pickup', question 'How do I order?') and partner_menu_flow_test.dart ('Admin Hidden Food') need the AF-P2 backend seed. Intentionally not run in this audit (backend not merged).
> - **Root Cause:** Tests are written against a contract not yet implemented.
> - **Impact:** Names may drift from the seeder and fail on first run.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: After the backend merge, run both on the emulator and align names; no store or review integration coverage exists (spec only asks for FAQ and Menu).
