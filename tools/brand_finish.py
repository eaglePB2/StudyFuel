"""Make the traced logos agree with each other, then copy them to where they are used.

Needs fontTools (step 3). Run from the repo root, after brand_trace.py and before brand_variants.py:
    python tools/brand_finish.py path/to/gearzero.otf        (or set GEARZERO_OTF; the font is never committed)

1. Marks: every mark gets the same canvas (the union of the three traced viewBoxes), so SF, PF and AF are the same size
   and their letters sit in the same place. The traced marks already have no label under the letters.
2. Wordmark lines: each trace drew its own left and right ribbon (chevron) slightly differently. StudyFuel's ribbons are
   the one shape: PartnerFuel and AdminFuel draw those same paths, scaled to their letter height and put where their own
   ribbons were, and keep their own gradient colours. Only the colours differ between brands.
3. Lettering: the wordmark lines' letters are set in the Gearzero font as outlines (tools/brand_lettering.py); the ribbons
   move apart or together to flank them.
4. Copies: the in-app logos to app/assets/brand/, the AdminFuel files to backend/public/brand/.
"""
import os
import re
import shutil
import sys

from brand_lettering import letter_all

SVG = "brand/svg"
BRANDS = ["studyfuel", "partnerfuel", "adminfuel"]
APP = ["studyfuel", "partnerfuel"]  # the app shows these two (SfBrand)
ONE_SHAPE = "studyfuel"  # whose ribbons everyone draws

VIEWBOX = re.compile(r'viewBox="([-\d. ]+)"')
PATH = re.compile(r'<path fill-rule="evenodd" fill="url\(#(\w+)\)" d="([^"]+)"/>')
GRAD = re.compile(r'<linearGradient id="(\w+)" gradientUnits="userSpaceOnUse" x1="([-\d.]+)" y1="([-\d.]+)" x2="([-\d.]+)" y2="([-\d.]+)">(.*?)</linearGradient>')


def read(p):
    return open(p, encoding="utf-8").read()


def write(p, s):
    with open(p, "w", encoding="utf-8", newline="") as f:
        f.write(s)


def bbox(d):
    """Control-point bounding box of a path: crude, but the same crude for every brand, which is all a ratio needs."""
    n = [float(x) for x in re.findall(r"-?\d+\.?\d*", d)]
    return min(n[0::2]), min(n[1::2]), max(n[0::2]), max(n[1::2])


def union(boxes):
    return min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes)


def common_mark_canvas():
    boxes = []
    for b in BRANDS:
        x, y, w, h = map(float, VIEWBOX.search(read(f"{SVG}/{b}-mark.svg")).group(1).split())
        boxes.append((x, y, x + w, y + h))
    x0, y0, x1, y1 = union(boxes)
    vb = f"{x0:g} {y0:g} {x1 - x0:g} {y1 - y0:g}"
    for b in BRANDS:
        p = f"{SVG}/{b}-mark.svg"
        write(p, VIEWBOX.sub(f'viewBox="{vb}"', read(p), 1))
    print("marks: one canvas", vb)


def ribbons(svg):
    """{role: (gradient id, path d)} with role = (side, 'small' | 'big'). Left side is x < the middle of the ribbons."""
    found = [(gid, d, bbox(d)) for gid, d in PATH.findall(svg)]
    mid = sum((b[0] + b[2]) / 2 for _, _, b in found) / len(found)
    roles = {}
    for side in ("left", "right"):
        pair = sorted((f for f in found if ((f[2][0] + f[2][2]) / 2 < mid) == (side == "left")), key=lambda f: (f[2][3] - f[2][1]))
        roles[(side, "small")], roles[(side, "big")] = (pair[0][0], pair[0][1]), (pair[1][0], pair[1][1])
    return roles


def stops_and_vector(svg):
    return {m[0]: (tuple(float(v) for v in m[1:5]), m[5]) for m in GRAD.findall(svg)}


def reversed_stops(stops):
    out = []
    for m in re.finditer(r'<stop offset="([\d.]+)"([^/]*)/>', stops):
        out.append(f'<stop offset="{1 - float(m.group(1)):g}"{m.group(2)}/>')
    return "".join(reversed(out))


def one_chevron_shape():
    ref = read(f"{SVG}/{ONE_SHAPE}-wordmark-line.svg")
    if 'id="lettering"' in ref:  # already finished and lettered (run twice without brand_trace.py in between)
        print("wordmark lines: already done")
        return
    ref_r, ref_g = ribbons(ref), stops_and_vector(ref)
    ref_side = {s: union([bbox(ref_r[(s, k)][1]) for k in ("small", "big")]) for s in ("left", "right")}
    for b in BRANDS:
        if b == ONE_SHAPE:
            continue
        p = f"{SVG}/{b}-wordmark-line.svg"
        svg = read(p)
        if "transform=" in svg:  # already finished (run twice without brand_trace.py in between)
            print(f"{b}-wordmark-line: already done")
            continue
        mine, mine_g = ribbons(svg), stops_and_vector(svg)
        side = {s: union([bbox(mine[(s, k)][1]) for k in ("small", "big")]) for s in ("left", "right")}
        h = lambda r: r[3] - r[1]
        scale = sum(h(side[s]) / h(ref_side[s]) for s in side) / 2
        defs, paths = [], []
        for role, (gid, _) in mine.items():
            rgid, rd = ref_r[role]
            (rx1, ry1, rx2, ry2), _ = ref_g[rgid]
            (mx1, my1, mx2, my2), stops = mine_g[gid]
            if (rx2 - rx1) * (mx2 - mx1) + (ry2 - ry1) * (my2 - my1) < 0:  # the brand's gradient ran the other way
                stops = reversed_stops(stops)
            defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="{rx1:g}" y1="{ry1:g}" x2="{rx2:g}" y2="{ry2:g}">{stops}</linearGradient>')
            s = role[0]
            cx, cy = (side[s][0] + side[s][2]) / 2, (side[s][1] + side[s][3]) / 2
            rcx, rcy = (ref_side[s][0] + ref_side[s][2]) / 2, (ref_side[s][1] + ref_side[s][3]) / 2
            t = f"translate({cx - rcx * scale:.2f} {cy - rcy * scale:.2f}) scale({scale:.4f})"
            paths.append(f'<path transform="{t}" fill-rule="evenodd" fill="url(#{gid})" d="{rd}"/>')
        old = {gid for gid, _ in mine.values()}
        svg = GRAD.sub(lambda m: "" if m.group(1) in old else m.group(0), svg)
        svg = PATH.sub(lambda m: "" if m.group(1) in old else m.group(0), svg)
        svg = svg.replace("<defs>\n", "<defs>\n" + "\n".join(defs) + "\n", 1)
        svg = svg.replace("</defs>\n", "</defs>\n" + "\n".join(paths) + "\n", 1)
        svg = re.sub(r"\n\n+", "\n", svg)
        write(p, svg)
        print(f"{b}-wordmark-line: {ONE_SHAPE}'s ribbons, scale {scale:.3f}")


def copies():
    for b in APP:
        for shape in ("mark", "wordmark-line"):
            shutil.copyfile(f"{SVG}/{b}-{shape}.svg", f"app/assets/brand/{b}-{shape}.svg")
    for shape in ("mark", "wordmark-line"):
        shutil.copyfile(f"{SVG}/adminfuel-{shape}.svg", f"backend/public/brand/adminfuel-{shape}.svg")
    print("copied to app/assets/brand and backend/public/brand")


if __name__ == "__main__":
    common_mark_canvas()
    one_chevron_shape()
    otf = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GEARZERO_OTF")
    if not otf:
        sys.exit("give the path to gearzero.otf (argument or GEARZERO_OTF); the font is not in the repo")
    letter_all(otf)
    copies()
