---
issue_id: "SF-P6-PROF-007"
name: Avatar serving and avatar_url verified
type: Verification
status: Closed
module: "PROF"
---
### Avatars are served publicly with immutable cache headers, traversal gives 404, and avatar_url uses the request host.
> [!check]  Detailed Verification
> - **Test Case:** routes/web.php:15-17 (route constraint: lowercase UUID `.jpg`), AvatarController.php:42-50, AvatarTest.php, ProfileTest.php: Content-Type image/jpeg; Cache-Control public, max-age=31536000, immutable; 14 bad names (unknown, wrong/double/no extension, uppercase, `..%2F`, double-encoded, backslash, trailing newline, prefixed) all 404; UserResource.php:24 uses `url()`, so login, /auth/me, verify and register on host 10.0.2.2:8000 return that host while APP_URL differs; null before upload; files read from the `local` disk, no storage:link.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
