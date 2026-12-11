---
issue_id: "AF-P2-FOOD-001"
name: Row spoken label contradicts itself
type: Wishlist
status: Fixed
severity: Medium
module: "FOOD"
---
### An admin-hidden active food is announced as both hidden and on the menu.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility / copy
> - **Observation:** app/lib/features/merchant_menu/menu_food_row.dart:39-40 builds the label 'hidden by admin, on the menu' for a food that is isActive and admin-hidden. The server counts it Off.
> - **Root Cause:** The label uses food.isActive for on/off while the visuals and counts use food.countsAsOn.
> - **Impact:** Screen reader users hear a contradiction; the visual row is dimmed and badged as off.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Use food.countsAsOn in the on/off words (line 40) and add a semantics test for an admin-hidden active food.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit 2f06333. menu_food_row.dart:39-43 announces one status phrase; test app/test/features/merchant_menu/menu_food_row_test.dart 'an admin-hidden active food is announced once, as hidden'. Fails without the fix (reverted).
> - **Sign-off:** 
