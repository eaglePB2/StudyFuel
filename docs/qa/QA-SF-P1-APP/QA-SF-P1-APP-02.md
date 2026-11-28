---
issue_id: "QA-SF-P1-APP-02"
name: Raw Colors outside tokens
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### SF-P1-CORE-002: Colors.white, Colors.black and Colors.transparent are used outside lib/core/tokens.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Design-rule consistency (no raw colour outside tokens)
> - **Observation:** `app/lib/core/components/sf_qr_panel.dart:35` (white panel), `sf_qr_panel.dart:80` (black modules), `app/lib/app.dart:24-25` (transparent system bars). No hex literals, no `Color(0x`, and no `fontSize:` were found outside tokens.
> - **Root Cause:** A QR code needs fixed black on white in both themes and system bars need transparent, so Material constants were used directly.
> - **Impact:** Low. The values are intentional but bypass the token layer, so the rule has undocumented exceptions.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add QR foreground/background (and transparent) entries to `SfPalette` and reference them from those files.

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Raw Colors.* replaced by SfPalette.qrBackground/qrModule/transparent (app/lib/core/tokens/sf_palette.dart:24-28), used at app/lib/app.dart:25-26 and app/lib/core/components/sf_qr_panel.dart:36,81. Re-grep of app/lib for Colors.*, fontSize and Color(0x shows hits only in sf_palette.dart and SfColors theme extension refs.
> - **Sign-off:** 
