---
issue_id: "SF-P4-CHKO-163"
name: "Exit 1 reported as exception every run"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# A permanently refused refund makes the scheduler report an exception every 5 minutes for up to 3 days.

## Summary

### Description

The sweep now exits 1 whenever any order is refused or errors (SweepLatePayments.php:72). `schedule:run` turns a non-zero exit into an exception and passes it to the exception handler (vendor ScheduleRunCommand.php:210-220), so every run logs or reports an error. The code comment (SweepLatePayments.php:70-71) and docs/payments/stripe.md say only that the scheduler carries on.

### Expected behavior

* A refusal that will never clear (for example a disputed charge) is alerted once, or the noise is documented.
* The comment and docs state that each failing run is reported as an exception.

### Actual behavior

* A stuck order stays in the set until it leaves the 3-day window, so every run exits 1 and reports `Scheduled command [...] failed with exit code [1]`: up to 864 reports per order.
* The comment and docs omit the report.

### Potential Impact

* Real failures can be buried in a repeating alert, and a monitor on `ScheduledTaskFailed` will page every 5 minutes.

### Suggested Action Items

- [ ] `Backend`: Decide with the PO whether a repeat of the same refusal should exit 1 again, or only a new one (for example log the refusal once, exit 1 only for thrown errors or a first refusal).
- [ ] `Docs`: Add the exception report to the sweep paragraph in docs/payments/stripe.md and fix the comment.

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Observability noise.

**Root cause:** Exit code is stateless: it cannot tell a new refusal from the same one retried.

**Evidence:**

* vendor/laravel/framework/src/Illuminate/Console/Scheduling/ScheduleRunCommand.php:210-220 (main checkout copy, Laravel 13.48.0): `throw new Exception(...)` then `$this->handler->report($e)`.
* SweepLatePayments.php:56,72 count `Refused` and return FAILURE on any error.

**Not checked:** No run with a real handler or monitor; read from vendor code.

## History

- 2026-12-24: Closed as accepted. PO decision: keep the alert every 5 minutes (current behaviour). No code change.
