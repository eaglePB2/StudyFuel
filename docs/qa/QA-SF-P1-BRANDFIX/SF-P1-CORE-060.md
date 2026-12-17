---
issue_id: "SF-P1-CORE-060"
name: brand_finish.py cannot be re-run
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### `tools/brand_finish.py` crashes with `ZeroDivisionError` when run a second time, and the PartnerFuel `-on-dark` assets are byte copies bundled twice.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Tooling robustness
> - **Observation:** I ran the script on a scratch copy of the current files: it fails at `brand_finish.py:61` (`len(found)` is 0). After the first run the non-reference brands' ribbons are `<path transform=... fill-rule=...>`, which `PATH` (`:30`) no longer matches. The crash happens before `copies()` (`:117`), so even a plain re-copy is blocked. The README documents the order trace, finish, variants, so it works as documented, but any re-run of finish without re-tracing fails. Also `partnerfuel-mark-on-dark.svg` and `partnerfuel-wordmark-line-on-dark.svg` are identical to their base files (5.8 KB and 16 KB each, bundled in `app/assets/brand/` twice); the README says so.
> - **Root Cause:** The transform step rewrites the input files in place and the matcher assumes untransformed input.
> - **Impact:** Low: a trap for the next person who tweaks the copy step.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Either skip a brand whose ribbons already carry the reference paths (exit with a clear message), or split `copies()` into its own command. Optional: let `SfBrandLogo` fall back to the base file when no `-on-dark` exists.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `tools/brand_finish.py:90` skips finished wordmark lines. I ran it twice: prints "already done", no crash, no file change.
> - **Sign-off:** 
