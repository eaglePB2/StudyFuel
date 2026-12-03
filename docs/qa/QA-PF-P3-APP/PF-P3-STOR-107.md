---
issue_id: "PF-P3-STOR-107"
name: Pause control one provider
type: Verification
status: Closed
module: "STOR"
---
### Orders chip, pause sheet and Store card share one autoDispose provider, count down locally and refetch exactly once at paused_until.
> [!check]  Detailed Verification
> - **Test Case:** Read partner_store_providers.dart, pause_chip.dart, pause_card.dart, pause_sheet.dart; ran pause_test.dart (chip states, 4 sheet durations, Resume, failure banner, expiry, 200% light and dark).
> - **Result:** Both widgets watch partnerStoreProvider (so they cannot disagree). _arm() sets one Timer of at most 1 minute and refetches once when the pause has run out; a server that still says paused does not loop (pause_test.dart:306). No polling. Chip is 48 dp with Semantics 'Order status: ... Tap to change.'; loading and failed states are neutral and never block the queue. Paused uses the warning tone, never red. Tests pass.
> - **Conclusion:** Meets the scope. Local-clock caveats are logged as PF-P3-STOR-102 and 104.
