---
issue_id: "SF-P1-CORE-088"
name: "Composer timeout env scoped"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# COMPOSER_PROCESS_TIMEOUT applies to the composer call only and the script parses.

**Test case:** `sh -n backend/docker/entrypoint.sh`; read lines 6-7.

**Result:** Syntax OK. The `VAR=x cmd` prefix sets the variable for the `composer install` process only, still guarded by `[ -f vendor/autoload.php ] ||`, so a warm vendor/ skips it. `set -e` still stops the container if composer fails.

**Conclusion:** Verified.
