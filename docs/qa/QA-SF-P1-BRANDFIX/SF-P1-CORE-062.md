---
issue_id: "SF-P1-CORE-062"
name: Variants tool idempotent, deleted files unreferenced
type: Verification
status: Closed
module: "CORE"
---
### `brand_variants.py` rerun changes nothing, app and backend copies are byte-identical to `brand/svg`, and every deleted file is unreferenced.
> [!check]  Detailed Verification
> - **Test Case:** Ran `python tools/brand_variants.py` and compared `git status --short` before and after; `cmp` of the 8 app assets and the 3 backend files against `brand/svg`; grep (excluding legacy, node_modules, vendor, .git, build, docs/qa) for `adminfuel-wordmark.svg`, `studyfuel-mark-dark`, `*-mark-icon`, `studyfuel-wordmark-icon`; checked line endings.
> - **Result:** Status identical after the run; the report matches the brief (blue 2.28 to 3.21, cyan 1.57 to 3.21, glints kept). All copies identical. No references to the deleted files remain; the only hits are the kept hand-drawn `brand/studyfuel-mark-icon.svg` (exists; source of the launcher PNGs in `app/assets/branding/README.md`) and the `adminfuel-wordmark` title key in `brand_trace.py:40`, which names the two-line wordmark that still exists. `pubspec.yaml` declares `assets/brand/`, so the new files are bundled. Line endings are uniform CRLF in the working tree (`core.autocrlf=true`, `.gitattributes` normalises to LF); `brand_finish.py` has no `shortcut:` comments (ponytail-debt: none).
> - **Conclusion:** Verified.
