---
issue_id: "SF-P1-CORE-113"
name: "Runner arguments and exit codes"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# `run.mjs` ignores unknown flags, drops its summary when the clock guard fires mid-run, and uses exit 1 for both a failed test and an infrastructure error.

## Summary

### Description

`run.mjs:25-30` keeps only `--runs` and `--no-up`; `--runs=2` or `--run 2` is ignored and the suite runs once. `requireDaytime()` (`run.mjs:37-43`, called per file at `:104`) calls `process.exit(3)` after some files ran, so the PASS/FAIL table (`:123-126`) is never printed. A thrown error (`run()` at `:46-49`) exits with Node's default 1, the same code as "a file failed" (`:128`). With `--no-up` and a stopped stack the preflight reports `unknown (exit 1)` and advises `down -v` (`:68-71`), which is misleading.

### Expected behavior

* An unknown flag aborts with a usage line; a mid-run abort still prints the results so far; infrastructure errors have their own exit code; the `--no-up` stopped-stack case says the stack is not running.

### Actual behavior

* Typos run a different suite silently; results of a partial run are lost; exit 1 is ambiguous.

### Potential Impact

* A CI wrapper or the PO cannot tell "tests failed" from "stack broke", and can think `--runs=2` ran twice.

### Suggested Action Items

- [ ] `Tooling`: reject unknown `--` flags and accept `--runs=N`.
- [ ] `Tooling`: print the table in a `finally`, and map thrown errors to exit 4 (documented in README next to 2 and 3).
- [ ] `Tooling`: when `docker inspect` shows the container missing, say so.

## Detail

**Issue classification:** Wishlist, Low. The main paths (default, `--runs 2`, named files) work.

**Root cause:** Hand-rolled argument parsing without validation; `process.exit` inside a helper.

**Evidence:**

- Code read at `run.mjs:23-30,37-43,46-49,60-72,104,123-129`; `node --check` passes. Argument cases not executed (brief forbids starting the stack).

**Not checked:** Behaviour on Linux/macOS (default paths are Windows; env overrides are documented).

## History

None yet.
