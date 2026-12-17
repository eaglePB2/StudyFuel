"""Surface variants of the brand SVGs: the same shapes, with every colour that is too weak for its surface moved
along its own lightness axis (hue and saturation kept) until it reaches MIN_RATIO.

Needs only the standard library. Run from the repo root, after brand_trace.py and brand_finish.py:  python tools/brand_variants.py

    <name>-on-dark.svg    for a dark surface (the app's dark theme, #121316)
    <name>-on-light.svg   for a light surface (the Filament topbar, white)

A colour that already passes is left alone, so a variant of a logo that needs no change is a byte copy of its source.
Why recolour at all: logos are exempt from WCAG, but the PO set the bar "main letterforms >= 3:1" (brand/README.md).
The report printed for every job lists the flat fills (the letterforms) and the gradient stops (the ribbons); stops that are
pale or grey (saturation < 0.3) are the ribbons' glints and keep their colour.
"""
import colorsys
import re
import sys

MIN_RATIO = 3.2  # the 3:1 bar plus margin for antialiased edges

LIGHT = "#FFFFFF"  # Filament topbar
DARK = "#121316"  # app dark surface (sf_palette darkSurface)

# (source, outputs, surface). Outputs are written byte for byte, so a pair of copies stays identical.
JOBS = [
    ("brand/svg/adminfuel-wordmark-line.svg", ["brand/svg/adminfuel-wordmark-line-on-light.svg", "backend/public/brand/adminfuel-wordmark-line-on-light.svg"], LIGHT),
    ("brand/svg/studyfuel-mark.svg", ["brand/svg/studyfuel-mark-on-dark.svg", "app/assets/brand/studyfuel-mark-on-dark.svg"], DARK),
    ("brand/svg/studyfuel-wordmark-line.svg", ["brand/svg/studyfuel-wordmark-line-on-dark.svg", "app/assets/brand/studyfuel-wordmark-line-on-dark.svg"], DARK),
    ("brand/svg/partnerfuel-mark.svg", ["brand/svg/partnerfuel-mark-on-dark.svg", "app/assets/brand/partnerfuel-mark-on-dark.svg"], DARK),
    ("brand/svg/partnerfuel-wordmark-line.svg", ["brand/svg/partnerfuel-wordmark-line-on-dark.svg", "app/assets/brand/partnerfuel-wordmark-line-on-dark.svg"], DARK),
]
COLOUR = re.compile(r'(fill|stop-color)="(#[0-9A-Fa-f]{6})"')


def rgb(h):
    return tuple(int(h[i : i + 2], 16) / 255 for i in (1, 3, 5))


def lum(h):
    f = lambda c: c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = map(f, rgb(h))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(a, b):
    hi, lo = sorted((lum(a), lum(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def fix(colour, surface):
    """Smallest lightness move (toward black on a light surface, toward white on a dark one) that reaches MIN_RATIO."""
    if ratio(colour, surface) >= MIN_RATIO:
        return colour
    h, l, s = colorsys.rgb_to_hls(*rgb(colour))
    step = -0.005 if lum(surface) > 0.5 else 0.005
    while ratio(colour, surface) < MIN_RATIO and 0 < l < 1:
        l += step
        colour = "#%02X%02X%02X" % tuple(round(c * 255) for c in colorsys.hls_to_rgb(h, l, s))
    return colour


def tinted(colour):
    """Pale and grey gradient stops are the ribbons' glints and fade-outs; darkening them would turn the highlight grey."""
    return colorsys.rgb_to_hsv(*rgb(colour))[1] >= 0.3


def convert(src, outs, surface):
    svg = open(src, encoding="utf-8").read()
    seen = {}

    def sub(m):
        old = m.group(2).upper()
        new = fix(old, surface) if m.group(1) == "fill" or tinted(old) else old
        seen.setdefault((m.group(1), m.group(2).upper()), new)
        return f'{m.group(1)}="{new}"'

    out = COLOUR.sub(sub, svg)
    for o in outs:
        with open(o, "w", encoding="utf-8", newline="") as f:
            f.write(out)
    print(f"{src} on {surface} -> {outs[0]} (+{len(outs) - 1} copy)")
    for (kind, old), new in sorted(seen.items(), key=lambda kv: kv[0][0] != "fill"):
        mark = "same" if old == new else f"{ratio(old, surface):.2f} -> {ratio(new, surface):.2f}  ({old} -> {new})"
        print(f"   {'letterform' if kind == 'fill' else 'gradient  '} {old}: {mark}")


if __name__ == "__main__":
    for job in JOBS:
        convert(*job)
    sys.exit(0)
