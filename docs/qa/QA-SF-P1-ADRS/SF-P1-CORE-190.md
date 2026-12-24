---
issue_id: "SF-P1-CORE-190"
name: "Unsourced alternatives listed as rejected"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# 0004 and 0005 list alternatives as rejected that no source says were considered, without the "Inference:" mark.

## Summary

### Description

docs/decisions/0005-server-side-payments-behind-gateway.md:27 lists "Tests against a real provider" as a rejected alternative; the architecture README only says the fake driver keeps tests free of network calls. docs/decisions/0004-filament-admin-panel.md:26 lists "Admin screens inside the Flutter app" as rejected; no source says it was weighed. Both entries admit missing comparison but still present the option as rejected.

### Expected behavior

* Every claim in the record is backed by its cited source, or is marked "Inference:".

### Actual behavior

* 0004:26 and 0005:27 invent alternatives; the index README line 3 promises that gaps are stated, not filled.

### Potential Impact

* Readers take an unsupported or wrong statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Mark both entries "Inference:" or remove them; keep only alternatives a source names.

## Detail

**Issue classification:** Factual accuracy (decision record).

**Root cause:** 0004:26 and 0005:27 invent alternatives; the index README line 3 promises that gaps are stated, not filled.

**Evidence:**

- docs/architecture/README.md:45 (fake driver sentence) and docs/admin/af-p1-accounts.md:3-17 (no mention of a Flutter admin option).

**Not checked:** None

## History
