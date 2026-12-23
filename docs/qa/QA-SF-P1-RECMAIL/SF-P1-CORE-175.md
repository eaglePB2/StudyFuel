---
issue_id: "SF-P1-CORE-175"
name: "rec1 mail now reaches Mailpit"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# With `MAIL_URL` removed and the scheme, username and password set to `"null"`, a queued verification mail in rec1 is delivered to the stack's own Mailpit.

**Test case:** rec1 stack (`docker-compose.yml` + `tools/demo-footage/compose.rec.yml`). Before: `POST /api/v1/auth/register` (201) queued `EmailCodeNotification` failed 3 times, `InvalidArgumentException: Unsupported mail transport []` (`MailManager.php:174`), Mailpit total 0. After: `config:show mail.mailers.smtp` shows scheme null and url null; a second register (201) gave Mailpit total 1, subject "Verify your StudyFuel email", no pending jobs, no new failed_jobs row.

**Result:** Confirmed by the task session's Docker run; the diff matches `tools/integration/compose.it.yml:13-19` and `backend/config/mail.php:42-43` (`env('MAIL_URL')` is empty string when set to `""`, so `MailManager::getConfig` parses it). I reviewed the diff and config; I did not rerun Docker.

**Conclusion:** SF-P1-CORE-115 is fixed. The old failed_jobs row stays in the `rec1_pgdata` volume and is harmless: `record.mjs` `base` runs `migrate:fresh`.
