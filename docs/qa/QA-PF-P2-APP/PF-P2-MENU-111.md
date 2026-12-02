---
issue_id: "PF-P2-MENU-111"
name: Price is integer sen; RM parsing edge cases
type: Verification
status: Closed
module: "MENU"
---
### parseRmToSen never uses double and rejects bad shapes.
> [!check]  Detailed Verification
> - **Test Case:** Read money_input.dart and food_validators.dart; ran menu_rules_test.dart and the food_form price cases.
> - **Result:** 8 -> 800, 8.5 -> 850, 8.50 -> 850, 0.1 -> 10, .5 -> 50, 1000 -> 100000. Rejected: empty, '.', '8.', 1.234, letters, signs, commas, more than 7 whole digits. Range 10..100000 checked by priceInRange; the field filters to digits and a dot. The edit form shows 850 as 8.50. The request body carries an int (test 'create carries int price_sen').
> - **Conclusion:** Works.
