---
issue_id: "SF-P1-CORE-178"
name: "CHKO-153 claim about Faker is wrong"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# SF-P4-CHKO-153 says no rand, shuffle or Faker call exists in app/ or database/ outside the seeder. Factories under backend/database/factories call fake() (Faker draws from global mt_rand) in five files.

## Summary

### Description

The Root cause sentence names only what a grep missed, and a reader may rule out the one global-state user that does exist.

### Expected behavior

* The sentence says no mt_rand user is reachable from the seed loop, which is what was actually checked.

### Actual behavior

* The sentence is a repository-wide statement that is false. The conclusion survives: the seeder at `PartnerSalesDemoSeeder.php:50-63` creates orders with `Order::create` and `createMany`, not factories.

### Suggested Action Items

- [x] `Docs`: reword in SF-P4-CHKO-153 (Root cause, last sentence) to limit the claim to the seed loop; or name the factories as excluded.

### Screenshots

None. Text only.

### References

- Report items: SF-P1-CORE-178
- Found in: audit 2026-12-24, branch claude/low-wishlist-batch-771197 (661b144)

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Overbroad grep summary.

**Evidence:**

- `grep -rnE 'fake\(' backend/database/factories` hits FoodFactory.php:19-22, MerchantFactory.php:25-29, OrderItemFactory.php:21, TagFactory.php:17, UserFactory.php:29. Not reachable from the seeder loop (read lines 50-114).

**Not checked:** None.

## History

**Re-audit 2026-12-24 (189c723):** Closed. `SF-P4-CHKO-153.md` Root cause (line 30) now reads "the seeder uses no factory (five factories call `fake()`, which uses the global `mt_rand`; correction 2026-12-24, SF-P1-CORE-178)". The claim is limited to what was checked. Checked by reading the file; not tested.
