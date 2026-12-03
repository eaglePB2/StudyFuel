---
issue_id: "PF-P4-DASH-011"
name: Index migration
type: Verification
status: Closed
severity: -
module: "DASH"
---
### Migration adds only the (merchant_id, paid_at) index and is reversible.
> [!check]  Detailed Verification
> - **Test Case:** Read 2026_12_03_110000_add_merchant_paid_at_index_to_orders_table.php.
> - **Result:** up() adds the index, down() drops it by the same column list, no other schema change in the diff.
> - **Conclusion:** Verified.
