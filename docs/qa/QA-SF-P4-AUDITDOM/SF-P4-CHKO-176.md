---
issue_id: "SF-P4-CHKO-176"
name: "System audit entry once per refund"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# Automatic refunds write exactly one System audit entry, inside the transaction, and none for NothingToRefund or Refused.

**Test case:** Read OrderCapture.php:143-171 and Audit.php:30-52; read SweepLatePaymentsTest.php:262-300.

**Result:** auditAutomaticRefund is called only in the two success branches of refundIfPaid, inside DB::transaction. NothingToRefund, an already-Refunded payment, and a refused refund return before it, so a second run adds nothing. Webhook, capture and sweep all call refundIfPaid (grep). Secrets are stripped in write(); the changes hold the order code, amount and status only, no personal data. admin_id nullable keeps the users FK and the update/delete lock on the model. No other code reads admin_id or admin->name (no audit CSV export exists). Tests read, not run by QA (the lead's suite: 1570 passed).

**Conclusion:** Behaves as designed. Findings: SF-P4-CHKO-173, 174.
