---
issue_id: "PF-P4-DASH-007"
name: Top foods and ratings maths
type: Verification
status: Closed
severity: -
module: "DASH"
---
### Top foods ordering, cap 5, soft-deleted foods; rating average rounding, hidden and trashed handling.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest top_foods and ratings cases; php probe on PHP 8.5.13: round(87/20,1)=4.4, 17/4=4.3, 29/20=1.5, 217/50=4.3. order_items.food_id is restrictOnDelete so a hard-deleted food cannot orphan a line.
> - **Result:** Ordering quantity desc, revenue desc, name, id; is_deleted true for trashed foods under their current name; hidden_at excluded everywhere; rating windows use created_at converted to UTC; average null when count 0; money averages use intdiv(2*rev+n, 2*n) (half up, no floats).
> - **Conclusion:** Verified. Rating average uses a float division but only for the 1-decimal rating, not money, and rounds correctly.
