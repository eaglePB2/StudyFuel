---
issue_id: "SF-P1-CORE-112"
name: "it1 stale backend code trap"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# `opcache.validate_timestamps=0` in the it1 containers means a backend edit is invisible until `app` and `queue` restart, and the README does not say so.

## Summary

### Description

`tools/integration/zz-it.ini:4-5` turns off opcache timestamp checks for speed. The only mention of the restart is a comment inside that ini file (`zz-it.ini:3`). `app/README.md:113-136` tells the reader to run the runner and says the stack is left running, but not that a backend fix needs a restart.

### Expected behavior

* A developer who fixes backend code and reruns `run.mjs` (or `--no-up`) tests the new code, or the README warns that a restart is needed.

### Actual behavior

* The rerun silently exercises the old PHP; a fixed backend bug still fails the test, or a broken edit still passes.

### Potential Impact

* A developer can chase a ghost failure or trust a pass that ran old code.

### Suggested Action Items

- [ ] `Docs`: add one line to `app/README.md` ("Backend changes need `docker compose -p it1 restart app queue`").
- [ ] `Decision`: or have the runner restart `app`/`queue` when `backend/` is newer than the container start.

## Detail

**Issue classification:** Wishlist, Low. Documented only in a code comment.

**Root cause:** opcache is told never to re-stat files; the bind mount `./backend` is live, so edits land on disk but not in memory.

**Evidence:**

- Read `tools/integration/zz-it.ini:1-6`, `compose.it.yml:25-31`, `app/README.md:113-136`. Not run.

**Not checked:** Whether the FrankenPHP image honours the ini on `php artisan serve` workers (the 22/22 runs show the ini loads, but I did not measure the restart effect).

## History

None yet.
