---
issue_id: "SF-P1-CORE-096"
name: "Compose-file test skips where tests run"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The new compose.rec.yml test only runs when tools/ is copied next to backend/, which the normal test container does not do.

## Summary

### Description

`DemoFootageTest.php` ("pins the fake payment driver ...") skips unless `../tools/demo-footage/compose.rec.yml` exists. The container mounts only `backend/` and the host has no PHP, so in practice it always skips. The skip line carries a `shortcut:` comment claiming "CI/host runs cover it"; no such run exists. The check is text matching (no YAML parser), so it would not catch a wrong YAML structure. The preflight in `record.mjs` is the real guard.

### Expected behavior

* The test runs somewhere regularly, or the claim is dropped.

### Actual behavior

* Always skipped in the documented environment.

### Suggested Action Items

- [ ] `Decision`: drop the test, move it to a Node check beside record.mjs, or mount `tools/` read-only in the test run.
- [ ] Fix or remove the "CI/host runs cover it" comment.

## Detail

**Issue classification:** Wishlist, Low. Missing effective test plus a `shortcut:` debt entry (ponytail-debt).

**Root cause:** Pest runs inside a container that sees only `backend/`.

**Evidence:** DemoFootageTest.php, last test, `markTestSkipped(...)`. The caller reports it skips in the compose project. None as a screenshot.

**Not checked:** a run with tools/ copied in (PHP unavailable here, no stacks allowed).

## History


**Re-audit 2026-12-22 (uncommitted, branch claude/footage-fake-driver-7837f3):** Still open. The false "CI/host runs cover it" claim is gone: the skip message and `shortcut:` comment at `backend/tests/Feature/Demo/DemoFootageTest.php:~210` now say it is skipped in the stock container and must be run by hand. The test still always skips in the documented environment, so the missing-test point stands.
