---
issue_id: "PF-P3-STOR-008"
name: Hours replace and rules
type: Verification
status: Closed
severity: -
module: "STOR"
---
### PUT /partner/store/hours enforces every hours rule with hours.N.field keys and replaces in one transaction.
> [!check]  Detailed Verification
> - **Test Case:** StoreHoursRequest.php, PartnerStoreController.php:34-39, StoreTest.php:153-224: replace, [] allowed, 8 rows rejected, hours key required array, weekday 1-7 distinct, HH:MM, opens<closes, break both-or-neither, opens<bs<be<closes, non-array row, nothing changes on any error.
> - **Result:** Pass. Errors keyed hours.N.field. DB::transaction wraps delete plus createMany; validation runs before it so rollback on a DB failure is not itself tested (acceptable).
> - **Conclusion:** Contract Hours section implemented.
