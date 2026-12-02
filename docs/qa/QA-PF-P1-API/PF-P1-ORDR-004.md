---
issue_id: "PF-P1-ORDR-004"
name: PartnerOrder resource
type: Verification
status: Closed
module: "ORDR"
---
### The resource has exactly the contract fields and never leaks the token, email or phone.
> [!check]  Detailed Verification
> - **Test Case:** ReadOrdersTest.php:13-30 uses assertExactJson on show (customer 'Aina R.', items in line order, item_count, total_sen, ready_at estimate, status_times); one-word name case; token absent from show, list, advance, handover and already_collected bodies.
> - **Result:** PartnerOrderResource.php:23-37 builds only contract fields and has no pickup_token key. All pass.
> - **Conclusion:** Matches the Resource section.
