---
issue_id: "SF-P1-CORE-027"
name: Control-char check split three ways
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### NoControlCharacters is the new rule, but two older copies remain and the rule lets C1 controls, U+2028/2029 and bidi marks through.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Duplication and hardening
> - **Observation:** Partner FoodIndexRequest.php:14 keeps an inline `preg_match('/[\x00-\x1F\x7F]/')` plus its UTF-8 check in qRules(); RatingController.php:31 keeps `not_regex:/\x00/`; the new rule is the third. Probe: U+0085, U+2028, U+202E (right-to-left override), U+200B and U+FEFF inside a name pass the rule. PostgreSQL stores them fine, so this is not a 500, only text that renders oddly (a right-to-left override in a stall or food name).
> - **Root Cause:** The rule was added beside the old checks instead of replacing them.
> - **Impact:** Low: crafted or pasted text can reorder or hide characters in a shop or food name shown to students.
> - **Action Items:**
>   - [ ] `Backend`: Make Partner qRules() use `new NoControlCharacters` (and fold the UTF-8 check in, see SF-P1-CORE-026). Decide whether the rule should also refuse U+0080-009F, U+2028/2029 and bidi controls (U+202A-202E, U+2066-2069) for names.
>   - [ ] `Frontend`: None
