---
issue_id: "SF-P1-CORE-069"
name: Wordmark colours, ribbons, no font reference
type: Verification
status: Closed
module: "CORE"
---
### All 12 one-line wordmark SVGs keep HEAD's ribbon paths, gradients and colour sets, and contain no font reference.
> [!check]  Detailed Verification
> - **Test Case:** Script comparing each of the 12 `*-wordmark-line*.svg` (brand/svg, app/assets/brand, backend/public/brand) with `git show HEAD:` (CRLF normalised): ribbon `d` strings, `linearGradient` blocks, fill-colour sets. Plus `grep -ril "gearzero|font-family|<text"` over the three folders and `git ls-files` for `.otf`.
> - **Result:** Ribbon `d` identical and gradients identical in 12/12; colour sets identical (StudyFuel `#004AAD`/`#005EDB` on dark/`#7ED957`; PartnerFuel `#FF5757`/`#8C52FF`; AdminFuel `#5CE1E6`/`#199FA4` on light/`#FF3131`). Only `transform` (ribbon translate), `viewBox` and the letters changed. No match for the font name, `font-family` or `<text>`; no `.otf` tracked (only the existing Inter `.ttf` in `app/assets/fonts`). README names Hizkia Typia Nesia, Fontria and the licence line, and says commercial use needs the commercial licence.
> - **Conclusion:** PO constraints on colours, ribbon shapes, no font reference and no font file hold.
