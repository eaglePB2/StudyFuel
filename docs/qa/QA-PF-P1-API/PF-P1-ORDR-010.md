---
issue_id: "PF-P1-ORDR-010"
name: Shared transition logic, dev unchanged
type: Verification
status: Closed
module: "ORDR"
---
### Order::advanceLocked is the single locked transition and the existing dev advance behaves as before.
> [!check]  Detailed Verification
> - **Test Case:** Read Order.php:51-72 against the old advanceByCode (find under lock, then validate). Full suite, including the existing dev advance command and HTTP hook tests, passes.
> - **Result:** advanceByCode delegates to advanceLocked; 404 still precedes 422; a null target still throws LogicException after the lookup. 690 tests pass.
> - **Conclusion:** No regression.
