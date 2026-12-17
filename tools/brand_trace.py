"""Trace brand/source-png/<name>-transparent.png into brand/svg/<name>.svg.

Needs numpy only. Run from the repo root:  python tools/brand_trace.py [name ...]
then  python tools/brand_finish.py  (one canvas for the marks, one chevron shape for the wordmark lines, copies to the
app and the backend)  then  python tools/brand_variants.py  (surface variants).

Why not vtracer: its colour mode bands the gradient ribbons into dozens of flat layers, and its
binary mode wobbles on the 500px sources (stair-stepped edges, rounded corners). Instead each logo
is split into flat shapes (one palette colour each) and ribbons (one shape per colour family,
filled by a real linearGradient fitted to the source pixels). Every shape is outlined from the
alpha channel with sub-pixel marching squares, simplified (Douglas-Peucker), straight between
corners and Catmull-Rom smooth elsewhere.
"""
import colorsys
import os
import re
import struct
import sys
import zlib

import numpy as np

SRC = "brand/source-png"
OUT = "brand/svg"
SIGMA = 1.1  # alpha blur before contouring, source pixels
PAD = 3  # viewBox padding, source pixels

# Logo colours, measured from the marks and approved by the PO (brand/README.md).
PALETTE = {
    "studyfuel": {"blue": "#004AAD", "green": "#7ED957"},
    "partnerfuel": {"coral": "#FF5757", "violet": "#8C52FF"},
    "adminfuel": {"cyan": "#5CE1E6", "red": "#FF3131"},
}
TITLES = {
    "studyfuel-mark": "StudyFuel mark",
    "studyfuel-wordmark": "StudyFuel",
    "partnerfuel-mark": "PartnerFuel mark",
    "partnerfuel-wordmark": "PartnerFuel",
    "adminfuel-mark": "AdminFuel mark",
    "adminfuel-wordmark": "AdminFuel",
}


def read_png(path):
    d = open(path, "rb").read()
    pos, idat = 8, b""
    while pos < len(d):
        (n,) = struct.unpack(">I", d[pos : pos + 4])
        kind, body = d[pos + 4 : pos + 8], d[pos + 8 : pos + 8 + n]
        pos += 12 + n
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
        elif kind == b"IDAT":
            idat += body
    assert depth == 8 and interlace == 0 and ctype in (2, 6), "unsupported PNG"
    ch = 4 if ctype == 6 else 3
    raw, stride = zlib.decompress(idat), w * ch
    out, prev, p = np.zeros((h, stride), np.int32), np.zeros(stride, np.int32), 0
    for y in range(h):
        f, line = raw[p], np.frombuffer(raw[p + 1 : p + 1 + stride], np.uint8).astype(np.int32)
        p += 1 + stride
        cur = line.copy()
        if f == 2:
            cur = (line + prev) & 255
        elif f in (1, 3, 4):
            for i in range(stride):
                a = cur[i - ch] if i >= ch else 0
                b = prev[i]
                c = prev[i - ch] if i >= ch else 0
                if f == 1:
                    pr = a
                elif f == 3:
                    pr = (a + b) >> 1
                else:
                    pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                    pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                cur[i] = (cur[i] + pr) & 255
        out[y], prev = cur, cur
    a = out.astype(np.uint8).reshape(h, w, ch)
    if ch == 3:
        a = np.concatenate([a, np.full((h, w, 1), 255, np.uint8)], 2)
    return a


def label(mask):
    h, w = mask.shape
    lab, n = np.zeros((h, w), np.int32), 0
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not lab[y, x]:
                n += 1
                lab[y, x] = n
                stack = [(y, x)]
                while stack:
                    cy, cx = stack.pop()
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            ny, nx = cy + dy, cx + dx
                            if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not lab[ny, nx]:
                                lab[ny, nx] = n
                                stack.append((ny, nx))
    return lab, n


def hex2rgb(h):
    return np.array([int(h[i : i + 2], 16) for i in (1, 3, 5)], float)


def hue(rgb):
    return colorsys.rgb_to_hsv(*(np.array(rgb) / 255.0))


def hue_dist(a, b):
    d = abs(a - b)
    return min(d, 1 - d)


def contours(w, level=0.5):
    """Marching squares on a float map; returns closed loops of (x, y) in map pixel units (sub-pixel)."""
    w = np.pad(w, 1)
    h_, w_ = w.shape
    ins = w >= level
    adj = {}

    def link(a, b):
        adj.setdefault(a, []).append(b)
        adj.setdefault(b, []).append(a)

    for y in range(h_ - 1):
        for x in range(w_ - 1):
            tl, tr, br, bl = ins[y, x], ins[y, x + 1], ins[y + 1, x + 1], ins[y + 1, x]
            if tl == tr == br == bl:
                continue
            top, bottom, left, right = ("h", y, x), ("h", y + 1, x), ("v", y, x), ("v", y, x + 1)
            es = [e for e, c in ((top, tl != tr), (right, tr != br), (bottom, bl != br), (left, tl != bl)) if c]
            if len(es) == 2:
                link(*es)
            else:  # saddle: the centre value decides which corners join
                centre = (w[y, x] + w[y, x + 1] + w[y + 1, x + 1] + w[y + 1, x]) / 4 >= level
                if tl == br:
                    pairs = [(top, right), (left, bottom)] if centre else [(top, left), (right, bottom)]
                else:
                    pairs = [(top, left), (right, bottom)] if centre else [(top, right), (left, bottom)]
                for e1, e2 in pairs:
                    link(e1, e2)

    def pt(e):
        k, y, x = e
        if k == "h":
            a, b = w[y, x], w[y, x + 1]
            return (x + (level - a) / (b - a), y)
        a, b = w[y, x], w[y + 1, x]
        return (x, y + (level - a) / (b - a))

    seen, loops = set(), []
    for start in adj:
        if start in seen:
            continue
        loop, cur, prev = [], start, None
        while cur not in seen:
            seen.add(cur)
            loop.append(pt(cur))
            n1, n2 = adj[cur]
            nxt = n1 if n1 != prev and n1 not in seen else n2
            prev, cur = cur, nxt
        if len(loop) > 8:
            loops.append(np.array(loop) - 1.0)  # undo the 1px pad
    return loops


def rdp(pts, eps):
    """Ramer-Douglas-Peucker on an open polyline (numpy Nx2). Returns kept indices."""
    keep = np.zeros(len(pts), bool)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        i, j = stack.pop()
        if j <= i + 1:
            continue
        a, b = pts[i], pts[j]
        ab = b - a
        n = np.hypot(*ab)
        seg = pts[i + 1 : j] - a
        d = np.abs(seg[:, 0] * ab[1] - seg[:, 1] * ab[0]) / n if n > 1e-9 else np.hypot(seg[:, 0], seg[:, 1])
        k = int(d.argmax())
        if d[k] > eps:
            keep[i + 1 + k] = True
            stack += [(i, i + 1 + k), (i + 1 + k, j)]
    return np.nonzero(keep)[0]


def fmt(v):
    return f"{v:.2f}".rstrip("0").rstrip(".")


def loop_to_path(loop, x0, y0, eps=0.5, corner_deg=40):
    """Closed loop -> simplified outline: straight lines between corners, Catmull-Rom curves through smooth runs."""
    n0 = int(np.argmax(np.hypot(*(loop - loop[0]).T)))
    a = rdp(loop[: n0 + 1], eps)
    b = rdp(np.vstack([loop[n0:], loop[:1]]), eps)
    pts = np.vstack([loop[: n0 + 1][a][:-1], np.vstack([loop[n0:], loop[:1]])[b][:-1]])
    n = len(pts)
    if n < 3:
        return ""
    pts = pts + [x0, y0]
    prv, nxt = np.roll(pts, 1, 0), np.roll(pts, -1, 0)
    v1, v2 = pts - prv, nxt - pts
    cosang = (v1 * v2).sum(1) / (np.hypot(*v1.T) * np.hypot(*v2.T) + 1e-9)
    corner = cosang < np.cos(np.deg2rad(corner_deg))
    tan = (nxt - prv) / 6.0
    out = [f"M{fmt(pts[0][0])} {fmt(pts[0][1])}"]
    for i in range(n):
        j = (i + 1) % n
        if corner[i] and corner[j]:
            out.append(f"L{fmt(pts[j][0])} {fmt(pts[j][1])}")
            continue
        c1 = pts[i] if corner[i] else pts[i] + tan[i]
        c2 = pts[j] if corner[j] else pts[j] - tan[j]
        out.append("C" + " ".join(fmt(v) for v in (*c1, *c2, *pts[j])))
    return "".join(out) + "Z"


def gauss(m, sigma):
    """Separable gaussian blur. The sources have aliased alpha edges; contouring the raw alpha follows the stair steps."""
    r = int(np.ceil(3 * sigma))
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2)
    k /= k.sum()
    for ax in (0, 1):
        pad = np.pad(m, [(r, r) if i == ax else (0, 0) for i in (0, 1)], mode="constant")
        m = sum(k[i] * np.take(pad, range(i, i + m.shape[ax]), axis=ax) for i in range(2 * r + 1))
    return m


def trace_mask(weight, x0, y0, sigma=SIGMA, eps=0.5):
    """weight: float HxW map in 0..1 (source pixels). Returns one path 'd' in source coordinates."""
    ys, xs = np.nonzero(weight > 0)
    if not len(ys):
        return ""
    cy0, cx0 = ys.min(), xs.min()
    crop = gauss(np.pad(weight[cy0 : ys.max() + 1, cx0 : xs.max() + 1], 3), sigma)
    cy0, cx0 = cy0 - 3, cx0 - 3
    d = ""
    for lp in contours(crop):
        d += loop_to_path(lp + 0.5, cx0 + x0, cy0 + y0, eps=eps)
    return d


def fit_gradient(xs, ys, rgb, alpha, gid):
    """Fit a linear gradient (3 stops) to scattered pixels. Returns (<linearGradient> markup, id)."""
    best = None
    for deg in range(0, 180, 6):
        t = np.deg2rad(deg)
        proj = xs * np.cos(t) + ys * np.sin(t)
        edges = np.linspace(proj.min(), proj.max() + 1e-6, 7)
        bi = np.clip(np.digitize(proj, edges) - 1, 0, 5)
        feat = np.concatenate([rgb, alpha[:, None]], 1)
        var = sum(feat[bi == k].var(0).sum() * (bi == k).sum() for k in range(6) if (bi == k).any())
        if best is None or var < best[0]:
            best = (var, t, proj, edges, bi)
    _, t, proj, edges, bi = best
    stops = []
    for k, off in ((0, 0.0), (2, 0.5), (5, 1.0)):
        sel = bi == k if (bi == k).sum() >= 4 else bi == min(k + 1, 5)
        if sel.sum() < 4:
            sel = np.ones_like(bi, bool)
        a_body = np.percentile(alpha[sel], 75)
        body = sel & (alpha >= 0.6 * a_body)
        c = np.median(rgb[body], 0)
        stops.append((off, "#%02X%02X%02X" % tuple(int(round(v)) for v in c), round(float(a_body), 2)))
    cx, cy = xs.mean(), ys.mean()
    p = (xs - cx) * np.cos(t) + (ys - cy) * np.sin(t)
    x1, y1 = cx + np.cos(t) * p.min(), cy + np.sin(t) * p.min()
    x2, y2 = cx + np.cos(t) * p.max(), cy + np.sin(t) * p.max()
    st = "".join(
        f'<stop offset="{o:g}" stop-color="{c}"' + (f' stop-opacity="{a:g}"' if a < 0.98 else "") + "/>"
        for o, c, a in stops
    )
    return (
        f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}">{st}</linearGradient>'
    )


def convert(name, icon=False, out=None):
    """icon=True: drop the small STUDYFUEL-style label row (marks: no text under the letters; wordmarks: the one-line logo).
    out: output file name without extension (default: name)."""
    brand = name.split("-")[0]
    a = read_png(f"{SRC}/{name}-transparent.png")
    alpha = a[..., 3].astype(float) / 255
    rgb = a[..., :3].astype(float)
    anchors = {k: hex2rgb(v) for k, v in PALETTE[brand].items()}
    ahue = {k: hue(v)[0] for k, v in anchors.items()}

    body = alpha > 0.08
    lab, n = label(body)
    if icon:
        rows = [np.nonzero(lab == i)[0] for i in range(1, n + 1)]
        tall_bottom = max(yy.max() for yy in rows if np.ptp(yy) >= 30)  # letters and ribbons
        # the small label row: from y=300 down on a mark, below the letters and ribbons on a wordmark
        from_y = tall_bottom - 5 if "wordmark" in name else 300
        for i, yy in enumerate(rows, 1):
            if yy.min() >= from_y and np.ptp(yy) < 30:
                body &= lab != i
                lab = np.where(lab == i, 0, lab)
    ys, xs = np.nonzero(body)
    bx0, by0, bx1, by1 = xs.min() - PAD, ys.min() - PAD, xs.max() + PAD + 1, ys.max() + PAD + 1

    # per-pixel class by nearest anchor colour (flat shapes)
    names = list(anchors)
    dist = np.stack([np.linalg.norm(rgb - anchors[k], axis=2) for k in names], 0)
    cls_flat = dist.argmin(0)
    far = dist.min(0) > 55

    defs, shapes, gid = [], [], 0
    for i in range(1, n + 1):
        comp = lab == i
        if comp.sum() < 30:
            continue
        opaque = comp & (alpha > 0.9)
        is_ribbon = opaque.sum() == 0 or (far & opaque).sum() > 0.12 * opaque.sum()
        if not is_ribbon:
            for k, nm in enumerate(names):
                m = comp & (cls_flat == k)
                if m.sum() < 25:
                    continue
                small = np.ptp(np.nonzero(comp)[0]) < 30  # the sub-labels: 12px letters, blur would close their counters
                d = trace_mask(np.where(m, alpha, 0.0), 0, 0, sigma=0.6 if small else SIGMA, eps=0.3 if small else 0.5)
                if d:
                    shapes.append(f'<path fill-rule="evenodd" fill="{PALETTE[brand][nm]}" d="{d}"/>')
            continue
        # ribbon: classify by hue, low-saturation pixels inherit from neighbours
        cls = np.full(comp.shape, -1)
        for y, x in zip(*np.nonzero(comp)):
            h, s, v = colorsys.rgb_to_hsv(*(rgb[y, x] / 255))
            if s > 0.12 and alpha[y, x] > 0.15:
                cls[y, x] = min(range(len(names)), key=lambda k: hue_dist(h, ahue[names[k]]))
        if (cls >= 0).sum() == 0:
            cls[comp] = 0  # dash line: grey, one class
        for _ in range(12):
            unk = comp & (cls < 0)
            if not unk.any():
                break
            pad = np.pad(cls, 1, constant_values=-1)
            nb = np.stack([pad[1 + dy : pad.shape[0] - 1 + dy, 1 + dx : pad.shape[1] - 1 + dx] for dy in (-1, 0, 1) for dx in (-1, 0, 1)])
            cand = nb.max(0)
            cls = np.where(unk & (cand >= 0), cand, cls)
        for k in range(len(names)):
            m = comp & (cls == k)
            if m.sum() < 30:
                continue
            gid += 1
            g = f"{brand[0]}{'m' if 'mark' in name else 'w'}{gid}"
            yy, xx = np.nonzero(m)
            defs.append(fit_gradient(xx.astype(float) + 0.5, yy.astype(float) + 0.5, rgb[yy, xx], alpha[yy, xx], g))
            d = trace_mask(np.where(m, np.maximum(alpha, 0.55), 0.0), 0, 0, sigma=0.55)  # keep the hairline gaps between stripes
            if not d:
                defs.pop()
                continue
            shapes.append(f'<path fill-rule="evenodd" fill="url(#{g})" d="{d}"/>')
    w, h = bx1 - bx0, by1 - by0
    svg = (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{bx0} {by0} {w} {h}" role="img">\n'
        f"<title>{TITLES[name]}</title>\n"
        + ("<defs>\n" + "\n".join(defs) + "\n</defs>\n" if defs else "")
        + "\n".join(shapes)
        + "\n</svg>\n"
    )
    name = out or name
    open(f"{OUT}/{name}.svg", "w", encoding="utf-8").write(svg)
    print(name, len(svg), "bytes,", len(shapes), "paths,", len(defs), "gradients")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or [f"{b}-{k}" for b in PALETTE for k in ("mark", "wordmark")]
    for nm in names:
        if nm.endswith("-mark"):  # marks never carry the small label: letters and ribbon only
            convert(nm, icon=True)
        else:  # the wordmark (two lines) and the one-line logo
            convert(nm)
            convert(nm, icon=True, out=nm + "-line")
