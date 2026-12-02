---
issue_id: "PF-P2-MENU-110"
name: Endpoints, bodies and fields match contract
type: Verification
status: Closed
module: "MENU"
---
### Paths, query, bodies and the multipart field follow docs/api/partner-menu-v1.md.
> [!check]  Detailed Verification
> - **Test Case:** Read partner_menu_repository.dart, partner_food.dart and food_save.dart against the contract; ran menu_rules_test.dart and food_form_test.dart.
> - **Result:** GET /v1/partner/foods?filter=all|on|off|low_stock&q= (repo:22-34, values partner_food.dart:5-8); GET /foods/{id}; POST /foods; PATCH /foods/{id} with a subset; DELETE /foods/{id}; POST /foods/{id}/image multipart field image (repo:49-61); DELETE /foods/{id}/image; GET /partner/tags?q= (repo:66-72). Body keys name, description, price_sen (int), stock (int), is_active, tags (food_save.dart:124-131). PartnerFood.fromJson reads every contract field; meta.counts and low_stock_threshold are parsed. No payment code, no secrets. Wire-level test is missing (MENU-102).
> - **Conclusion:** Conforms.
