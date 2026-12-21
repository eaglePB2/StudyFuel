---
issue_id: "SF-P1-CORE-065"
name: brand_finish.py crashes on second run
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### Running `brand_finish.py` a second time crashes with ZeroDivisionError, undoing the idempotency fixed in SF-P1-CORE-060.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Generator regression (idempotency)
> - **Observation:** After lettering, StudyFuel's ribbons carry a `transform="translate(...)"`. On the next run `one_chevron_shape()` reads StudyFuel as the reference and `ribbons()` finds no path, so the script dies before the "already done" guard for the other brands is reached. The `brand_lettering.py` docstring ("Running it twice is a no-op") only holds for `letter_brand`, not for the script that calls it.
> - **Evidence:** Copied `tools/` and `brand/svg/` to a scratch dir and ran `common_mark_canvas(); one_chevron_shape()` on the lettered files: `tools/brand_finish.py:67  mid = sum(...) / len(found)  ZeroDivisionError: division by zero`. Cause: `PATH` at `tools/brand_finish.py:20` matches only ribbons without `transform=`; `ribbons(ref)` at `:67` is called on the lettered StudyFuel. Not visual, no screenshot.
> - **Root Cause:** `one_chevron_shape()` (`tools/brand_finish.py:~85-95`) has the `"transform=" in svg` guard only inside the per-brand loop, after the reference file is parsed. Lettering (new in this diff) is what puts a transform on StudyFuel.
> - **Impact:** Anyone re-running `brand_finish.py` (e.g. to re-copy files or after a README step) without `brand_trace.py` first gets a traceback. The project rule and README order imply re-runs are safe (see SF-P1-CORE-060, closed on exactly this).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: In `tools/brand_finish.py` skip `one_chevron_shape()` when the reference already has `id="lettering"` (or move the guard before `ribbons(ref)`), and let `letter_all` run before/after cleanly; then run `brand_finish.py` twice and confirm the working-tree hash is unchanged.

> [!check] 2026-12-18 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** `tools/brand_finish.py:88-90` returns early from `one_chevron_shape()` when the StudyFuel reference contains `id="lettering"`. Ran a second `brand_finish.py` with the real font in a scratch copy of tools/, brand/svg/, app/assets/brand and backend/public/brand: no traceback, output "wordmark lines: already done", the three wordmarks "already lettered". All wordmark-line files identical to the worktree's; the five `*-mark.svg` rewritten by `common_mark_canvas` differ only in line endings (CRLF vs LF), same viewBox, not part of this diff.
> - **Sign-off:** 
