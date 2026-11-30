---
issue_id: "SF-P3-CORE-107"
name: Data layer parses strictly
type: Verification
status: Closed
module: "CORE"
---
### The repository parses strictly and maps bad bodies to ApiUnknownException.
> [!check]  Detailed Verification
> - **Test Case:** Read app/lib/features/browse/data/*: req/opt readers throw FormatException on a missing key or wrong type; BrowseRepository._send (browse_repository.dart:77-90) rewraps any decode failure as ApiUnknownException and transport failures through ApiException.of. browse_repository_test.dart covers it.
> - **Result:** Price is req<int> (sen), null rating handled, tags[], merchant_id, sort and per_page sent per docs/api/browse-v1.md. Tests pass.
> - **Conclusion:** Verified.
