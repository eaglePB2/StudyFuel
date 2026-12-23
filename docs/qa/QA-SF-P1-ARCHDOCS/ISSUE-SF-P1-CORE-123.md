CLOSED in re-audit 2026-12-23: do not post this draft.

Title: [SF-P1-CORE-123] Containers diagram labels HTTPS, repo shows HTTP

Medium · CORE

### Description

Two arrows in `02-containers.svg` (app to API, admin browser to API) say "HTTPS". The repo serves plain HTTP (Dockerfile, `app_config.dart`, diagram 09) and documents no production deployment.

### Expected behavior

* The labels say HTTP, or a note says TLS is a deployment matter outside the repo; 02 and 09 agree.

### Actual behavior

* "HTTPS" with no source; 02 and 09 disagree.

### Potential Impact

* The diagram asserts a transport guarantee the code does not show.

### Suggested Action Items

- [ ] `Docs`: relabel both arrows or add the footer note.

### Screenshots

None. Label text only (`src/02-containers.html` lines 50-51).

### References

- Report item: [SF-P1-CORE-123](SF-P1-CORE-123.md)
- Found in: audit of 2026-12-23, by comparing diagram text with config.
