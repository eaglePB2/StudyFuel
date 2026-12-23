---
issue_id: "SF-P1-CORE-155"
name: "Footage caption says 28 days for all"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# README.md:14 says the demo-footage data set has about 700 orders and about 40 ratings over 28 days; only the Banyan stall has 28 days, the other four have 21.

## Summary

### Description

README.md:14 says the demo-footage data set has about 700 orders and about 40 ratings over 28 days; only the Banyan stall has 28 days, the other four have 21.

### Expected behavior

* The caption states the day range per stall, or says "21 to 28 days".

### Actual behavior

* The caption reads as 28 days for the whole set.

### Suggested Action Items

- [ ] `Docs`: reword the README caption (docs/demo/footage.md:34 already says 28 days Banyan, 21 days others).

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Wording written before or without checking the neighbouring text.

**Evidence:**

- README.md:14; backend/database/seeders/DemoFootageSeeder.php:100 (`[28, 6, 14] : [21, 3, 8]`); docs/demo/footage.md:34.

**Not checked:** None

## History

- 2026-12-23: Closed. README says 21 to 28 days.

**Re-audit 2026-12-23 (e7ac658):** Closed, confirmed. README.md:14 says 21 to 28 days, matching DemoFootageSeeder.php:100.
