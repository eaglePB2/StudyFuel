---
issue_id: "SF-P4-CHKO-150"
name: "Single expiry rule, paid orders never expired"
type: "Verification"
status: "Closed"

module: "CHKO"
github_issue: "None"
---
# Order::scopeExpirable is the one query used by orders:expire and the checkout bulk update.

**Test case:** Order.php scopeExpirable = pending_payment AND uncaptured AND expires_at <= now(). ExpireOrders.php:16 and OrderController.php:67 both call it; no duplicated where clause remains (the checkout call is scoped by user_id). Command is a single UPDATE.

**Result:** ExpireOrdersCommandTest: due order expired; future, charged (capture_id) and paid orders untouched; output 'Expired 1 order(s).'. Existing checkout/expiry tests pass in the 18-test targeted run.

**Conclusion:** Correct. A capture in flight at provider but without capture_id saved is the existing lazy-path race and is not made worse in kind.
