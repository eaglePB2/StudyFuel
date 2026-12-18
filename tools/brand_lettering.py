"""Set the lettering of the three one-line wordmarks (STUDYFUEL, PARTNERFUEL, ADMINFUEL) in the Gearzero font, as outlines.

Called by brand_finish.py (after the ribbons are unified, before the copies). Needs fontTools (pip install fonttools).
The font file is NOT in the repo (and must never be committed): pass its path to brand_finish.py or set GEARZERO_OTF.

Font: Gearzero, designer Hizkia Typia Nesia, from Fontria. Licence (its README.txt): "Free - Personal use (commercial
license at source)". Commercial use of these wordmarks needs the commercial licence from the source. See brand/README.md.

What it does to <brand>-wordmark-line.svg:
  - drops the traced letters (the flat paths) and keeps the ribbons and their gradients as they are;
  - sets the brand word in the font's own advances and its GPOS `kern` pairs, converted to paths (no <text>, no font name
    in the file), one path per colour: the colours of the traced first and last letter (e.g. STUDY blue, FUEL green);
  - keeps the traced letters' height, baseline and centre, then slides the left ribbons and the right ribbons outward or
    inward by the amount the new lettering is wider or narrower, so the gap between letters and ribbons is unchanged;
  - rewrites the viewBox around everything (4 px pad, as the traces had).
Marks (SF / PF / AF) are not lettered with the font: they stay as traced. Running it twice is a no-op (the <g id="lettering">
marker); re-run brand_trace.py first to start over.
"""
import re

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

SVG = "brand/svg"
WORDS = {"studyfuel": ("STUDY", "FUEL"), "partnerfuel": ("PARTNER", "FUEL"), "adminfuel": ("ADMIN", "FUEL")}
PAD = 4  # viewBox padding, source pixels (the traced files had 4 around the ribbons)

RIBBON = re.compile(r'<path (?:transform="([^"]*)" )?fill-rule="evenodd" fill="url\(#\w+\)" d="([^"]+)"/>')
LETTER = re.compile(r'<path (?:transform="[^"]*" )?fill-rule="evenodd" fill="(#[0-9A-Fa-f]{6})" d="([^"]+)"/>')
TRANSFORM = re.compile(r"translate\(([-\d.]+) ([-\d.]+)\)(?: scale\(([-\d.]+)\))?")


def bbox(d):
    n = [float(x) for x in re.findall(r"-?\d+\.?\d*", d)]
    return min(n[0::2]), min(n[1::2]), max(n[0::2]), max(n[1::2])


def placed(transform, box):
    """Bounding box after the ribbon's own `translate(tx ty) scale(s)` (none = identity)."""
    if not transform:
        return box
    tx, ty, s = TRANSFORM.fullmatch(transform).groups()
    tx, ty, s = float(tx), float(ty), float(s or 1)
    return box[0] * s + tx, box[1] * s + ty, box[2] * s + tx, box[3] * s + ty


def shifted(transform, dx):
    if not transform:
        return f"translate({dx:.2f} 0)"
    tx, ty, s = TRANSFORM.fullmatch(transform).groups()
    return f"translate({float(tx) + dx:.2f} {ty})" + (f" scale({s})" if s else "")


class Kerning:
    """GPOS `kern`: PairPos lookups, format 1 (glyph pairs) and 2 (class pairs); XAdvance of the first glyph only."""

    def __init__(self, font):
        gpos = font["GPOS"].table
        self.tables = [st for lk in gpos.LookupList.Lookup if lk.LookupType == 2 for st in lk.SubTable]

    def pair(self, a, b):
        for st in self.tables:
            cov = st.Coverage.glyphs
            if a not in cov:
                continue
            if st.Format == 1:
                for rec in st.PairSet[cov.index(a)].PairValueRecord:
                    if rec.SecondGlyph == b:
                        return getattr(rec.Value1, "XAdvance", 0) or 0
                continue
            c1, c2 = st.ClassDef1.classDefs.get(a, 0), st.ClassDef2.classDefs.get(b, 0)
            return getattr(st.Class1Record[c1].Class2Record[c2].Value1, "XAdvance", 0) or 0
        return 0


def set_text(font, text):
    """-> ([(glyph name, pen x in font units)], ink left, ink right), kerning applied. x is the glyph origin."""
    cmap, gs, kern, hmtx = font.getBestCmap(), font.getGlyphSet(), Kerning(font), font["hmtx"]
    names = [cmap[ord(c)] for c in text]
    pos, x = [], 0
    for i, n in enumerate(names):
        pos.append((n, x))
        x += hmtx[n][0] + (kern.pair(n, names[i + 1]) if i + 1 < len(names) else 0)

    def ink(n):
        bp = BoundsPen(gs)
        gs[n].draw(bp)
        return bp.bounds

    return pos, pos[0][1] + ink(names[0])[0], pos[-1][1] + ink(names[-1])[2], ink


def letter_metrics(svg):
    """Height, baseline and horizontal extent of the traced letters (medians: the traces are slightly hand-wobbly)."""
    boxes = [bbox(m.group(2)) for m in LETTER.finditer(svg)]
    med = lambda v: sorted(v)[len(v) // 2]
    top, bottom = med([b[1] for b in boxes]), med([b[3] for b in boxes])
    first = min(LETTER.finditer(svg), key=lambda m: bbox(m.group(2))[0]).group(1)
    last = max(LETTER.finditer(svg), key=lambda m: bbox(m.group(2))[2]).group(1)
    return bottom - top, bottom, min(b[0] for b in boxes), max(b[2] for b in boxes), first, last


def letter_brand(brand, font):
    p = f"{SVG}/{brand}-wordmark-line.svg"
    svg = open(p, encoding="utf-8").read()
    if 'id="lettering"' in svg:
        print(f"{brand}-wordmark-line: already lettered")
        return
    cap_h, baseline, old_l, old_r, c1, c2 = letter_metrics(svg)
    ribbons = [(m, m.group(1), bbox(m.group(2))) for m in RIBBON.finditer(svg)]
    mid = sum((placed(t, b)[0] + placed(t, b)[2]) / 2 for _, t, b in ribbons) / len(ribbons)

    first, second = WORDS[brand]
    pos, ink_l, ink_r, ink = set_text(font, first + second)
    glyph_cap = ink(font.getBestCmap()[ord("E")])[3]
    s = cap_h / glyph_cap
    cx = (old_l + old_r) / 2
    ox = cx - (ink_l + ink_r) / 2 * s  # pen origin so the ink is centred where the traced letters were
    new_l, new_r = ox + ink_l * s, ox + ink_r * s

    out = svg
    for m, t, b in ribbons:
        left = (placed(t, b)[0] + placed(t, b)[2]) / 2 < mid
        new_t = shifted(t, (new_l - old_l) if left else (new_r - old_r))
        tag = m.group(0).replace(f'transform="{t}" ', "") if t else m.group(0)
        out = out.replace(m.group(0), tag.replace("<path ", f'<path transform="{new_t}" ', 1), 1)
    out = LETTER.sub("", out)

    gs = font.getGlyphSet()
    paths = []
    for color, group in ((c1, pos[: len(first)]), (c2, pos[len(first) :])):
        pen = SVGPathPen(gs, ntos=lambda v: f"{v:.2f}".rstrip("0").rstrip("."))
        for name, x in group:
            gs[name].draw(TransformPen(pen, (s, 0, 0, -s, ox + x * s, baseline)))
        paths.append(f'<path fill="{color}" d="{pen.getCommands()}"/>')
    out = re.sub(r"\n\n+", "\n", out)
    out = out.replace("</svg>", '<g id="lettering">\n' + "\n".join(paths) + "\n</g>\n</svg>")

    boxes = [placed(m.group(1), bbox(m.group(2))) for m in RIBBON.finditer(out)]
    x0, y0 = min(min(b[0] for b in boxes), new_l) - PAD, min(min(b[1] for b in boxes), baseline - cap_h) - PAD
    x1, y1 = max(max(b[2] for b in boxes), new_r) + PAD, max(max(b[3] for b in boxes), baseline) + PAD
    out = re.sub(r'viewBox="[-\d. ]+"', f'viewBox="{x0:.1f} {y0:.1f} {x1 - x0:.1f} {y1 - y0:.1f}"', out, 1)
    open(p, "w", encoding="utf-8", newline="").write(out)
    print(f"{brand}-wordmark-line: Gearzero, cap height {cap_h:.1f}, ribbons moved {new_l - old_l:+.1f} / {new_r - old_r:+.1f}")


def letter_all(otf):
    font = TTFont(otf)
    for brand in WORDS:
        letter_brand(brand, font)
