Title: [SF-P1-CORE-174] Document how to run DemoFootageTest in rec1

Low · CORE

### Description

`DemoFootageTest` fails one test in the rec1 container because the override pins `APP_ENV=local`; the doc does not say how to run it.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P1-CORE-174](SF-P1-CORE-174.md) | Plain run: 1 failed, pin test skipped; needs `-e APP_ENV=testing` and the compose files beside `backend/` | Low |

### Expected behavior

* `docs/demo/footage.md` gives the run command and its two conditions.

### Actual behavior

* No run command; a plain run in rec1 fails.

### Suggested Action Items

- [x] `Docs` (closed in 661b144): add the run line under `docs/demo/footage.md:38` (SF-P1-CORE-174).

### Screenshots

None; not visual.

### References

- Report items: SF-P1-CORE-174
- Found in: audit 2026-12-24, branch claude/rec-mail-url-fix-461f21
