---
issue_id: "SF-P4-CHKO-018"
name: Migration constraints and money handling
type: Verification
status: Closed
module: "CHKO"
---
### Schema enforces the contract and money is integer sen throughout.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/OrderSchemaTest.php (10 tests); migration 2026_11_30_100000_create_orders_tables.php read.
> - **Result:** Unique code and provider_order_id, enum statuses/drivers, non-negative totals and prices, quantity > 0, one line per food per order, restrictOnDelete on user/merchant/food, cascade of items and payments, down() drops all three. Totals are int arithmetic in CheckoutQuoter, casts are integer, no float on any money path.
> - **Conclusion:** Meets the Data model section.
