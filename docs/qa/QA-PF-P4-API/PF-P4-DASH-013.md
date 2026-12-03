---
issue_id: "PF-P4-DASH-013"
name: SQL safety
type: Verification
status: Closed
severity: -
module: "DASH"
---
### No user input reaches SQL text.
> [!check]  Detailed Verification
> - **Test Case:** Read of every selectRaw/orderByRaw/whereBetween in PartnerSales.php.
> - **Result:** range is validated by in:today,7d,30d and mapped through DAYS; zone comes from config and is passed as a bound ? parameter; date_trunc unit is a bound parameter; orderByRaw strings are static.
> - **Conclusion:** Verified.
