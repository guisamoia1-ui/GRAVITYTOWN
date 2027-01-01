"""CREATURE FORGE: corals, shells, fins and water. For the creatures of Azure Sanctum."""
import math

import numpy as np

from .forge import Chunk, Look, arr, basis, join, lerp, noise, rgb, smoothstep, unit

IVORY, LAPIS, TEAL, ROSE, FOAM, DEEP = "#E6D5B8", "#2F62A4", "#46B8B2", "#D18C89", "#7BE8D6", "#146D82"


def coral(k, at, direction, size, r, levels=3, face=(0, -1, 0), spread=34.0, kids=3, sides=6, wild=0.35):
    """An antler of coral: branches that fork in a fan which looks along `face`, with round tips. One piece."""
    out = []
    levels = max(1, levels - k.lod)
    n = max(4, sides - k.lod)
    face = unit(face)

    def grow(p, d, length, rad, left):
        side = unit(np.cross(d, face))
        mid = p + d * length * 0.55 + side * length * k.u(-0.08, 0.08) + face * length * k.u(-0.06, 0.06)
        end = p + d * length
        if left == 0:
            out.append(k.tube([p, mid, end, end + d * rad * 0.9], [rad, rad * 0.95, rad * 0.9, rad * 0.35], n, smooth=False))
            return
        out.append(k.tube([p, mid, end], [rad, rad * 0.88, rad * 0.86], n, smooth=False))
        m = kids if left > 1 or kids < 3 else 2
        for i in range(m):
            a = math.radians(spread * ((2 * i / (m - 1) - 1) if m > 1 else 0) * k.u(0.8, 1.25) + k.u(-6, 6))
            q = unit(d * math.cos(a) + side * math.sin(a) + face * k.u(-wild, wild))
            grow(end - d * rad * 0.4, q, length * k.u(0.62, 0.86), rad * 0.74, left - 1)

    grow(arr(at), unit(direction), size * 0.40, r, levels)
    return join(out)


def table(k, at, up, size, deep=0.34, ruffle=0.12, stem=0.5, sides=18):
    """A coral like a dish on a stalk, with a wavy border."""
    n = k.n(sides, 7)
    ring = [(0.12, -stem), (0.16, -stem * 0.3), (0.5, 0.02), (0.86, deep * 0.62), (1.0, deep), (0.92, deep * 0.94), (0.5, deep * 0.42), (0.0, deep * 0.26)]
    if k.lod == 2:
        ring = [ring[0], ring[2], ring[4], ring[7]]
    v, f = [], []
    w, turn = k.r.randint(4, 6), k.u(0, 6)
    for r, z in ring:
        for j in range(n):
            a = 2 * math.pi * j / n
            b = ruffle * r * r
            q = r * (1 + b * 0.8 * math.sin(w * a + turn))
            v.append((q * math.cos(a), q * math.sin(a), z + b * 0.9 * math.sin(w * a + turn + 1.2)))
    for i in range(len(ring) - 1):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            f.append((a, b, b + n, a + n))
    f.append(tuple(reversed(range(n))))
    c = Chunk(arr(v) * size, f, angle=55)
    return c.turn(basis(unit(np.cross(arr(up), (0.3, 0.9, 0.2))), up)).move(at)


def sponge(k, at, up, size, count=4):
    """Tubes that stand together, open at the top."""
    out = []
    m = basis(unit(np.cross(arr(up), (0.3, 0.9, 0.2))), up)
    for i in range(count if k.lod < 2 else 2):
        a = i * 2.4
        r, h = size * k.u(0.17, 0.26), size * k.u(0.7, 1.25)
        t = k.lathe([(r * 0.8, -size * 0.15), (r * 0.85, h * 0.4), (r, h * 0.86), (r * 1.08, h), (r * 0.72, h * 1.0), (r * 0.6, h * 0.7), (0, h * 0.62)], 8, angle=50)
        t.rot(k.u(-14, 14), k.u(-14, 14), 0).move((math.cos(a) * size * 0.26 * min(1, i), math.sin(a) * size * 0.26 * min(1, i), 0))
        out.append(t)
    return join(out).turn(m).move(at)


def shell(k, length, half, dome=0.18, thick=0.1, bend=18.0, frill=0.07, lobes=5, rows=5, cols=7, spread=62.0, growth=0.02):
    """A plate of shell from the origin along +y, face up: narrow at the root, round and scalloped at the end."""
    m, n = k.n(rows, 2), k.n(cols, 4)
    ph = k.u(0, 6.28)
    g = np.zeros((m + 1, n + 1, 3))
    A = math.radians(spread)
    wide = half / (length * math.sin(A) * 0.82)
    for i in range(m + 1):
        t = lerp(0.10, 1.0, i / m)
        for j in range(n + 1):
            q = 2 * j / n - 1
            a = q * A
            r = length * (1 - 0.24 * q * q) * (1 + (frill * math.sin(lobes * a * 1.7 + ph) * t * t if k.lod < 2 else 0)) * t
            x, y = r * math.sin(a) * wide, r * math.cos(a)
            z = dome * half * (1 - q * q) * (0.45 + 0.55 * t) + growth * half * math.sin(t * 14) * (1 if k.lod == 0 else 0)
            b = math.radians(bend) * y / length
            g[i, j] = (x, y * (1 - b * b / 6), z - y * b / 2)
    th = np.full((m + 1, n + 1), thick * half)
    c = k.sheet(g, th, 48)
    c.uv = None
    return c


def strip(k, surf, path, width, lift, thick, rows=10, cols=2, crown=0.0):
    """A band laid on a surface. `surf(s, a, lift)` gives a point, `path(t)` the (s, a) of its middle; the band is wide along s."""
    m, n = k.n(rows, 4), max(1, cols if k.lod < 2 else 1)
    g, th = np.zeros((m + 1, n + 1, 3)), np.zeros((m + 1, n + 1))
    wf = width if callable(width) else (lambda t: width * max(0.06, math.sin(math.pi * lerp(0.06, 0.94, t)) ** 0.6))
    for i in range(m + 1):
        t = i / m
        s, a = path(t)
        for j in range(n + 1):
            q = 2 * j / n - 1
            g[i, j] = surf(s + q * wf(t), a, lift + crown * (1 - q * q))
            th[i, j] = thick
    c = k.sheet(g, th, 40)
    c.uv = None
    return c


SEA = [rgb("#274F9C"), rgb("#2E7FC4"), rgb("#3FB8C2"), rgb("#8FEBDD")]


def sea(t):
    """From lapis at the root of a fin to foam at its border."""
    x = max(0.0, min(0.9999, t)) * 3
    i = int(x)
    return lerp(SEA[i], SEA[i + 1], x - i)


def fan(k, root, ends, thick, rays=8, rows=8, sub=3, bow=0.0, face=(0, 0, 1), notch=0.10, ramp=(0.0, 1.0), rib=0.05, curl=0.0):
    """A fin: a web between rays that leave `root` (a list of points, from the first ray to the last) and end at `ends`.
    Returns (web, ribs). The colour goes from lapis to foam."""
    root, ends, face = arr(root), arr(ends), unit(face)
    sub = max(1, sub - k.lod)
    n, m = (rays - 1) * sub, k.n(rows, 3)
    size = float(np.linalg.norm(ends - root.mean(axis=0), axis=1).max())
    tr, te = np.linspace(0, 1, len(root)), np.linspace(0, 1, len(ends))

    def ray(x, t):
        a = arr([np.interp(x, tr, root[:, i]) for i in range(3)])
        b = arr([np.interp(x, te, ends[:, i]) for i in range(3)])
        frac = x * (rays - 1) % 1.0
        dip = 1 - notch * math.sin(math.pi * frac) * t * t
        p = lerp(a, b, t * dip)
        return p + face * (bow * size * math.sin(math.pi * 0.8 * t) - curl * size * t * t - 0.012 * size * math.sin(math.pi * frac) * t)

    g = arr([[ray(j / n, lerp(0.0, 1.0, i / m)) for j in range(n + 1)] for i in range(m + 1)])
    th = arr([[thick * lerp(1.0, 0.22, i / m) for _ in range(n + 1)] for i in range(m + 1)])
    web = k.sheet(g, th, 70)
    c = arr([sea(lerp(ramp[0], ramp[1], i / m) + 0.03 * math.sin(j * 2.1)) * (1.0 if j % sub == 0 or sub == 1 else 0.92) for i in range(m + 1) for j in range(n + 1)])
    web.tint = np.concatenate([c, c * 0.86])
    ribs = []
    for i in range(rays if k.lod < 2 else 0):
        pts = [ray(i / (rays - 1), t) for t in np.linspace(0, 0.97, k.n(6, 3) + 1)]
        rb = k.tube(pts, np.linspace(rib * size * 0.34, rib * size * 0.07, len(pts)), 5, smooth=False)
        cc = arr([lerp(sea(0.55 * np.linalg.norm(p - pts[0]) / size + 0.45), rgb("#DFFBF4"), 0.45) for p in rb.v])
        rb.tint = cc
        ribs.append(rb)
    return web, ribs


def looks(tile=14.0, freq=0.05):
    """The family of materials of the reef."""
    def grown(p, n, c, ao, joint):  # a veil of green in what looks up, a blush in the hollows
        up = smoothstep(0.3, 0.95, n[:, 2]) * smoothstep(0.05, 0.5, noise(p, freq, 5, 3))
        c = lerp(c, rgb("#7CC9BC"), (up * 0.5)[:, None])
        return lerp(c, rgb("#C98F84"), (smoothstep(0.15, 0.6, noise(p, freq * 1.7, 11, 2)) * 0.28)[:, None])

    def wet(p, n, c, ao, joint):  # darker back, lighter belly
        return lerp(c, rgb("#3E9AA3"), (smoothstep(0.1, -0.8, n[:, 2]) * 0.45)[:, None])

    return [
        Look("Coral", "#E6CFA6", "#5E4338", "#FFF3DA", "reef", tile=tile * 1.9, ao=1.0, edge=0.55, vary=0.08, rough=0.75, paint=grown),
        Look("Lapis", LAPIS, "#12234A", "#7FB2EA", "reef", tile=tile * 1.3, ao=1.0, edge=0.6, vary=0.14, rough=0.6),
        Look("Reef", "#3FA9A6", "#0F4450", "#9CE8D9", "reef", tile=tile * 1.2, ao=1.0, edge=0.6, vary=0.12, rough=0.65),
        Look("Rose", ROSE, "#6C3540", "#F6C6BE", "reef", tile=tile, ao=0.9, edge=0.5, vary=0.12, rough=0.7),
        Look("Hide", "#1C7387", "#082B3C", "#66BFC2", "hide", tile=tile * 1.1, ao=1.0, edge=0.45, vary=0.08, rough=0.5, paint=wet),
        Look("Deep", "#16324F", "#061019", "#3C6C93", "hide", tile=tile * 0.8, ao=0.9, edge=0.5, vary=0.08, rough=0.55),
        Look("Fin", "#FFFFFF", "#8FB6C8", "#FFFFFF", "membrane", tile=tile * 1.4, ao=0.45, edge=0.0, vary=0.0, rough=0.45),
        Look("Glow", FOAM, FOAM, FOAM, None, ao=0, edge=0, vary=0, glow=2.0),
        Look("Water", "#A9E9F2", "#7ED0E4", "#FFFFFF", None, ao=0.0, edge=0.0, vary=0.05, rough=0.1, alpha=0.5),
    ]
