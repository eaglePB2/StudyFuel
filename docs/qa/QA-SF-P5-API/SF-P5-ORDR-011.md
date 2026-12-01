---
issue_id: "SF-P5-ORDR-011"
name: Dev hook malformed code returns HTML 404
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### POST /dev/orders/nope/advance answers an HTML 404 page without an Accept header, although docs/api/orders-v1.md says errors are JSON either way.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Doc / behaviour mismatch (dev-only)
> - **Observation:** Reproduced with `curl -X POST http://localhost:8010/dev/orders/nope/advance`: 404 `text/html` full error page. The route constraint (backend/routes/web.php:15) rejects the code before the controller runs, and backend/bootstrap/app.php renders JSON only for `api/*` or Accept: application/json. docs/api/orders-v1.md (Dev-only HTTP hook) says "Errors use the usual {message, code} JSON whether or not Accept is sent" and also "else 404" for a bad code. Unknown (well-formed) codes do return JSON. backend/tests/Feature/Orders/DevAdvanceHttpTest.php:76-78 only asserts the status for the bad code.
> - **Root Cause:** The framework 404 for an unmatched route is outside the controller's JSON responses.
> - **Impact:** Low: only a client that sends a malformed code sees HTML; the Flutter test helper uses codes from real orders.
> - **Action Items:**
>   - [ ] `Backend`: Either say in the doc that a malformed code is a plain 404, or add `->where(...)` fallback / `shouldRenderJsonWhen` for `dev/*`.
>   - [ ] `Frontend`: None
