---
issue_id: "SF-P1-CORE-095"
name: "Doc says queue checked before reset"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# docs/demo/footage.md says both containers are checked before anything is reset, but the queue is checked after the base reset.

## Summary

### Description

`docs/demo/footage.md` (section "The fake payment driver is enforced") says the preflight asks the app and the queue "before anything is reset or recorded". In `tools/demo-footage/record.mjs` the queue check (`requireFakeDriver('queue', 30)`) runs right after `artisan('studyfuel:demo-footage', 'base')`, because the queue crash-loops until the migration creates `jobs`. The abort message also says "Nothing was recorded", which is true, but the database has already been wiped and seeded.

### Expected behavior

* The doc states the real order: app before the reset, queue right after it, both before any shot.

### Actual behavior

* The doc says both come before the reset.

### Suggested Action Items

- [ ] `Decision`: reword the doc sentence (the code comment at record.mjs already explains it).

## Detail

**Issue classification:** Wishlist, Low. Doc accuracy only; no unsafe action happens (the reset touches only the rec1 stack).

**Root cause:** doc written before the queue check was moved after `base`.

**Evidence:** `docs/demo/footage.md` lines under "Preflight"; `tools/demo-footage/record.mjs` lines around `await requireFakeDriver('queue', 30)`. None as a screenshot.

**Not checked:** a run where the queue has the wrong driver (not starting stacks).

## History


**Re-audit 2026-12-22 (uncommitted, branch claude/footage-fake-driver-7837f3):** Closed. `docs/demo/footage.md:21` now says the app is checked before the database reset and the queue right after the `base` reset, still before any shot.

**Closed 2026-12-22:** Doc reworded by the builder. Pull request: None yet (uncommitted). Checked by: reading the diff against record.mjs. Not tested: None
