Title: [SF-P1-CORE] Architecture pack wishlist: citation upkeep, unsourced claims

Low · CORE

### Description

Open follow-ups from the fact-check of `docs/architecture/`.

### Expected behavior

* Citations name a method, or a script checks that each `path:line` is in range.
* The diploma-version sentence names a source, or is dropped; `CLAUDE.md` payment text matches the three drivers (PO decides).

### Actual behavior

* About 70 plain line numbers with no check.
* The diploma sentence rests on gitignored `.doc` files; `CLAUDE.md` still says PayPal sandbox.

### Suggested Action Items

- [ ] SF-P1-CORE-124: prefer `Class::method`; `Decision`: add a citation check script.
- [ ] SF-P1-CORE-125: `Decision`: source or drop the diploma sentence; update `CLAUDE.md`?
- [ ] SF-P1-CORE-133: reword the 02 legend ("HTTPS / external") now that two blue arrows say HTTP.
- [ ] SF-P1-CORE-134: reword the 05c "both shown" sentence; align the StripeGateway and Refunds line ranges.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-124](SF-P1-CORE-124.md), [SF-P1-CORE-125](SF-P1-CORE-125.md), [SF-P1-CORE-133](SF-P1-CORE-133.md), [SF-P1-CORE-134](SF-P1-CORE-134.md)
- Found in: audit of 2026-12-23, by script and reading.
