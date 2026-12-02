---
issue_id: "PF-P2-MENU-114"
name: Optimistic switch, rollback and in-flight guard
type: Verification
status: Closed
module: "MENU"
---
### Single-request switch behaviour works; the refresh race is MENU-101.
> [!check]  Detailed Verification
> - **Test Case:** Ran the switch group in menu_list_test.dart; read partner_menu_providers.dart:300-329.
> - **Result:** The switch and counts flip at once, PATCH sends {is_active}, the switch is disabled while the id is busy and a second tap sends nothing; a network failure rolls back the row and counts and shows a snackbar; a 404 says the food is gone and reloads. ref.mounted is checked after each await. refresh() uses a generation counter so an older answer is dropped (filter and search races).
> - **Conclusion:** Works for the single-request case; the refresh-during-flight case is MENU-101.
