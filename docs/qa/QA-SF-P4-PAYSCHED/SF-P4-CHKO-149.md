---
issue_id: "SF-P4-CHKO-149"
name: "PaymentStatus::Failed removed, order failed kept"
type: "Verification"
status: "Closed"

module: "CHKO"
github_issue: "None"
---
# payments_status_check is narrowed without losing the order-level failed status.

**Test case:** 2026_12_16_100100: up() refuses if any payment row is failed, else rebuilds the CHECK as created, captured, refunded; down() restores the four values. OrderStatus::Failed untouched (OrderStatus.php:12).

**Result:** OrderSchemaTest rejects payments.status 'failed'; PaymentMigrationsTest refuses while a failed row exists. grep over backend/ and docs/ (excluding docs/architecture and docs/qa) finds no remaining payment-failed reference; the order-level failed mentions are correct.

**Conclusion:** Correct and fail-loud. Note docs/architecture was out of scope.
