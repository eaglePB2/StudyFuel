# Security review: SF-P7 pickup slots (backend)

Scope: `git diff main...HEAD -- backend/` on claude/sf-p7-slots-68c588 (read-only review; Flutter and docs out of scope).

## Verdict: no findings (clean)

No HIGH or MEDIUM issues at confidence 8 or above.

## What was checked

- **pickup_at validation** (`CartRequest.php`, `OrderController.php` create): rule is `nullable|date`, parsed with Carbon, then accepted only if its timestamp equals a slot of the server-built grid (`PickupSlots::onGrid`). Relative or odd strings (`tomorrow`, huge years, offsets) cannot match a grid slot, so they end in `slot_unavailable`. Stored value is normalised to UTC. Queries are Eloquent-bound; no SQL injection path.
- **Capacity and races**: the merchant row is locked (`lockForUpdate`) before the count in `create` and in `capture` (`slotGone`). Lock order is user, order, merchant, foods, consistent in both paths. The student's own replaced pending orders are cancelled before the count, so they do not self-block. No capacity bypass found.
- **Payment integrity**: capture re-checks `pickup_at` (passed or full, excluding the order itself) before any gateway call and marks the order Failed. The existing early return for already-charged orders is kept, so captured orders are untouched.
- **Authorization**: `find()` still scopes orders to the owner (404 otherwise); no new routes. Partner `slot_capacity` goes through `PartnerStoreController::update` on the partner's own shop with `between:1,50`, plus a DB CHECK. `pickup_at` is fillable on Order but only set server-side in `create` (the request is `validated()` and not mass-assigned). `slot_capacity` is in Merchant `$fillable`, but only the partner store request and admin paths write it.
- **Information leaks**: students get only `available` booleans per slot from the quote, never counts or capacity. `slot_capacity` is exposed in `StoreResource` (partner store endpoint only).
- **CSV injection** (`OrderResource.php`, new `Pickup at` column): value is `stamp()`, a fixed `Y-m-d H:i` date string, so no attacker-controlled leading `=`, `+`, `-`, `@`.
- **Slot list query cost**: one grouped query per quote; not a security finding (DoS excluded).
- **Raw SQL**: `orderByRaw("coalesce(pickup_at, paid_at + (? * interval '1 minute'))")` binds `prep_minutes` from config; no user input.

## Notes (not findings)

- `capture` marks an order Failed when its slot has passed or filled; this affects only the order's own student.
