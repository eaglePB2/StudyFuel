---
issue_id: "AF-P1-CORE-106"
name: Look and infrastructure
type: Verification
status: Closed
module: "CORE"
---
### Brand colours, local Inter, no CDN, nav groups, timezone, intl/zip in Dockerfile.
> [!check]  Detailed Verification
> - **Test Case:** Fetched /admin/login and /invite/abc from the af1 stack: all CSS/JS/fonts served from localhost, Inter woff2 returns 200. InitialsAvatarProvider replaces ui-avatars.com. markdown-editor.js contains a font-awesome CDN fallback string, but that component is unused and not loaded.
> - **Result:** Pass.
> - **Conclusion:** Look spec met.
