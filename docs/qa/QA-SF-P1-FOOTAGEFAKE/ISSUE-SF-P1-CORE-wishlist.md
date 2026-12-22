Title: [SF-P1-CORE] Footage recorder wishlist: always-skipped test, old FAKE- pages, stale wording

Low · CORE

### Description

Open follow-ups from the footage fake-driver audits.

### Expected behavior

* The compose.rec.yml test runs somewhere, or is dropped with its `shortcut:` comment.
* Old `FAKE-` dev payment pages open, or the docs say to recreate them.
* Comments say "demo card page" and "Pay".

### Actual behavior

* The test skips in the test container.
* `FAKE-` ids 404 on `/dev/fake-paypal/`.
* Two comments still say fake PayPal / Approve.

### Suggested Action Items

- [ ] SF-P1-CORE-096: move, mount or drop the test.
- [ ] SF-P1-CORE-102: widen the route constraint or accept.
- [ ] SF-P1-CORE-103: update the two comments.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-096](SF-P1-CORE-096.md), [SF-P1-CORE-102](SF-P1-CORE-102.md), [SF-P1-CORE-103](SF-P1-CORE-103.md)
