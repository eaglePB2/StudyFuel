Title: [SF-P1-CORE] Composer one-shot wishlist: stale vendor, opaque error without deps

Low · CORE

### Description

Open follow-ups from the one-shot composer service audit (commit 29b2356).

### Expected behavior

* A pull that changes `composer.lock` is applied on the next `up -d`, or the README gives the command.
* `app` started without `composer` prints a clear message.

### Actual behavior

* The `vendor/autoload.php` guard skips install on any existing vendor.
* `--no-deps app` on a fresh clone ends in a PHP fatal error.

### Suggested Action Items

- [ ] SF-P1-CORE-107: decide always-install or document the manual command.
- [ ] SF-P1-CORE-108: add a missing-vendor check to the entrypoint, or accept.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-107](SF-P1-CORE-107.md), [SF-P1-CORE-108](SF-P1-CORE-108.md)
- Found in: audit of 2026-12-22, by reading the diff and `docker compose config`.
- Related: SF-P1-CORE-083
