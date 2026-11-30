---
issue_id: "SF-P1-CORE-014"
name: Register submit never reaches verify screen
type: Bug
status: Closed
severity: High
module: "CORE"
---
### In 2 of 6 integration runs the app stayed on the register form for 15 s after "Create account" and never showed "Check your email"; the cause is not established.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Intermittent end-to-end failure at the register step; app vs server undetermined (not adb/install/emulator: all 6 builds, installs (about 3.5 s) and launches succeeded).
> - **Observation:** Auth run 2 failed at auth_flow_test.dart:38 and browse run 2 failed in `registerFreshStudent` (helpers.dart:156, called from browse_flow_test.dart:43), both with "Not found within 0:00:15 ... Check your email" and the register form still on screen with no error text (so no "Something went wrong" banner, the symptom this change targets). Database check after the batch: in auth run 2 the user `it1796025420390@student.example.edu` exists unverified (created 07:57:17), so the server handled the POST but the app did not move on within 15 s. In browse run 2 NO user was created, so the tap did not submit or the POST never arrived. Auth 1, browse 1 and browse 3 passed through the same step.
> - **Evidence:** ![[evidence/it-auth_2.log.txt]] ![[evidence/it-browse_2.log.txt]] ![[evidence/it-summary.txt]]. Host-side timing, idle server: 6 sequential register POSTs took 2.1 to 4.1 s each; password/forgot 1.1 to 2.3 s; login 0.14 s; /up 0.14 to 0.65 s. FrankenPHP writes no access log, so the request timeline cannot be rebuilt.
> - **Root Cause:** Undetermined. Candidates: (a) the register path is slow (2 to 4 s idle: sync SMTP to Mailpit, bcrypt rounds 12 or bind-mount cost) and occasionally exceeds 15 s with the known opcache spikes; (b) a response lost or delayed between emulator and server and not surfaced as an error by Dio; (c) the tap on "Create account" missed (browse run 2 only).
> - **Impact:** The goal of the change, reliable emulator-to-server responses, is not demonstrated: only 3 of 6 runs passed on a cold-booted, lightly loaded emulator. The previous batch also had one unexplained register timeout, the same symptom.
> - **Action Items:**
>   - [ ] `Backend`: Enable the FrankenPHP access log in dev (`php-server --access-log`) so each request's status and duration are visible; find out why register takes 2 to 4 s idle and fix or record it.
>   - [ ] `Frontend`: Re-run with Dio request/response logging in the test build to show whether the POST left the app and whether a response arrived; make `registerFreshStudent` report the on-screen error or HTTP status on failure. Then repeat 3+3 runs and require all 6 to pass.

> [!check] 2026-11-30 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Root cause was the synchronous code mail. backend/app/Notifications/EmailCodeNotification.php:12-22 is now `ShouldQueue` with `afterCommit()`; docker-compose.yml `queue` service runs `queue:work`; backend/docker/php-dev.ini disables timestamp validation; Dockerfile:20 adds `--access-log`. Verified: register 201 in 0.49 to 0.55 s over 6 requests (was 2.1 to 4.1 s); the worker delivered the mail to Mailpit (message found for the last test address, jobs table 0 pending, failed_jobs 0); access log works and `Authorization` is redacted. 6 of 6 emulator runs passed. Side effects are logged as SF-P1-CORE-022 and -023.
> - **Sign-off:** 
