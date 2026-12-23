---
issue_id: "SF-P1-CORE-144"
name: "Screenshot data is footage seed, not demo seed"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# README.md:14 says the screenshots show data from "the seeded demo accounts", but they show the demo-footage world.

## Summary

### Description

The images show Banyan Bites, 5.0 (3) ratings, 229 admin orders and 6 refunds. That data comes from `DemoFootageSeeder` (accounts `@footage.example`, 28 days of orders), not from `php artisan migrate --seed` (BrowseDemoSeeder: no ratings, no orders). README.md:62-64 tells readers to seed and use the backend README accounts, which show an empty shop history.

### Expected behavior

* The caption says the pictures come from the demo-footage seed and how to reproduce them (docs/demo/footage.md).

### Actual behavior

* A reader who follows the README sees different data from the screenshots.

### Suggested Action Items

- [ ] `Docs`: reword README.md:14 and link docs/demo/footage.md.

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-144](SF-P1-CORE-144.md)
- Found in: audit 2026-12-23, by reading the changed docs against the repo.
- Related: None

## Detail

**Issue classification:** Wishlist, Low. Caption is vague, no secret or personal data shown.

**Root cause:** Screenshots were captured on the footage stack.

**Evidence:**

- `docs/demo/footage.md:34` describes DemoFootageSeeder (five stalls, Banyan Bites, about 700 orders, about 40 ratings).
- `backend/database/seeders/DatabaseSeeder.php:40` calls only BrowseDemoSeeder; its header says "no ratings".
- The three PNGs were opened: see the verified item SF-P1-CORE-152.

**Not checked:** None

## History

- 2026-12-23: Closed. README screenshot caption now names the DemoFootageSeeder data set and links docs/demo/footage.md.
