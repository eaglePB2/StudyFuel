---
issue_id: "SF-P1-CORE-134"
name: "Fix wording and range nits"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# Three small imprecisions remain after the citation and wording fixes.

## Summary

### Description

* README 05c note says FAQ entries and tags "are shown in the diagram"; 05c draws tag delete explicitly but the FAQ only as "Edit the FAQ".
* README cites `StripeGateway.php:55-118` for 07a-late-refund; the code ends at :116 and :118 is the docblock of `call()`.
* README cites `Refunds.php:28-75` for 06 while the 06 diagram footer cites `Refunds.php:25-54` (starts inside `restocks()`); the two differ for the same behaviour.

### Expected behavior

* Notes match the picture, ranges start and end on the statement, and README and diagram footers agree.

### Actual behavior

* As listed. All ranges are in the file and still land on the right code, so nothing misleads.

### Suggested Action Items

- [ ] `Docs`: reword the 05c sentence ("tags are shown; FAQ delete sits inside Edit the FAQ"); use :55-116 and one agreed Refunds range.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Evidence:** README.md 05c and 07a-late-refund and 06 notes; `StripeGateway.php:116-118`; `Refunds.php:23-31,54`; 06-order-state.svg footer.

**Not checked:** None

## History

- 2026-12-23: Closed. 05c sentence reworded; StripeGateway/Refunds citations are now method names, identical in README and 06 footer.
