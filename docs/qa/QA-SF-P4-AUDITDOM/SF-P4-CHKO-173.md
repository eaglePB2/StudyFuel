---
issue_id: "SF-P4-CHKO-173"
name: "Audit log filter cannot select System"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# An admin cannot filter the audit log to the automatic ("System") entries.

## Summary

### Description

`AdminAuditLogResource.php:61` filters by `relationship('admin', 'name')`, which lists only real admins. The new System rows (`admin_id` null) show in the table but no filter option selects them. The Action filter (`order.refunded_automatically`) is a workaround.

### Expected behavior

* The Admin filter offers a "System" choice.

### Actual behavior

* No such choice exists.

### Potential Impact

* Minor friction when reviewing automatic refunds.

### Suggested Action Items

- [ ] `Backend`: add a "System" option (`whereNull('admin_id')`), with a test.

### Screenshots

None: not captured (no browser run).

### References

- Report items: SF-P4-CHKO-173.
- Found in: audit of a97a588, 2026-12-24, by reading the resource.

## Detail

**Issue classification:** UX gap.

**Root cause:** The filter predates nullable `admin_id`.

**Evidence:**

- AdminAuditLogResource.php:61 read. No CSV export of the audit log exists (exports are admins, partners, students, orders), so nothing else reads `admin_id` or `admin->name`; grep of `app/` found only this resource and the model relation.

**Not checked:** Rendering in a browser.

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** Admin filter in `AdminAuditLogResource.php` now offers "System" (`whereNull('admin_id')`) plus the admins; Livewire test added in `AuditLogTest.php`.

**Re-audit 2026-12-24 (1653656):** Closed. AdminAuditLogResource.php:61-67: option key `system` cannot collide with a numeric admin id; empty or null value returns the unfiltered query; `system` gives whereNull(admin_id); other values give where(admin_id). AuditLogTest.php:139 selects System, resets, then selects one admin and asserts both directions. Not run (shared DB, lead ran it). Note: options list only Role::Admin users.
