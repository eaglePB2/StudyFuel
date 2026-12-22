---
issue_id: "SF-P1-CORE-097"
name: "Mail pin leaves other MAIL vars"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# compose.rec.yml pins MAIL_MAILER, host and port, but not MAIL_USERNAME, MAIL_PASSWORD, MAIL_SCHEME or MAIL_URL.

## Summary

### Description

The override comment and `docs/demo/footage.md` say mail is "pinned to the stack's own Mailpit". Host and port are pinned, so mail cannot leave the stack. A developer `backend/.env` with real SMTP credentials still has `MAIL_USERNAME`/`MAIL_PASSWORD` read (sent only to Mailpit, but they are used), and `MAIL_SCHEME=smtps` or `MAIL_URL` would break or redirect delivery.

### Expected behavior

* Pin the remaining mail variables (empty or `null`, as `.env.example` has them) or say "host and port" in the doc.

### Actual behavior

* Partial pin.

### Suggested Action Items

- [ ] `Decision`: add `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_SCHEME`, `MAIL_URL` to `x-rec-env`, or reword.

## Detail

**Issue classification:** Wishlist, Low. No leak path to a real server because host is pinned.

**Root cause:** `tools/demo-footage/compose.rec.yml:15-17` pins three of seven mail vars. `backend/.env.example:49-54` lists the rest.

**Evidence:** file read. None as a screenshot.

**Not checked:** a stack with a real-SMTP `.env`.

## History


**Re-audit 2026-12-22 (uncommitted, branch claude/footage-fake-driver-7837f3):** Closed. `tools/demo-footage/compose.rec.yml:15-18` now pins MAIL_USERNAME, MAIL_PASSWORD, MAIL_SCHEME and MAIL_URL to empty, next to mailer, host and port.

**Closed 2026-12-22:** Pinned by the builder. Pull request: None yet (uncommitted). Checked by: reading compose.rec.yml; the Pest text check lists the payment pins only. Not tested: a stack with a real-SMTP `.env`
