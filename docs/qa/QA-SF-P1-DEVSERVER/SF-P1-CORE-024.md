---
issue_id: "SF-P1-CORE-024"
name: Queued code mail works end to end
type: Verification
status: Closed
module: "CORE"
---
### The code mail is queued after commit, delivered by the queue worker and the Pest suite still passes.
> [!check]  Detailed Verification
> - **Test Case:** Diff review (EmailCodeNotification, EmailCodes.php:37, AuthController register transaction); `docker compose up -d --build`; 6 register POSTs with curl; Mailpit search; jobs and failed_jobs counts; `php artisan test`; Authorization redaction in the access log.
> - **Result:** `afterCommit()` is set on the notification, so inside the register `DB::transaction` the job is dispatched only after the commit (no job for a rolled-back account). Forgot-password goes through the same `EmailCodes` path, and no longer delays only existing accounts, which also removes a timing difference. QUEUE_CONNECTION=database in .env.example:37 and the jobs and failed_jobs tables are in migration 0001_01_01_000002, so a fresh clone works after the documented migrate. app healthy, queue running; register 0.486 to 0.551 s; mail present in Mailpit; 0 pending, 0 failed; queue log shows each job DONE in 138 to 267 ms. Pest: 207 passed (726 assertions), 54.5 s. Pest uses `Notification::fake()` and QUEUE_CONNECTION=sync (phpunit.xml:30), so `assertSentTo` still holds for queued notifications, but no test exercises the real queue path or serialization; verified by hand here instead.
> - **Conclusion:** Works as claimed. Failure and restart behaviour is covered by SF-P1-CORE-023.
