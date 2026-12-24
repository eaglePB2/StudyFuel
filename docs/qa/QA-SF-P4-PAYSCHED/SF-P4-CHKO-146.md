---
issue_id: "SF-P4-CHKO-146"
name: "Inert scheduler compose overrides"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# The scheduler override blocks in compose.it.yml and compose.rec.yml are never used, because both runners start only app, queue, db and mailpit.

## Summary

### Description

`tools/integration/run.mjs:87,89` and `tools/demo-footage/record.mjs:59,65` run `up -d` with named services (`app queue db mailpit`), so the new `scheduler` service never starts in those stacks. The `scheduler:` blocks added to `tools/integration/compose.it.yml:32-36` and `tools/demo-footage/compose.rec.yml:28-29` therefore do nothing. `docs/demo/footage.md:20` still says the override covers "app and queue".

### Expected behavior

* Either the runners start `scheduler` with the pinned env, or the dead override blocks are removed.

### Actual behavior

* The override lines are inert and look as if the scheduler were pinned to the fake driver.

## Detail

**Issue classification:** Wishlist, Low. No behaviour harm: without a scheduler those stacks use the lazy expiry check, which is the documented backstop.

**Root cause:** Override files were extended to mirror `queue`, but the runners list services explicitly.

**Evidence:**

- `docker compose -f docker-compose.yml -f tools/integration/compose.it.yml config -q` passes (valid YAML), but `grep -n queue tools/integration/run.mjs tools/demo-footage/record.mjs` shows no `scheduler` in any `up` command.

**Not checked:** Whether running the sweep during footage recording is wanted (it could expire demo orders mid-take).

## History

- 2026-12-23: Closed. Removed the `scheduler` blocks from `tools/integration/compose.it.yml` and `tools/demo-footage/compose.rec.yml`; those stacks use the lazy expiry check (QA-SF-P1-ARCHREFRESH).

**Closed 2026-12-23:** Decision: remove the inert `scheduler` override blocks instead of starting a scheduler in those stacks (recorded as done in ISSUE-paysched-wishlist.md; the decider is not named there). Pull request: none, commit only, 7035c0b. Checked by: QA-SF-P1-ARCHREFRESH (SF-P1-CORE-169): `docker compose -f docker-compose.yml -f <override> config -q` passes for both override files, and no other reference to the removed blocks was found. Not tested: running the it1 or rec1 stack with the blocks gone.

