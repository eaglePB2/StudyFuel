---
issue_id: "SF-P7-SLOT-015"
name: "API doc still says FOR UPDATE"
type: "Wishlist"
status: "Open"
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

None
