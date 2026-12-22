"""Make the traced logos agree with each other, then copy them to where they are used.

Needs fontTools (step 3). Run from the repo root, after brand_trace.py and before brand_variants.py:
    python tools/brand_finish.py path/to/gearzero.otf        (or set GEARZERO_OTF; the font is never committed)

1. Marks: every mark gets the same canvas (the union of the three traced viewBoxes), so SF, PF and AF are the same size
   and their letters sit in the same place. The traced marks already have no label under the letters.
2. Lettering: the wordmark lines' letters are set in the Gearzero font as outlines (tools/brand_lettering.py); the traced
   ribbons move apart or together to flank them.
3. Ribbons: each wordmark line's two ribbons are replaced by the ribbon of that brand's own mark (the right one as in the mark,
   the left one its horizontal mirror), scaled to the height of the ribbon it replaces and centred on it. The mark's own
   fills and gradients are kept, so the three brands do NOT share one ribbon shape: each mark has its own trace.
4. Copies: the in-app logos to app/assets/brand/, the AdminFuel files to backend/public/brand/.
Steps 2 and 3 skip a file that is already done, so the script can be re-run without re-tracing.
"""
import os
import re
import shutil
import sys

from brand_lettering import PAD, letter_all, placed

SVG = "brand/svg"
BRANDS = ["studyfuel", "partnerfuel", "adminfuel"]
APP = ["studyfuel", "partnerfuel"]  # the app shows these two (SfBrand)

VIEWBOX = re.compile(r'viewBox="([-\d. ]+)"')
PATH = re.compile(r'<path fill-rule="evenodd" fill="([^"]+)" d="([^"]+)"/>')  # a mark's shapes: flat or gradient fill
OLD_RIBBON = re.compile(r'<path (?:transform="([^"]*)" )?fill-rule="evenodd" fill="url\(#(\w+)\)" d="([^"]+)"/>')
GRAD = re.compile(r'<linearGradient id="(\w+)" gradientUnits="userSpaceOnUse" x1="([-\d.]+)" y1="([-\d.]+)" x2="([-\d.]+)" y2="([-\d.]+)">(.*?)</linearGradient>')


def read(p):
    return open(p, encoding="utf-8").read()


def write(p, s):
    with open(p, "w", encoding="utf-8", newline="") as f:
        f.write(s)


def bbox(d):
    """Control-point bounding box of an absolute path (M L C Z H V): crude, but the same crude for every brand."""
    xs, ys = [], []
    for cmd, nums in re.findall(r"([MLCHVZ])([^MLCHVZ]*)", d):
        n = [float(x) for x in re.findall(r"-?\d+\.?\d*", nums)]
        if cmd == "H":
            xs += n
        elif cmd == "V":
            ys += n
        else:
            xs += n[0::2]
            ys += n[1::2]
    return min(xs), min(ys), max(xs), max(ys)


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


def mark_ribbon(brand):
    """The ribbon of a brand's mark: its last two paths (the small chevron and the curl) and their gradients.
    -> (list of (fill, d)), {gradient id: (x1, y1, x2, y2, stops)}. A fill is 'url(#id)' or a flat '#RRGGBB' (PartnerFuel's curl)."""
    svg = read(f"{SVG}/{brand}-mark.svg")
    paths = [(m[0], m[1]) for m in PATH.findall(svg)][-2:]
    grads = {m[0]: (*map(float, m[1:5]), m[5]) for m in GRAD.findall(svg)}
    return paths, grads


def affine(d, sx, sy, tx, ty):
    """Bake x' = sx*x + tx, y' = sy*y + ty into an absolute path (M L C Z H V): no transform attribute, so a mirrored ribbon
    needs no negative `scale()` and brand_lettering's translate/scale parser stays as it is."""
    out = []
    for cmd, nums in re.findall(r"([MLCHVZ])([^MLCHVZ]*)", d):
        n = [float(x) for x in re.findall(r"-?\d+\.?\d*", nums)]
        if cmd == "H":
            n = [sx * v + tx for v in n]
        elif cmd == "V":
            n = [sy * v + ty for v in n]
        else:
            n = [(sx * v + tx) if i % 2 == 0 else (sy * v + ty) for i, v in enumerate(n)]
        out.append(cmd + " ".join(f"{v:.2f}".rstrip("0").rstrip(".") for v in n))
    return "".join(out)


def mark_ribbons():
    """Wordmark lines: both ribbons are the brand's own mark ribbon. Right = as in the mark (it sits to the right of the letters
    there), left = its horizontal mirror. Each is scaled to the height of the ribbon it replaces and centred on it, so the
    lettering (set by brand_lettering.py, which has already moved the old ribbons to flank it) keeps its gap. The mark's fills
    and gradients are kept. Idempotent: the new paths carry class="ribbon"."""
    for b in BRANDS:
        p = f"{SVG}/{b}-wordmark-line.svg"
        svg = read(p)
        if 'class="ribbon"' in svg:
            print(f"{b}-wordmark-line: mark ribbons already done")
            continue
        if 'id="lettering"' not in svg:
            sys.exit(f"{p}: run the lettering first (brand_lettering.py, called below)")
        old = [(m, m.group(1), bbox(m.group(3)), m.group(2)) for m in OLD_RIBBON.finditer(svg)]
        mid = sum((placed(t, bx)[0] + placed(t, bx)[2]) / 2 for _, t, bx, _ in old) / len(old)
        mpaths, mgrads = mark_ribbon(b)
        mbox = union([bbox(d) for _, d in mpaths])
        defs, shapes, boxes = [], [], []
        for side in ("left", "right"):
            mine = [placed(t, bx) for _, t, bx, _ in old if ((placed(t, bx)[0] + placed(t, bx)[2]) / 2 < mid) == (side == "left")]
            ob = union(mine)
            k = (ob[3] - ob[1]) / (mbox[3] - mbox[1])
            sx = -k if side == "left" else k
            tx = (ob[0] + ob[2]) / 2 - sx * (mbox[0] + mbox[2]) / 2
            ty = (ob[1] + ob[3]) / 2 - k * (mbox[1] + mbox[3]) / 2
            for fill, d in mpaths:
                gid = re.fullmatch(r"url\(#(\w+)\)", fill)
                if gid:
                    x1, y1, x2, y2, stops = mgrads[gid.group(1)]
                    new = gid.group(1) + side[0]
                    defs.append(f'<linearGradient id="{new}" gradientUnits="userSpaceOnUse" x1="{sx * x1 + tx:.1f}" y1="{k * y1 + ty:.1f}" x2="{sx * x2 + tx:.1f}" y2="{k * y2 + ty:.1f}">{stops}</linearGradient>')
                    fill = f"url(#{new})"
                nd = affine(d, sx, k, tx, ty)
                shapes.append(f'<path class="ribbon" fill-rule="evenodd" fill="{fill}" d="{nd}"/>')
                boxes.append(bbox(nd))
        gone = {re.search(r"#(\w+)", m.group(0)).group(1) for m, *_ in old}
        svg = GRAD.sub(lambda m: "" if m.group(1) in gone else m.group(0), svg)
        for m, *_ in old:
            svg = svg.replace(m.group(0), "", 1)
        svg = svg.replace("</defs>\n", "\n".join(defs) + "\n</defs>\n" + "\n".join(shapes) + "\n", 1)
        x0, y0, x1, y1 = union(boxes)
        svg = VIEWBOX.sub(f'viewBox="{x0 - PAD:.1f} {y0 - PAD:.1f} {x1 - x0 + 2 * PAD:.1f} {y1 - y0 + 2 * PAD:.1f}"', svg, 1)
        write(p, re.sub(r"\n\n+", "\n", svg))
        print(f"{b}-wordmark-line: the {b} mark's ribbon (right as in the mark, left mirrored)")


def copies():
    for b in APP:
        for shape in ("mark", "wordmark-line"):
            shutil.copyfile(f"{SVG}/{b}-{shape}.svg", f"app/assets/brand/{b}-{shape}.svg")
    for shape in ("mark", "wordmark-line"):
        shutil.copyfile(f"{SVG}/adminfuel-{shape}.svg", f"backend/public/brand/adminfuel-{shape}.svg")
    print("copied to app/assets/brand and backend/public/brand")


if __name__ == "__main__":
    common_mark_canvas()
    otf = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GEARZERO_OTF")
    if not otf:
        sys.exit("give the path to gearzero.otf (argument or GEARZERO_OTF); the font is not in the repo")
    letter_all(otf)
    mark_ribbons()
    copies()
