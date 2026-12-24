---
issue_id: "SF-P4-CHKO-175"
name: "Docs still describe old audit and refund"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# Four docs still say every audit entry has an admin, or that a refund failure is the only provider answer.

## Summary

### Description

`docs/admin/af-p3-orders.md:49` (step 4: any non-ok result changes nothing) omits the `alreadyRefunded` branch. `docs/admin/af-p1-notes.md:34` lists only `Audit::record`. `docs/architecture/README.md:79` says each entry "records who did it", and the ERD text in `04a`/`04c` shows `admin_id` without "nullable". `docs/api/checkout-v1.md:107` does not mention the audit entry.

### Expected behavior

* Docs match 0007, stripe.md and the code.

### Actual behavior

* They lag by one decision.

### Potential Impact

* A reader assumes every audit row has an admin.

### Suggested Action Items

- [ ] `Docs`: update the four places; re-run `check-citations`.

### Screenshots

None: docs.

### References

- Report items: SF-P4-CHKO-175.
- Found in: audit of a97a588, 2026-12-24.

## Detail

**Issue classification:** Documentation drift.

**Root cause:** The batch updated ADR 0007 and stripe.md only.

**Evidence:**

- grep of `docs/` for "no audit", "records who did it".

**Not checked:** SVG text of the ERD in a viewer.

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** Updated `docs/admin/af-p3-orders.md` (alreadyRefunded branch), `docs/admin/af-p1-notes.md` (`recordSystem`), `docs/architecture/README.md` and the 04c ERD (`admin_id?`, null = System; src html and svg), `docs/api/checkout-v1.md` (System audit entry). `node tools/docs/check-citations.mjs`: OK, 202 citations.

**Re-audit 2026-12-24 (1653656):** Closed. af-p1-notes.md, af-p3-orders.md step 4, checkout-v1.md, architecture README and the 04c ERD (svg and src html, both `admin_id?` / `FK users · null = System`, no overlap at the text positions) agree with the code. 04a only names the FK column. `node tools/docs/check-citations.mjs` OK.
