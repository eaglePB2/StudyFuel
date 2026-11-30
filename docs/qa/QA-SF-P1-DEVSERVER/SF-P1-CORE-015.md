---
issue_id: "SF-P1-CORE-015"
name: JSON responses carry Content-Length
type: Verification
status: Closed
module: "CORE"
---
### FrankenPHP sends Content-Length on API responses, the framing this change was made to get.
> [!check]  Detailed Verification
> - **Test Case:** curl -i GET /api/v1/merchants with a student token, 20 repeats counting framing headers; 401 and /up checked too.
> - **Result:** 200: Server FrankenPHP Caddy, Content-Length 567. 20 of 20 repeats had Content-Length. 401 JSON: Content-Length 55. /up: Content-Length 1832. Note: a debug 500 (unauthenticated request without Accept: application/json, Route [login] not defined) is chunked with no Content-Length; chunked is valid framing with a terminator, so truncation is detectable, and that behaviour is pre-existing Laravel, not this diff.
> - **Conclusion:** The lost-last-byte cause (Connection: close, no Content-Length) is removed for normal API responses.
