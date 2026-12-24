---
issue_id: "SF-P1-CORE-166"
name: "QA notes still say Stripe only"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Three QA texts still describe the old "Stripe only" state, now contradicted by CLAUDE.md:20 and :44.

## Summary

### Description

After the PO changed decision 154, SF-P1-CORE-159 (Verified), the issue draft and report section 6 (first re-audit) still carry the old wording.

### Expected behavior

* QA files agree with the current CLAUDE.md and PRODUCT.md.

### Actual behavior

* SF-P1-CORE-159 says "CLAUDE.md:20, :44, :94 now say Stripe"; line 94 no longer names Stripe and :20 names PayPal sandbox too.
* ISSUE-SF-P1-CORE-wishlist.md:17 says CLAUDE.md:20 says "Stripe only".
* Report section 6, first entry, says "CLAUDE.md keeps Stripe only" (superseded by re-audit 2 below it).

### Suggested Action Items

- [x] `Docs`: update the three texts or mark them superseded.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Decision changed after the earlier notes were written.

**Evidence:**

- SF-P1-CORE-159.md line 13; ISSUE-SF-P1-CORE-wishlist.md:17; QA-SF-P1-DOCSWISH-P00-Report.md section 6.

**Not checked:** None

## History

- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). Added a dated correction note to SF-P1-CORE-159, to ISSUE-SF-P1-CORE-wishlist.md:17 and to the first re-audit entry in the DOCSWISH report section 6; the original wording is kept. Current fact: Stripe in use, PayPal sandbox driver kept (CLAUDE.md:20). Fix commit 661b144 (branch claude/low-wishlist-batch-771197); no PO decision is recorded for this item, QA verified the fix in QA-SF-P1-LOWBATCH on 2026-12-24.
