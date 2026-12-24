---
issue_id: "SF-P4-CHKO-178"
name: "FakeGateway test hook unreachable"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# FakeGateway::$alreadyRefunded cannot be set in production.

**Test case:** grep of app/ routes/ config/ for alreadyRefunded and failRefunds.

**Result:** A static bool written only from tests. The fake driver is refused outside local and testing (docs/architecture/README.md:285), and no HTTP input sets it. Tests reset it in beforeEach and afterEach (OrdersScreenTest.php:24,29).

**Conclusion:** Not reachable.
