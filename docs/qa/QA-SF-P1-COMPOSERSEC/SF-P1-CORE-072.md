---
issue_id: "SF-P1-CORE-072"
name: Lock diff limited to stated packages
type: Verification
status: Closed
module: "CORE"
---
### backend/composer.lock changes only the 29 stated packages, all within their current majors.
> [!check]  Detailed Verification
> - **Test Case:** Python compare of git show HEAD:backend/composer.lock against the working file: package set, versions, group (packages vs packages-dev) and top-level keys.
> - **Result:** Added: none. Removed: none. Group moves: none. Major bumps: none. Changed: laravel/framework v13.45.0 to v13.48.0, guzzlehttp/guzzle 8.6.2 to 8.8.1, guzzlehttp/psr7 3.6.0 to 3.7.0, nesbot/carbon 3.15.2 to 3.16.0, monolog 3.13.0 to 3.14.0, commonmark 2.10.11 to 2.10.14, prompts 0.3.28 to 0.3.29, webmozart/assert 2.5.1 to 2.6.0, nette/php-generator 4.2.4 to 4.2.5, 4 symfony polyfills to 1.44.1, and 15 symfony components 8.2.0 to 8.2.1 or 8.2.2. No other file is in git diff HEAD.
> - **Conclusion:** Verified.
