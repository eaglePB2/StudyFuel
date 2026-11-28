---
issue_id: "QA-SF-P1-07"
name: Tests and repo hygiene
type: Verification
status: Closed
module: "CORE"
---
### Pest suite passes; no secrets or generated files tracked.
> [!check]  Detailed Verification
> - **Test Case:** docker compose exec -T app vendor/bin/pest; git ls-files; git status --ignored.
> - **Result:** 9 passed, 20 assertions, on studyfuel_test. .env, vendor, cache files ignored; composer.lock tracked; .env.example holds only dev values; README commands and URLs match compose.
> - **Conclusion:** Meets requirements 2,3,7,8.
