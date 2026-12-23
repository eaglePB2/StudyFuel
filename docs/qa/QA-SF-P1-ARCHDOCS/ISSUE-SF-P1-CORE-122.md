CLOSED in re-audit 2026-12-23: do not post this draft.

Title: [SF-P1-CORE-122] README says admins can delete nothing

Medium · CORE

### Description

The 05c "Left out" note says "Admins have no delete anywhere (policies return false)". `FaqPolicy::delete` returns true and admins can delete FAQ entries and tags. The diagram itself draws "Rename, merge or delete tags".

### Expected behavior

* The note says accounts, shops, foods, reviews and orders cannot be deleted, while FAQ entries and tags can.

### Actual behavior

* The note says no delete exists anywhere.

### Potential Impact

* Readers get a wrong picture of the admin role.

### Suggested Action Items

- [ ] `Docs`: reword the sentence.

### Screenshots

None. Not a visual finding.

### References

- Report item: [SF-P1-CORE-122](SF-P1-CORE-122.md)
- Found in: audit of 2026-12-23, by reading all six policies.
