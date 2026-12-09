---
issue_id: "AF-P3-PAY-102"
name: Restock only from paid, trashed foods included
type: Verification
status: Closed
module: "PAY"
---
### Stock returns only when the previous status was paid, including a soft-deleted food.
> [!check]  Detailed Verification
> - **Test Case:** Refunds.php:51-58 and RefundTest 'puts the stock back only when the order was still paid' (dataset over statuses) and 'restocks a food the partner has since removed'.
> - **Result:** Food::withTrashed() locked in id order; increment by item quantity; preparing, ready and collected leave stock alone. order_items.food_id is restrictOnDelete, so a missing food cannot occur.
> - **Conclusion:** Money and stock rules correct.
