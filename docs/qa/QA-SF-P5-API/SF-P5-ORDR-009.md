---
issue_id: "SF-P5-ORDR-009"
name: Migration constraints and down
type: Verification
status: Closed
module: "ORDR"
---
### Status CHECK is dropped and re-added, pickup CHECK added, down() reverses cleanly.
> [!check]  Detailed Verification
> - **Test Case:** Migration read line by line: orders_status_check rebuilt with 8 values, unique token index, CHECK that paid-or-later needs a token, down() drops the new table and CHECK, maps preparing/ready/collected back to paid before restoring the old CHECK, then drops the columns. PickupTokenTest.php runs down() then up() on live PG.
> - **Result:** Pass apart from the large-data backfill (SF-P5-ORDR-001).
> - **Conclusion:** Safe on PostgreSQL.
