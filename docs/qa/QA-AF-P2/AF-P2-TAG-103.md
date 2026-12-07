---
issue_id: "AF-P2-TAG-103"
name: Tag rename, merge and delete
type: Verification
status: Closed
module: "TAG"
---
### Tag actions run in transactions, skip duplicate links, delete the source and audit the moved count.
> [!check]  Detailed Verification
> - **Test Case:** Read Tags.php; TagAdminTest.php (merge with overlapping links, rename rules, delete count).
> - **Result:** Merge locks both tags in id order, moves only links the target lacks, deletes the source, audits {merged, links_moved}; self-merge throws; rename reuses Tag::isValidName and regenerates the slug; delete shows the usage count (removed foods included); every action is audited. Row actions use manage; no create or edit page.
> - **Conclusion:** Spec points met.
