Title: [SF-P1-CORE] Integration stack it1 wishlist: stale code docs, runner flags, helper, rec1 mail, pin test

Medium · CORE

### Description

Open follow-ups from the audit of the it1 integration stack (branch `claude/integration-suite-green-deb4e6`, 2 commits).

### Expected behavior

* The README says a backend change needs a restart of `app` and `queue` (or the runner does it).
* The runner rejects unknown flags, prints results on every exit and uses a separate code for infrastructure errors.
* `pumpUntilHittable` documents which match it returns.
* `rec1` mail works (no `MAIL_URL: ""`).
* A test pins `compose.it.yml`.

### Actual behavior

* The restart is mentioned only in a comment in `zz-it.ini`.
* Typos in flags are ignored; a mid-run clock abort drops the table; exit 1 means both failure kinds.
* The helper returns the last hit-testable match.
* `compose.rec.yml:19` breaks mail in `rec1` (code reading).
* Only the runtime preflight guards the fake driver.

### Suggested Action Items

- [ ] SF-P1-CORE-112: document or automate the restart.
- [ ] SF-P1-CORE-113: argument validation, summary on abort, exit codes.
- [ ] SF-P1-CORE-114: document or restore the old target rule.
- [ ] SF-P1-CORE-115: remove `MAIL_URL` from `compose.rec.yml`; re-run `DemoFootageTest`.
- [ ] SF-P1-CORE-116: add a Pest test for `compose.it.yml`.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-112](SF-P1-CORE-112.md), [SF-P1-CORE-113](SF-P1-CORE-113.md), [SF-P1-CORE-114](SF-P1-CORE-114.md), [SF-P1-CORE-115](SF-P1-CORE-115.md), [SF-P1-CORE-116](SF-P1-CORE-116.md)
- Found in: audit of 2026-12-23, by reading the diff and `docker compose config`.
- Related: SF-P1-CORE-096 to 098 (rec1 override)
