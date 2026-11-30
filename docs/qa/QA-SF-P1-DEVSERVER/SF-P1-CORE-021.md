---
issue_id: "SF-P1-CORE-021"
name: README and compose are consistent
type: Verification
status: Closed
module: "CORE"
---
### README and docker-compose.yml match the new server and no stale references remain in the diff.
> [!check]  Detailed Verification
> - **Test Case:** Diff read; grep for artisan serve, PHP_CLI_SERVER_WORKERS, built-in server wording.
> - **Result:** backend/README.md:143-146 describes FrankenPHP, plain HTTP, not Octane, not production; compose no longer sets the worker variable. Remaining mentions are only in .claude/worktrees copies, outside this diff. Known, not logged as a defect: opcache.revalidate_freq=2 with validate_timestamps On (confirmed) causes the ~1.8 s spikes on the Windows bind mount; for the decision log.
> - **Conclusion:** Docs are accurate for the change.
