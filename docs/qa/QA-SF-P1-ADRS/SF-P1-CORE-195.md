---
issue_id: "SF-P1-CORE-195"
name: "Index rows match records"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The index README rows match each record's title and status.

**Test case:** Compared docs/decisions/README.md rows 0001 to 0008 with each record's heading, Status line and key numbers (72 hours, 5 minutes, ASAP uncapped, PAYMENT_DRIVER).

**Result:** All eight rows say Accepted, like the records; titles are shortened but equivalent; the one-line summaries agree with the record text. The root README.md line 101 lists the same eight topics.

**Conclusion:** No index mismatch. 0007's status note about hardening is the only extra, and it is not in the index.
