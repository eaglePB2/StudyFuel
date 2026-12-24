---
issue_id: "SF-P1-CORE-187"
name: "Sweep hardening detailed in 0007"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# 0007 describes the open sweep hardening items instead of one line saying it is in progress.

## Summary

### Description

docs/decisions/0007-late-payment-refund-sweep.md:34 names four open wishlist items (batch fill, test strength, exit codes, lock expiry) and then says hardening is in progress. The brief for this record allows only a one-line mention that hardening is in progress, which line 3 already gives.

### Expected behavior

* Every claim in the record is backed by its cited source, or is marked "Inference:".

### Actual behavior

* 0007:34 repeats QA wishlist detail (SF-P4-CHKO-154..157) that belongs in the QA report and will go stale when those items close.

### Potential Impact

* Readers take an unsupported or wrong statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Cut 0007:34 to the QA verdict (PASS) plus a pointer to the report, or delete it; keep the one-line mention in the status line (0007:3).

## Detail

**Issue classification:** Factual accuracy (decision record).

**Root cause:** 0007:34 repeats QA wishlist detail (SF-P4-CHKO-154..157) that belongs in the QA report and will go stale when those items close.

**Evidence:**

- docs/decisions/0007-late-payment-refund-sweep.md:34 against docs/qa/QA-SF-P4-REFUNDSWEEP/SF-P4-REFUNDSWEEP-00-Report.md section 2.

**Not checked:** None

## History
