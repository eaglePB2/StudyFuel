---
issue_id: "AF-P1-PART-103"
name: Partner create, deactivate, reactivate
type: Verification
status: Closed
module: "PART"
---
### Account and shop are created in one transaction; deactivation unlists the shop, revokes tokens, writes two audit entries; reactivation leaves the shop hidden.
> [!check]  Detailed Verification
> - **Test Case:** PartnerTest (create, case-insensitive unique shop name, rollback, field validation, deactivate, reactivate, columns, search, status filter, edit).
> - **Result:** All pass.
> - **Conclusion:** Partner spec met.
