---
issue_id: "SF-P1-CORE-145"
name: "Case study lesson on line numbers is stale"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# docs/case-study.md:74 calls SF-P1-CORE-084 "still open" and advises against line numbers, while the same change fixes the ADR with line numbers.

## Summary

### Description

The case study says the ADR cited moved lines and the finding is "still open". This change set rewrites those references (ADR 0001 now cites Dockerfile lines 1, 21 and 24) and is the fix for 084. Once 084 closes, "still open" is wrong. The ADR and backend/README.md also use `file:line` references, the habit the lesson warns about.

### Expected behavior

* The lesson says "was fixed in this change (SF-P1-CORE-084)" or drops the status word, and the ADR cites instruction names rather than line numbers.

### Actual behavior

* A status that will be wrong within days and an ADR that will drift again.

### Suggested Action Items

- [ ] `Docs`: drop "still open" or date it; consider naming the `HEALTHCHECK` and `CMD` instructions in the ADR instead of line numbers.

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-145](SF-P1-CORE-145.md)
- Found in: audit 2026-12-23, by reading the changed docs against the repo.
- Related: None

## Detail

**Issue classification:** Wishlist, Low. Self-contradicting lesson.

**Root cause:** Status typed into a document that changes with the fix.

**Evidence:**

- docs/case-study.md:74; docs/decisions/0001-frankenphp-dev-server.md:21 ("line 1", "line 24").
- docs/qa/QA-SF-P1-COLDSTART/SF-P1-CORE-084.md status: "Open" at audit time.

**Not checked:** None

## History

- 2026-12-23: Closed. Case study says SF-P1-CORE-084 is fixed; ADR 0001 names Dockerfile instructions instead of line numbers.
