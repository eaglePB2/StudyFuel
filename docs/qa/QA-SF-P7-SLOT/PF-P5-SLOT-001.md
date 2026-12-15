---
issue_id: "PF-P5-SLOT-001"
name: Partner queue sort and slot_capacity
type: Verification
status: Closed
module: "SLOT"
---
### Partner queue sort and slot_capacity behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** Active queue order and store setting.
> - **Result:** PartnerOrderController.php:28 `coalesce(pickup_at, paid_at + (? * interval '1 minute'))` then id, bound parameter, valid on PostgreSQL (tests slot/ASAP mix pass). slot_capacity 1-50 validated (StoreRequest.php:23) plus DB CHECK; store form validator and digit filter; card shows `Pickup 12:30` or `ASAP`.
> - **Conclusion:** Correct.
