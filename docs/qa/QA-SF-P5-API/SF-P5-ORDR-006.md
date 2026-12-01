---
issue_id: "SF-P5-ORDR-006"
name: Capture mints token and is idempotent
type: Verification
status: Closed
module: "ORDR"
---
### Capture sets pickup_token in the same transaction as status=paid, and a repeat capture is safe.
> [!check]  Detailed Verification
> - **Test Case:** backend/app/Http/Controllers/Checkout/OrderController.php:100-135: token set in the same update inside DB::transaction under lockForUpdate. PickupTokenTest.php: 43-char base64url token, same token on re-capture, DB CHECK refuses paid without a token. Judgement on capture returning 200 for paid-or-later (line 103): correct. The app retries capture and the stall may already have moved the order; 409/422 would break the idempotent-capture rule from P4. Covered by 'keeps answering 200 once the stall has moved the order on'.
> - **Result:** Pass.
> - **Conclusion:** Accepted. Suggest noting the behaviour in docs/api/checkout-v1.md.
