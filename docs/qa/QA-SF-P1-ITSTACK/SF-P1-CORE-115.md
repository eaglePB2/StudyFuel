---
issue_id: "SF-P1-CORE-115"
name: "rec1 mail broken by MAIL_URL empty"
type: "Wishlist"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# `tools/demo-footage/compose.rec.yml:19` sets `MAIL_URL: ""`, which makes Laravel resolve the mail transport to an empty name, so no mail is sent in the `rec1` footage stack.

## Summary

### Description

`backend/config/mail.php:43` reads `env('MAIL_URL')`; an empty string reaches `MailManager::getConfig` (`vendor/laravel/framework/src/Illuminate/Mail/MailManager.php:512`), where `isset("")` is true, so the URL parser runs and the transport becomes empty. The new it1 override deliberately omits `MAIL_URL` for this reason (`compose.it.yml:17`). `compose.rec.yml:15-19` also sets `MAIL_USERNAME/PASSWORD/SCHEME` to `""` instead of `"null"`.

### Expected behavior

* The rec1 override mails the stack's own Mailpit, like it1.

### Actual behavior

* Queued mail in rec1 fails with "Unsupported mail transport []" (code reading; not run).

### Potential Impact

* Footage shots that need a verification or reset code (`record.mjs` reads Mailpit :8129) cannot get one.

### Suggested Action Items

- [ ] `Backend`: delete the `MAIL_URL` line from `tools/demo-footage/compose.rec.yml` and use `"null"` for the scheme, username, password as `compose.it.yml:13-16` does; run `DemoFootageTest` and one rec1 shot that needs a code.

## Detail

**Issue classification:** Wishlist, Medium. Outside this diff (accepted by the brief); confirmed by code reading, not by running rec1.

**Root cause:** An empty-string env value is not the same as unset in Laravel's `isset` check.

**Evidence:**

- Code read at the paths above. The it1 comment (`compose.it.yml:17`) records the observed error.

**Not checked:** Did not start rec1 (brief forbids touching it) and did not check which footage shots need mail.

## History

**Re-audit 2026-12-24 (uncommitted, branch claude/rec-mail-url-fix-461f21):** Closed. `tools/demo-footage/compose.rec.yml:16-19` drops `MAIL_URL` and sets scheme, username and password to `"null"`; the failure reproduced before and mail reached Mailpit after in the rec1 run. See [QA-SF-P1-RECMAIL](../QA-SF-P1-RECMAIL/QA-SF-P1-RECMAIL-P00-Report.md). Not tested: a full `record.mjs` run.
