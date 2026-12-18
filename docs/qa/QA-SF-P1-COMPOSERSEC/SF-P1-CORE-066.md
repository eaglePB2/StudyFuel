---
issue_id: "SF-P1-CORE-066"
name: Lock consistent with composer.json
type: Verification
status: Closed
module: "CORE"
---
### composer.json is untouched and the lock content-hash still matches it.
> [!check]  Detailed Verification
> - **Test Case:** Compared content-hash old vs new (dd218596bebc19097080a3c22b2f2ffd both); ran composer validate --no-check-publish in project sfsec (APP_PORT=8010 stack only).
> - **Result:** Output: ./composer.json is valid. Hash unchanged. Installed vendor/composer/installed.json shows laravel/framework v13.48.0, guzzle 8.8.1, http-foundation v8.2.2, i.e. the lock was installed and the suite ran against it.
> - **Conclusion:** Verified.
