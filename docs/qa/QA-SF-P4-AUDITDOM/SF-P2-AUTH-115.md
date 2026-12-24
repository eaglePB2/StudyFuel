---
issue_id: "SF-P2-AUTH-115"
name: "Domain matching relies on config hygiene"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "AUTH"
github_issue: "None"
---
# `universityEmail` trusts that every configured entry is a clean, non-empty, dot-free-prefix domain.

## Summary

### Description

`RegisterRequest.php:44-47` matches `$domain === $a || str_ends_with($domain, '.'.$a)`. The config loader (`config/studyfuel.php:11-14`) lowercases, trims and drops blank entries, so an empty entry cannot reach it in production. The request itself has no guard: a test or an app config that injects `''` would make every domain ending in `.` match, and an entry written `.utm.my` or `*.utm.my` silently never matches. A public-suffix style entry (`edu.my`) would now admit all of its subdomains, where before it admitted none of them.

### Expected behavior

* The matcher ignores empty entries and the loader rejects or strips a leading dot or `*.`.

### Actual behavior

* Neither is handled; both fail closed (leading dot) or are unreachable (empty).

### Potential Impact

* Operator error only. No bypass found.

### Suggested Action Items

- [ ] `Backend`: skip empty `$a` in the closure; strip a leading `*.`/`.` in config; test trailing dot and uppercase in the matcher.

### Screenshots

None: backend only.

### References

- Report items: SF-P2-AUTH-115 (see SF-P2-AUTH-117 for the bypass cases checked).
- Found in: audit of a97a588, 2026-12-24, by reading.

## Detail

**Issue classification:** Defence in depth.

**Root cause:** Validation logic depends on the loader's normalisation.

**Evidence:**

- RegisterRequest.php:44-47, config/studyfuel.php:11-14. Tests (RegisterTest.php) cover exact, subdomain, deep subdomain, uppercase, `evilutm.my`, `utm.my.evil.com`, `graduate.utm.com`, parent domain; not trailing dot or whitespace (both fail closed by reading).

**Not checked:** Not run (no database).

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** `RegisterRequest::universityEmail` ignores empty entries and a trailing dot on the email domain; `config/studyfuel.php` strips leading `*.`/`.` and trailing `.` and drops dot-only entries. Tests added in `RegisterTest.php` and `ConfigTest.php`.

**Re-audit 2026-12-24 (1653656):** Closed. config/studyfuel.php:11 trims `.` and `*` from both ends after lowercasing, then array_filter drops empties: `*`, `..`, `.` give nothing, `a*b` stays literal (no match). RegisterRequest.php:42-46 rtrims dots from the email domain and skips empty entries; an empty list still rejects all (existing test). `x@utm.my.` now matches utm.my, which is correct (the email rule bails first anyway). ConfigTest.php:30 and RegisterTest.php:83-102 call the rule closure directly (sound, the email rule would otherwise mask it). Gap logged as SF-P2-AUTH-118.
