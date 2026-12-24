Title: [SF-P4-CHKO-163..165] Refund sweep hardening: follow-ups

Low · CHKO

### Description

The hardened sweep passed QA. These three follow-ups remain.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-163](SF-P4-CHKO-163.md) | A stuck refusal makes the scheduler report an exception every 5 minutes | Low |
| [SF-P4-CHKO-164](SF-P4-CHKO-164.md) | The admin refund ignores `alreadyRefunded` | Low |
| [SF-P4-CHKO-165](SF-P4-CHKO-165.md) | Imports out of alphabetical order | Low |

### Expected behavior

* A permanent refusal does not drown real failures in repeated alerts.
* An admin can finish a refund that Stripe already made.
* `pint --test` passes.

### Actual behavior

* See each finding file.

### Potential Impact

* Alert fatigue; a confusing "try again later" for admins.

### Suggested Action Items

- [ ] `Backend`: 163 - decide how repeats of the same refusal are reported; document the exception report.
- [ ] `Backend`: 164 - branch on `alreadyRefunded` in `Admin\Refunds::refund`.
- [ ] `Backend`: 165 - run `pint`.

### Screenshots

None: backend only.

### References

- Report items: SF-P4-CHKO-163 to 165 in docs/qa/QA-SF-P4-SWEEPHARD/
- Found in: audit 2026-12-24, review of commit f34daf4
- Related: SF-P4-CHKO-154 to 157 (closed by this change)
- Fixed in: not yet
