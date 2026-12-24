---
issue_id: "SF-P7-SLOT-015"
name: "API doc still says FOR UPDATE"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "SLOT"
github_issue: "None"
---
# The Locking section of the pickup slots API doc still names FOR UPDATE for the create path.

## Summary

### Description

docs/api/pickup-slots-v1.md:36 says capacity is checked under a `FOR UPDATE` lock on the merchant row. Since SF-P7-SLOT-001 the create path uses `FOR NO KEY UPDATE`; only capture keeps `FOR UPDATE`. ADR 0008 was updated, the API doc was not.

### Expected behavior

* The Locking section states the lock mode per endpoint, as ADR 0008 does.

### Actual behavior

* One mode (`FOR UPDATE`) is given for both endpoints.

### Suggested Action Items

- [ ] `Backend`: Edit docs/api/pickup-slots-v1.md:36-38: create is `FOR NO KEY UPDATE`, capture is `FOR UPDATE`.

## Detail

**Issue classification:** Documentation consistency.

**Root cause:** The fix touched ADR 0008 only.

**Evidence:**

- `grep -n "FOR UPDATE" docs/api/pickup-slots-v1.md` returns line 36.

**Not checked:** None

## History

**Re-audit 2026-12-24 (2063c26):** Closed. docs/api/pickup-slots-v1.md:36-38 now gives `FOR NO KEY UPDATE` for create (OrderController.php:73) and `FOR UPDATE` for capture (OrderCapture.php:176), matching ADR 0008 line 19.

**Closed 2026-12-24:** Doc edited to match code, checked by QA-SF-P7-SLOTDOCTZ. Pull request none yet, commit 2063c26. Checked by: reading doc, code and ADR side by side. Not tested: None
