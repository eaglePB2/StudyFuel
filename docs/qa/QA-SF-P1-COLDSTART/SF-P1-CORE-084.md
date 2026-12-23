---
issue_id: "SF-P1-CORE-084"
name: "ADR 0001 stale references"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# ADR 0001 has stale line references and states opcache `validate_timestamps=0` while the ini sets 1.

## Summary

### Description

The decision record points at Dockerfile lines that moved with this diff, and names an opcache value that no longer matches the ini.

### Expected behavior

* docs/decisions/0001-frankenphp-dev-server.md matches backend/Dockerfile and backend/docker/php-dev.ini.

### Actual behavior

* Line 23 says the HEALTHCHECK is at "line 17"; it is now line 20.
* The ADR cites the CMD at "lines 1 and 20" (Dockerfile line 20 before this diff); CMD is now line 23.
* Line 38 says `opcache.validate_timestamps=0`; php-dev.ini:6 sets 1 (changed earlier by SF-P1-CORE-022, not by this diff).
* Nothing records the 300 s start-period or `max_execution_time=300`.

### Potential Impact

* A reader following the ADR lands on the wrong lines. Cosmetic.

### Suggested Action Items

- [ ] `Docs`: fix the line references, mark line 38 as superseded by SF-P1-CORE-022, and add one sentence on the 300 s start-period and the ini limit. backend/README.md:159-162 needs no change.

## Detail

**Issue classification:** Wishlist, Low. Docs only. The line-number part is caused by this diff; the `=0` part is older.

**Root cause:** The ADR hard-codes line numbers and a past ini value.

**Evidence:**

- `grep -n "HEALTHCHECK\|^CMD" backend/Dockerfile` gives 20 and 23; ADR 0001 lines 17-23 and 38 as quoted above.

**Not checked:** Other docs mentioning Dockerfile line numbers beyond a grep of backend/README.md and docs/decisions.

## History

- 2026-12-23: Resolved in QA-SF-P1-READMEDOCS (PASS, see docs/qa/QA-SF-P1-READMEDOCS/QA-SF-P1-READMEDOCS-P00-Report.md).
