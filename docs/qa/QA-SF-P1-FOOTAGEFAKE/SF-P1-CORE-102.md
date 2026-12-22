---
issue_id: "SF-P1-CORE-102"
name: "Old FAKE- payment pages now 404"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The dev card page route only accepts `DEMO-` ids, so payments created before this change (`FAKE-`) no longer open.

## Summary

### Description

`backend/routes/web.php:39` constrains `{id}` to `DEMO-[A-Z0-9]{12}`. A local database that already holds a `pending_payment` order with a `FAKE-...` provider id gets a 404 from its approve link. Dev and testing only (the route exists only with the fake driver in local/testing). Captured and refunded old rows are unaffected (they show their old ids in the admin).

### Expected behavior

* Either accept both prefixes, or say in the docs that pending dev orders from before this change must be recreated.

### Actual behavior

* 404 for old `FAKE-` pending payments.

### Suggested Action Items

- [ ] `Decision`: widen the constraint to `(DEMO|FAKE)-[A-Z0-9]{12}`, or accept as is (dev only, rows recreate in seconds).

## Detail

**Issue classification:** Wishlist, Low. No production or student impact; judged acceptable for dev.

**Root cause:** id prefix changed with the route constraint in one step; no compatibility for existing rows.

**Evidence:** `backend/routes/web.php:39`; `PaymentPageController.php:31` looks up by exact provider id. None as a screenshot.

**Not checked:** a database with real old rows (no stack started).

## History

None yet.
