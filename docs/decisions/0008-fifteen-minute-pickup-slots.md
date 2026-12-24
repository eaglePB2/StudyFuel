# 0008. Fifteen-minute pickup slots, today only, ASAP stays the default

- Status: Accepted
- Date: 2026-12-13 ([pickup-slots-v1.md](../api/pickup-slots-v1.md), "Decisions (agreed 2026-12-13)"; [CLAUDE.md](../../CLAUDE.md), phase P7, commit `5fe1f28`; contract commit `ed9822b`; backend `a9f30c7`)
- Scope: student ordering (SF-P7), the partner's capacity setting and queue (PF-P5), and the admin order views (AF-P5). Module code SLOT.

## Context

Orders had one pickup rule: the stall prepares the order after payment and it is ready `prep_minutes` later ([backend/config/studyfuel.php](../../backend/config/studyfuel.php)). The product wants "ASAP by default ... with an optional scheduled pickup time slot" ([PRODUCT.md](../../PRODUCT.md)). Slots are new work with no legacy source ([CLAUDE.md](../../CLAUDE.md), module table: SLOT, "none (new)").

## Decision

Offer 15-minute pickup slots for today only, and keep ASAP as the default. Rules from [pickup-slots-v1.md](../api/pickup-slots-v1.md):

- **Grid.** Slots start on :00, :15, :30 and :45, in the campus time zone (`Asia/Kuala_Lumpur` unless configured), stored as UTC. The first is the first boundary at or after `now + prep_minutes`; the last starts at or before closing; slots starting inside the break are skipped; nothing crosses midnight ([backend/app/Services/PickupSlots.php](../../backend/app/Services/PickupSlots.php)::grid, `STEP` of 15).
- **ASAP is the default and is uncapped.** `pickup_at` is `null` and everything behaves as before. The contract calls this a manager decision: nothing that works today can start failing, a stall full of ASAP orders can still sell slots, and slotted orders never block ASAP.
- **Capacity is set by the partner.** `merchants.slot_capacity`, default 10, range 1 to 50, edited in the stall's Store settings ([backend/app/Models/Merchant.php](../../backend/app/Models/Merchant.php); migration [backend/database/migrations/2026_12_13_100000_add_pickup_slots.php](../../backend/database/migrations/2026_12_13_100000_add_pickup_slots.php)). Lowering it never cancels existing orders; the slot is just full.
- **The server decides everything.** The slot list, availability and the capacity check are server-side; the app only displays ([pickup-slots-v1.md](../api/pickup-slots-v1.md)). Slots arrive in the checkout quote; `POST /orders` and the capture call re-check and answer 422 `slot_unavailable` ([backend/app/Http/Controllers/Checkout/OrderController.php](../../backend/app/Http/Controllers/Checkout/OrderController.php)).
- **Concurrency.** Capacity is checked under a lock on the merchant row, taken only for orders with a slot. At order create it is `FOR NO KEY UPDATE` (the transaction also covers the gateway call, and `FOR UPDATE` would block the `FOR KEY SHARE` that every order insert for the stall takes through the foreign key, ASAP included; slotted checkouts of one stall still queue behind each other). At capture it stays `FOR UPDATE`: that transaction makes no network call, so the lock lasts milliseconds, and `FOR UPDATE` conflicts with both modes, so create and capture still exclude each other. Lock order is user, order, merchant, foods, so no cycle. A capture that finds the slot gone fails the order before the gateway call, so the student is not charged ([backend/app/Services/OrderCapture.php](../../backend/app/Services/OrderCapture.php)). An order that already has a capture id is never failed for its slot.
- **Surfaces.** The partner queue sorts by the effective ready time; the admin orders table, detail and CSV gain a pickup column ([pickup-slots-v1.md](../api/pickup-slots-v1.md), Partner and Admin sections).
- **UI.** ASAP is preselected, "Pick a time" reveals the slots inline, full slots stay visible but disabled, and nothing else is preselected ([sf-p7-slot-picker-brief.md](../design/sf-p7-slot-picker-brief.md)).

## Alternatives rejected

The contract lists these as out of scope rather than as rejected options, with no reasons: another day, rescheduling a paid order, per-slot capacity, ASAP capacity, slot reminders, partner refusal of a slot ([pickup-slots-v1.md](../api/pickup-slots-v1.md), "Out of scope").

The design brief rejects a free time input and a time-picker dial, because slots are made by the server and a free input would invite invalid times ([sf-p7-slot-picker-brief.md](../design/sf-p7-slot-picker-brief.md)).

## Consequences

- QA verdict PASS with no open bugs and eleven wishlist items (SF-P7-SLOT-001 to 010 and AF-P5-SLOT-001) ([QA report](../qa/QA-SF-P7-SLOT/SF-P7-SLOT-00-Report.md)). The report's two Medium items were the merchant row lock held across the gateway call ([SF-P7-SLOT-001](../qa/QA-SF-P7-SLOT/SF-P7-SLOT-001.md), still marked Open in that file) and slot labels shown in device time zone ([SF-P7-SLOT-002](../qa/QA-SF-P7-SLOT/SF-P7-SLOT-002.md)).
- A security review of the slots diff exists: [security-review-SF-P7-slots.md](../qa/security-review-SF-P7-slots.md).
- Slots are today-only, so a stall's unused capacity is never carried over and nothing is booked across days.
- Tests: [backend/tests/Feature/Slots/PickupSlotsTest.php](../../backend/tests/Feature/Slots/PickupSlotsTest.php).
