"""GT_B04_DUNE_BASTION: a walking fortress of sandstone, 24 H tall and 38 H long, that sleeps as the wall of a canyon.

The visitor stands at its left side (+x): asleep it is a relief of the cliff behind it. Its front is -y as always."""
import math

import numpy as np

from ..beast import Beast, gem
from ..dune import axle, beam, frieze, limb, looks as dune_looks, put, shape, slab, tier
from ..forge import arr, basis, curve, euler, lerp, smoothstep, unit
from ..motion import both, merge, track

SEED = 404
REACH = 9.0
# hip, knee, ankle of the left side, how stout, where the foot points
LEG = {"F": ((24, -26, 72), (44.5, -41, 69), (43.5, -56, 14), 1.2, (0.25, -1, 0)),
       "M": ((26, 11, 68), (46.5, 13, 73), (49.5, 17, 13), 1.0, (0.85, -0.5, 0)),
       "B": ((22, 43, 66), (41, 60, 68), (45, 72, 13), 1.02, (0.6, 0.8, 0))}


def bend(n, s):
    h, k, a = (arr(p) * (s, 1, 1) for p in LEG[n][:3])
    d = unit(a - h)
    return tuple(unit((k - h) - d * np.dot(k - h, d)))


LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=bend(n, s)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}
# ---- the shields: curves of the outer and of the inner border, (out, up) from the elbow
OUTER = curve([(-8, -66), (8, -50), (16, -25), (17, 2), (9, 28), (-8, 48)], 8)
INNER = curve([(-8, -66), (-22, -50), (-30, -25), (-31, 2), (-25, 26), (-8, 48)], 8)
HOLD = arr((42, -45, 67))  # where the left one hangs
FACE = unit((0.80, -0.58, 0.10))  # where it looks
UPV = unit(arr((-0.16, 0, 1)) - FACE * np.dot(FACE, (-0.16, 0, 1)))
OUTV = np.cross(UPV, FACE)  # outwards and back: the round border is the outer line seen from the front
if OUTV[0] < 0:
    OUTV = -OUTV

WALL = -66.0  # the face of the canyon wall, at the right side of the creature
LEDGES = (-79.5, -26.5, 26.5, 79.5)
DEN = arr((-119, 0, -26))

def looks():
    return dune_looks()


def border(c, t):
    q = np.linspace(0, 1, len(c))
    return arr([np.interp(t, q, c[:, 0]), np.interp(t, q, c[:, 1])])


def on_shield(t, s, w=0.0, size=1.0):
    """A point of the left shield: t from the lower to the upper tip, s from the arm to the far border, w off the face."""
    u, v = lerp(border(INNER, t), border(OUTER, t), s) * size
    b = 7.0 * (1 - ((min(1.1, max(-0.1, s)) - 0.45) / 0.6) ** 2)
    return HOLD + OUTV * u + UPV * v + FACE * (w + b + 12)


def shield(k, size, cells, chipped):
    """Parts of a shield by look, in the place of the left one."""
    S = lambda t, s, w=0.0: on_shield(t, s, w, size)
    o = {"Sand": [], "Copper": [], "Sun": [], "Joint": [], "seam": []}
    n = 8
    ts = np.linspace(0.0, 1.0, n + 1)
    for i in range(n):  # the broad border that takes the blows
        a, b = ts[i] + 0.0015, ts[i + 1] - 0.0015
        out = 1.06 + k.u(-0.01, 0.02) - (0.10 if i in chipped else 0)
        pts = [S(t, s, w) for t in (a, b) for s, w in ((0.82, 3.0), (0.82, -3.0), (out, 2.6), (out, -3.4))] + [S(lerp(a, b, q), 0.94, 5.6 + k.u(-0.5, 0.5)) for q in (0.2, 0.8)]
        o["Sand"].append(k.stone(pts, 0.5))
    m = 6
    ts = np.linspace(0.0, 1.0, m + 1)
    for i in range(m):  # the inner border, copper
        a, b = ts[i] + 0.0015, ts[i + 1] - 0.0015
        o["Copper"].append(k.stone([S(t, s, w) for t in (a, b) for s, w in ((-0.06, 1.6), (-0.06, -3.0), (0.13, 3.2), (0.13, -2.6))] + [S(lerp(a, b, q), 0.04, 4.6) for q in (0.2, 0.8)], 0.4))
    o["Copper"].append(k.tube([S(t, 0.80, 2.6) for t in np.linspace(0.05, 0.95, k.n(18, 6))], 1.15, 4, smooth=False))
    slant = lambda s: 0.13 * s ** 1.4
    for a, b in zip(cells, cells[1:]):
        rows, cols = k.n(5, 2), k.n(5, 2)
        g = np.zeros((rows + 1, cols + 1, 3))
        for i in range(rows + 1):
            for j in range(cols + 1):
                s = lerp(0.12, 0.84, j / cols)
                g[i, j] = S(min(0.985, max(0.02, lerp(a + 0.006, b - 0.006, i / rows) + slant(s) - 0.06)), s, 1.4 + 1.3 * math.sin(math.pi * i / rows) * math.sin(math.pi * j / cols))
        o["Sun"].append(k.sheet(g, 1.8, 40))
    for a in cells[1:-1]:
        o["Copper"].append(k.tube([S(a + 0.012 + slant(s) - 0.06, s, 2.2) for s in np.linspace(0.13, 0.83, k.n(7, 3))], 0.9, 4, smooth=False))
        o["seam"].append(k.tube([S(a + slant(s) - 0.06, s, 1.7) for s in np.linspace(0.13, 0.83, k.n(7, 3))], 0.5, 4, smooth=False))
    g = np.array([[S(t, s, -1.8) for s in np.linspace(0.02, 0.96, 4)] for t in np.linspace(0.05, 0.95, k.n(12, 5))])
    o["Joint"].append(k.sheet(g, 1.4, 40))
    if k.lod < 2:  # its back is seen from the other side: ribs of copper and a spine of stone
        for t in np.linspace(0.14, 0.86, 7 if k.lod == 0 else 5):
            o["Copper"].append(k.tube([S(t + 0.02 * s, s, -3.0) for s in np.linspace(0.08, 0.90, k.n(6, 3))], 1.3, 4, smooth=False))
        for a, b in ((0.16, 0.40), (0.415, 0.62), (0.635, 0.84)):
            o["Sand"].append(k.stone([S(t, s, w) for t, e in ((a, 0.0), (b, 0.02)) for s, w in ((0.28 + e, -2.4), (0.60 - e, -2.4), (0.34 + e, -6.2), (0.54 - e, -6.2))], 0.45))
    if k.lod == 0:  # studs along the copper border
        for t in np.linspace(0.10, 0.90, 13):
            o["Joint"].append(gem(k, [(S(t, 0.035, 2.6), 1.7, 1.7), (S(t, 0.035, 4.5), 1.2, 1.2)], 6, 0.2))
    for t, r in ((0.32, 3.6), (0.56, 4.2), (0.74, 3.2)):  # arms of the bracket
        o["Copper"].append(beam(k, HOLD + FACE * 1.5, S(t, 0.42, -3.0), r * 1.5, r, FACE, 0.3))
    o["Joint"].append(k.ball(6.6 * size, 12, HOLD))
    return o


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 20, 67))
    c.joint("Torso", "Pelvis", (0, 4, 69))
    c.joint("Neck", "Torso", (0, -38, 70))
    c.joint("Head", "Neck", (0, -48, 69))
    c.joint("Keel1", "Pelvis", (0, 58, 68))
    c.joint("Keel2", "Keel1", (0, 77, 60))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, parent in (("F", "Torso"), ("M", "Pelvis"), ("B", "Pelvis")):
            for i in range(3):
                c.joint(f"{n}{i + 1}{x}", parent if i == 0 else f"{n}{i}{x}", arr(LEG[n][i]) * (s, 1, 1))
        c.joint("Shield" + x, "F1" + x, HOLD * (s, 1, 1))
        c.joint("Door" + x, "Head", (s * 15, -67, 74))
    TIERS = [((0, 4, 87), (30, 25), (47, 38), 10.0), ((0, 7.5, 97), (24, 20), (38, 31), 9.0), ((0, 11, 106), (19, 15), (30, 24), 8.0), ((0, 14, 113.5), (14, 11), (22, 18), 7.0)]
    for i, (at, *_) in enumerate(TIERS):
        c.joint(f"Tier{i + 1}", "Torso" if i == 0 else f"Tier{i}", at)

    for i, y in enumerate(LEDGES):
        c.joint(f"Ledge{i + 1}", "Root", (WALL + 3.5, y, 101))
    c.joint("Shade", "Root", (WALL + 9.5, 14, 2))

    def mid(joint, look, *ch, **kw):  # the same piece on both sides of one joint
        for q in ch:
            c.add(joint, look, q, q.mirror(), **kw)

    def pair(joint, look, *ch, **kw):  # the same piece on the joints of both sides
        for q in ch:
            c.add(joint + "_L", look, q, **kw)
            c.add(joint + "_R", look, q.mirror(), **kw)

    # ---- the trunk, smoked stone under everything
    c.add("Torso", "Joint", gem(k, [((0, -47, 67), 11, 11), ((0, -32, 69), 22, 15), ((0, -6, 69), 25, 17), ((0, 16, 69), 22, 15)], 12, 0.8))
    c.add("Pelvis", "Joint", gem(k, [((0, 8, 69), 23, 16), ((0, 30, 68), 23, 15), ((0, 50, 66), 17, 12), ((0, 66, 63), 9, 7)], 12, 0.8))
    # ---- the roof: overlapping slabs, from the tail to the head
    for j, y, z, w, l, slope, off in (("Pelvis", 60, 74, 25, 30, -0.42, 11.5), ("Pelvis", 38, 82.5, 29, 32, -0.24, 14), ("Torso", -20, 86.5, 30, 34, 0.10, 14.5)):
        mid(j, "Sand", put(slab(k, shape(w, l), 7.5, 0.86, 0.5), (off, y, z), (0.52, -slope * 0.9, 0.86), (-0.06, 1, slope)))
        mid(j, "Sand", put(slab(k, shape(w * 0.95, l * 0.92), 7, 0.84, 0.5), (off + w * 0.55, y + 3, z - 11), (0.93, 0, 0.34), (0, 1, slope)))
        mid(j, "Joint", put(slab(k, shape(w * 0.9, l * 0.9), 4, 0.9, 0), (off - 1, y, z - 3.5), (0.52, 0, 0.86), (0, 1, slope)), until=1)
        mid(j, "Copper", put(slab(k, shape(w * 1.06, l * 1.05), 4.4, 0.9, 0.35), (off, y + 1.5, z - 3.2), (0.52, -slope * 0.9, 0.86), (-0.06, 1, slope)), until=1)
        mid(j, "Glow", *frieze(k, [arr(p) + (off, y, z) for p in ((-3, -l * 0.24, 4.9), (4, -l * 0.10, 1.4), (2, l * 0.12, 1.9), (8, l * 0.30, -3.2))], (0.52, 0, 0.86), 0.7, 1.6), part="seam", until=1)
    for j, y, z, l, h, t in (("Pelvis", 43, 88.5, 40, 8.5, -0.30), ("Pelvis", 24, 92, 34, 9.5, -0.12)):  # the crest
        c.add(j, "Sand", k.plate(l, h, 4.2, 4, bend=6, rows=6, cross=0.2, edge=0.7).turn(basis((0, 1, t), (0, 0, 1))).move((0, y - l * 0.45, z)))
    c.add("Torso", "Sand", put(slab(k, [(-19, -13), (19, -13), (22, 4), (12, 14), (-12, 14), (-22, 4)], 9, 0.8, 0.5), (0, -31, 88), (0, -0.28, 1), (0, 1, 0.28)))
    c.add("Torso", "Copper", put(slab(k, [(-20, -18), (20, -18), (23, 12), (-23, 12)], 5, 0.9, 0.4), (0, 4, 84.5), (0, 0, 1), (0, 1, 0)))
    for q in (-1, 1):
        mid("Torso", "Sand", put(slab(k, shape(26, 15), 7, 0.82, 0.5), (23.5, 4 + q * 11, 84), (0.72, 0, 0.7), (0, 1, 0)), until=1)
    # ---- flanks and belly
    for j, y, z, w, h in (("Torso", -8, 62, 22, 22), ("Pelvis", 27, 61, 22, 20), ("Pelvis", 55, 58, 16, 14)):
        mid(j, "Sand", put(slab(k, shape(w, h), 6, 0.84, 0.4), (22.5 if y < 50 else 15, y, z), (1, 0, -0.22)))
        mid(j, "Copper", put(slab(k, shape(w * 1.05, h * 0.5), 4, 0.9, 0.3), (21 if y < 50 else 14, y, z - h * 0.42), (0.86, 0, -0.5)), until=1)
    for j, y, z, w, l in (("Torso", -32, 53.5, 28, 22), ("Torso", -10, 51.5, 33, 24), ("Pelvis", 14, 52, 33, 24), ("Pelvis", 37, 53, 28, 24)):
        c.add(j, "Sand", put(slab(k, shape(w, l), 6, 0.84, 0.4), (0, y, z), (0, -0.05, -1), (0, 1, 0)))
        mid(j, "Glow", beam(k, (4, y + l * 0.52, z - 1.0), (w * 0.44, y + l * 0.52, z + 2.5), 1.2, 1.2), part="seam", until=1)
    # ---- two courses of masonry between the roof and the flanks, and a lit line over the belly
    if k.lod < 2:
        for j, y0, y1, z, n in (("Torso", -24, 8, 74, 5), ("Torso", -20, 6, 67.5, 4), ("Pelvis", 14, 56, 73, 6), ("Pelvis", 16, 52, 66.5, 5)):
            for i in range(n):
                a, b = lerp(y0, y1, i / n) + 0.35, lerp(y0, y1, (i + 1) / n) - 0.35
                x = 25.5 - max(0, (a + b) / 2 - 36) * 0.34 + k.u(-0.6, 0.8) + (74 - z) * 0.10
                mid(j, "Sand" if (i + int(z)) % 4 else "Copper", k.box((5, b - a, 5.9), 0.45, (x - 2.5, (a + b) / 2, z), (0.9, 0.96)), until=1)
        for j, a, b in (("Torso", (26, -22, 65.5), (26.5, 6, 65.5)), ("Pelvis", (26, 15, 65.0), (20.5, 52, 64.5))):
            mid(j, "Glow", beam(k, a, b, 0.9, 1.0), part="seam", until=1)
    # ---- the sun glass on its back
    for i, (at, lo, hi, h) in enumerate(TIERS):
        g, cu = tier(k, lo, hi, h, 2.5 - 0.3 * i)
        m = euler(-3 * (i + 1), 0, 0)
        c.add(f"Tier{i + 1}", "Sun", g.turn(m).move(at))
        for n, q in enumerate(cu):
            c.add(f"Tier{i + 1}", "Copper", q.turn(m).move(at), until=2 if n < 4 else 1)
        for s in (1, -1):  # a line of light inside each tray
            a, b = arr((s * lo[0] * 0.20, -lo[1] * 0.5 - 0.4, 1.0)), arr((s * hi[0] * 0.30, -hi[1] * 0.475 - 0.3, h * 0.84))
            c.add(f"Tier{i + 1}", "Glow", beam(k, a, b, 0.55, 0.8).turn(m).move(at), part="seam", until=1)
    # ---- the keel behind
    for j, y, z, l, h, t in (("Keel1", 52, 77, 40, 13, -0.46), ("Keel2", 70, 66, 32, 10, -0.55)):
        c.add(j, "Sand", k.plate(l, h, 5, 5, bend=8, rows=6, cross=0.25, edge=0.9).turn(basis((0, 1, t), (0, 0, 1))).move((0, y, z)))
        mid(j, "Sand", k.plate(l * 0.84, h * 0.6, 3.5, 4, bend=10, rows=5, cross=0.2, edge=0.7).turn(basis((0.16, 1, t - 0.1), (0.62, 0, 0.8))).move((h * 0.72, y + 1, z - 4.5)))
        c.add(j, "Joint", gem(k, [((0, y + 6, z - 8), h * 0.6, 5), ((0, y + l * 0.6, z - 8 - l * 0.30), h * 0.36, 3)], 7, 0.3), until=1)
        mid(j, "Glow", beam(k, (h * 0.34, y + 7, z - 1.2), (h * 0.24, y + l * 0.68, z - l * 0.37), 0.8, 1.4), part="seam", until=1)
    # ---- shoulders
    for at, n, w, l in (((27, -30, 85), (0.58, -0.30, 0.78), 30, 27), ((35, -34, 77), (0.86, -0.34, 0.38), 25, 24)):
        mid("Torso", "Sand", put(slab(k, shape(w, l, 0.34), 9, 0.8, 0.55), at, n, (-0.5, -0.2, 1)))
    mid("Torso", "Copper", put(slab(k, shape(33, 30, 0.34), 5, 0.9, 0.4), (25.6, -29.2, 82.6), (0.58, -0.30, 0.78), (-0.5, -0.2, 1)), until=1)
    mid("Torso", "Glow", *frieze(k, [(22, -41, 86.6), (27, -36, 88.4), (31, -37, 85.2), (36, -29, 84.0)], (0.58, -0.3, 0.78), 0.8, 1.4), part="seam", until=1)
    mid("Torso", "Copper", put(slab(k, shape(26, 16, 0.3), 5, 0.88, 0.4), (30, -33, 77), (0.8, -0.5, 0.3), (-0.3, -0.2, 1)), until=1)

    # ---- six legs
    for n, (A, B, W, f, d) in LEG.items():
        A, B, W = arr(A), arr(B), arr(W)
        hinge = unit(np.cross(B - A, W - B))
        pair(n + "1", "Joint", k.ball(9.5 * f, 12, A))
        pair(n + "1", "Copper", k.ring(8.6 * f, [(-1.4, -2.2), (1.2, -2.2), (2.0, -1.0), (2.0, 1.0), (1.2, 2.2), (-1.4, 2.2)], sides=12).turn(basis(unit(B - A))).move(lerp(A, B, 0.34)), until=1)
        pair(n + "1", "Sand", limb(k, A, B, 10.2 * f, 9.0 * f, (0.34, 0.86), 0.95, turn=20))
        up = unit(arr(LEG[n][1]) - lerp(A, W, 0.3))
        pair(n + "1", "Sand", put(slab(k, shape(17 * f, 19 * f, 0.34), 6.5 * f, 0.78, 0.45), lerp(A, B, 0.62) + up * 8.4 * f, up, unit(B - A)), until=1)
        pair(n + "2", "Copper", axle(k, B, hinge, 7.2 * f, 7.4 * f))
        pair(n + "2", "Joint", axle(k, B, hinge, 4.4 * f, 8.8 * f, 8), until=1)
        pair(n + "2", "Sand", put(slab(k, shape(15 * f, 17 * f, 0.36), 6 * f, 0.72, 0.4), B + unit(up + (d[0] * 0.5, d[1] * 0.5, 0)) * 8.0 * f, unit(up + (d[0] * 0.5, d[1] * 0.5, 0)), (0, 0, 1)))
        pair(n + "2", "Joint", gem(k, [(B, 6 * f, 6 * f), (lerp(B, W, 0.5), 6.2 * f, 6.2 * f), (W, 6 * f, 6 * f)], 8, 0.3))
        front = unit(arr((d[0], d[1], 0)) + 0.35 * up)
        m0, m1 = lerp(B, W, 0.08), lerp(B, W, 0.50)
        pair(n + "2", "Sand", gem(k, [(m0, 7.5 * f, 7.5 * f), (lerp(m0, m1, 0.25), 9.8 * f, 9.6 * f), (lerp(m0, m1, 0.8), 10.6 * f, 10.2 * f), (m1, 9.0 * f, 8.8 * f)], 7, 0.45, 12, front))
        m0, m1 = lerp(B, W, 0.50), lerp(B, W, 0.90)
        pair(n + "2", "Sand", gem(k, [(m0, 8.0 * f, 7.8 * f), (lerp(m0, m1, 0.3), 9.2 * f, 9.0 * f), (m1, 7.0 * f, 6.8 * f)], 7, 0.4, 30, front))
        pair(n + "2", "Sand", put(slab(k, [(-7 * f, 11 * f), (7 * f, 11 * f), (8.5 * f, 2 * f), (4 * f, -13 * f), (-4 * f, -13 * f), (-8.5 * f, 2 * f)], 5 * f, 0.76, 0.4), lerp(B, W, 0.36) + front * 9.6 * f, front, unit(B - W)))
        pair(n + "2", "Copper", put(slab(k, [(-6 * f, 7 * f), (6 * f, 7 * f), (0, -11 * f)], 4.5 * f, 0.8, 0.3), lerp(B, W, 0.80) + front * 7.4 * f, front, unit(B - W)), until=1)
        for q in (-1, 1):
            e = lerp(B, W, 0.495) + np.cross(front, unit(B - W)) * q * 7.0 * f
            pair(n + "2", "Glow", beam(k, e + front * 3.5 * f, e - front * 5 * f, 1.1, 1.6), part="seam", until=1)
        side = np.cross(front, unit(B - W))
        for q in (-1, 1):
            pair(n + "2", "Sand", put(slab(k, shape(11 * f, 22 * f, 0.34), 4 * f, 0.78, 0.35), lerp(B, W, 0.30) + side * q * 9.4 * f - front * 1.5 * f, side * q, unit(B - W)), until=1)
            pair(n + "2", "Copper", put(slab(k, shape(8 * f, 13 * f, 0.34), 3.4 * f, 0.78, 0.3), lerp(B, W, 0.70) + side * q * 8.0 * f, side * q, unit(B - W)), until=0)
            pair(n + "1", "Copper", put(slab(k, shape(11 * f, 12 * f, 0.34), 3.4 * f, 0.8, 0.3), lerp(A, B, 0.58) + np.cross(up, unit(B - A)) * q * 8.6 * f, np.cross(up, unit(B - A)) * q, unit(B - A)), until=1)
        if k.lod < 2:
            for q in (-1, 1):
                a, b = lerp(B, W, 0.16) - front * 7.5 * f + side * q * 4.4 * f, lerp(B, W, 0.94) - front * 5.6 * f + side * q * 3.0 * f
                pair(n + "2", "Joint", k.tube([a, b], 1.25 * f, 6), until=0)
                pair(n + "2", "Copper", k.tube([a, lerp(a, b, 0.55)], 2.0 * f, 7), until=1)
            for u in (0.30, 0.86):
                pair(n + "1", "Copper", k.ring((9.9 if u < 0.5 else 9.2) * f, [(-1.0, -1.2), (0.6, -1.2), (1.1, 0), (0.6, 1.2), (-1.0, 1.2)], sides=10).turn(basis(unit(B - A))).move(lerp(A, B, u)), until=0)
        # the foot: a heel and four blocks
        h = basis((d[0], d[1], 0), (0, 0, 1))
        g = arr((W[0], W[1], 0))
        pair(n + "3", "Joint", k.ball(6.4 * f, 10, W), until=1)
        pair(n + "3", "Copper", gem(k, [(W + (0, 0, 5 * f), 5.5 * f, 5.5 * f), (W + (0, 0, -1), 8.4 * f, 8.4 * f), (W + (0, 0, -6 * f), 9.2 * f, 9.2 * f)], 8, 0.4, 0, (0, 1, 0)))
        pair(n + "3", "Sand", k.box((20 * f, 17 * f, 10.5 * f), 0.6, (0, 1.5 * f, 0), 0.70).turn(h).move(g))
        for i, a in enumerate((-48, -16, 16, 48)):
            q = h @ euler(0, 0, -a)
            pair(n + "3", "Sand", k.box((8.8 * f, 14 * f, (8.2 if i in (1, 2) else 7.2) * f), 0.55, (0, 0, 0), (0.62, 0.66), (0, -1.6 * f)).move((0, 9.5 * f, 0)).turn(q).move(g))
            pair(n + "3", "Copper", k.box((5.2 * f, 5 * f, 3.4 * f), 0.4, (0, 0, 0), (0.6, 0.5), (0, -0.6 * f)).move((0, 16.4 * f, 0)).turn(q).move(g), until=1)

    # ---- shields: kin, not twins
    L = shield(k, 1.0, (0.10, 0.27, 0.44, 0.61, 0.79, 0.95), (4,))
    R = shield(k, 0.90, (0.12, 0.33, 0.55, 0.76, 0.95), (1, 6, 7))
    for parts, x in ((L, "_L"), (R, "_R")):
        for look, ch in parts.items():
            for q in ch:
                q = q if x == "_L" else q.mirror()
                c.add("Shield" + x, "Glow" if look == "seam" else look, q, part="seam" if look == "seam" else None)

    # ---- the head: a kite of stone around a triangle of sun
    o = arr((0, -54, 69))
    grow = lambda q: q.scale(1.2, o)
    c.add("Neck", "Joint", gem(k, [((0, -34, 70), 15, 14), ((0, -46, 69), 12, 13), ((0, -52, 69), 10, 12)], 9, 0.5))
    c.add("Head", "Joint", grow(k.stone([o + p for p in ((-15, 2, 8), (15, 2, 8), (0, 2, -22), (-12, -4, 10), (12, -4, 10), (0, -6, -18), (0, 2, 22), (0, -4, 18))], 0.5)))
    O = {"top": (0, -3, 30), "side": (20, -1, 9), "low": (0, -9, -27)}
    I = {"top": (0, -8, 17), "side": (13, -8, 9), "low": (0, -12, -16)}
    hood = [O["top"], O["side"], I["top"], I["side"], (0, -16, 18), (9, -14, 12), (3, 5, 27), (18, 5, 12)]
    mid("Head", "Sand", grow(k.stone([o + p for p in hood], 0.6)))
    cheek = [O["side"], O["low"], (14, -9, 7), (1.5, -13, -17), (13, -14, 2), (4, -17, -13), (17, 4, 7), (2, 1, -24)]
    mid("Head", "Sand", grow(k.stone([o + p for p in cheek], 0.6)))
    mid("Head", "Sand", grow(put(slab(k, [(-6, -14), (5, -12), (8, 4), (2, 17), (-6, 8)], 6, 0.76, 0.45), o + (13, 3, 23), (0.5, -0.4, 0.75), (0.35, 0.5, 0.8))))  # horns of the crown
    c.add("Head", "Copper", grow(put(slab(k, [(-5, -9), (5, -9), (7, 2), (0, 13), (-7, 2)], 6, 0.72, 0.4), o + (0, -5.5, 24.5), (0, -0.75, 0.66), (0, 0.6, 0.8))))
    mid("Head", "Copper", grow(beam(k, o + (18.6, -4.4, 7.5), o + (1.2, -13.6, -23.5), 2.0, 2.2, (0.5, -1, 0), 0.3)), until=1)
    mid("Head", "Glow", grow(beam(k, o + (17.5, -7.6, 4.0), o + (7.4, -14.6, -11.0), 0.7, 0.9, (0.5, -1, 0), 0)), part="seam", until=1)
    mid("Head", "Sand", grow(put(slab(k, shape(9, 15, 0.34), 4, 0.8, 0.35), o + (18.5, 3, 10), (0.9, -0.3, 0.3), (-0.25, 0.2, 1))), until=1)
    for s, x in ((1, "_L"), (-1, "_R")):
        # eyes: two bars of a V, deep under the hood
        a, b = o + (s * 3.0, -15.2, 7.2), o + (s * 11.4, -13.0, 11.6)
        c.add("Head", "Glow", grow(k.stone([a + (0, 0, -1.5), a + (0, 0, 1.4), b + (0, 0, -1.0), b + (s * 1.2, 0.4, 1.3), (a + b) / 2 + (0, -1.2, 0.2), (a + b) / 2 + (0, 2, 0)], 0)), part="eye")
        # the doors of the core
        h = lambda p: arr((s * p[0], p[1], p[2])) + o
        c.add("Door" + x, "Copper", grow(k.stone([h(p) for p in ((0.5, -16.2, 5.2), (12.6, -13.6, 5.2), (0.5, -16.6, -13.5), (0.5, -13.4, 5.2), (12.6, -11.4, 5.2), (0.5, -13.6, -13.5), (4.5, -18.4, -0.5))], 0.35)))
        c.add("Door" + x, "Sand", grow(k.stone([h(p) for p in ((3.4, -17.6, 4.4), (11.4, -14.6, 4.4), (3.0, -17.8, -6.5), (5.4, -19.8, 0.4), (4, -15.5, 3), (4, -15.5, -4))], 0.3)), until=1)
    tri = lambda f, y: [o + (x * f, y, 5.0 + (z - 5.0) * f) for x, z in ((-11.2, 5.0), (11.2, 5.0), (0, -12.6))]
    c.add("Head", "Sun", grow(k.stone(tri(1.0, -9.5) + [o + (0, -12.6, -1.2)], 0.3)))
    c.add("Head", "Glow", grow(k.stone(tri(0.44, -11.0) + [p + (0, 0, -0.6) for p in tri(0.34, -13.2)], 0)), part="core")

    # ---- asleep: the canyon wall. A niche closed by four slabs on hinges and by the two shields.
    def block(y0, y1, z0, z1, face, deep, out=0.0, until=2):
        face += k.u(-1, 1) * out
        b = k.box((deep, y1 - y0 - 0.5, z1 - z0 - 0.35), 0.9 if k.lod == 0 else 0, (face - deep / 2, (y0 + y1) / 2, z0), k.u(0.965, 1.0))
        c.add("Root", "Wall", b, dormant=True, part="wall", until=until)

    def course(y0, y1, z0, z1, n, face, deep, out):
        n = n if k.lod < 2 else max(1, n // 2)
        cut = [y0] + [lerp(y0, y1, (i + k.u(-0.24, 0.24)) / n) for i in range(1, n)] + [y1]
        for a, b in zip(cut, cut[1:]):
            block(a, b, z0, z1, face, deep, out)

    def levels(z0, z1, n):
        z = [z0] + [lerp(z0, z1, (i + k.u(-0.2, 0.2)) / n) for i in range(1, n)] + [z1]
        return list(zip(z, z[1:]))

    for y0, y1, top, lean in ((-172, -107, 158, 0.05), (107, 168, 141, 0.07)):
        for z0, z1 in levels(-1, top, 9):
            course(y0 - k.u(0, 12) + z0 * 0.10 * (y0 < 0), y1 + k.u(0, 12) * (y1 > 110) - z0 * 0.10 * (y0 > 0), z0, z1, 2, WALL + 3 - z0 * lean, 112, 2.6)
    for i, (z0, z1) in enumerate(levels(101, 152, 4)):
        course(-107, 107, z0, z1, 7, WALL - 1.5 * i, 114 if i == 0 else 60, 2.2)
    course(-120, 62, 152, 163, 4, WALL - 9, 50, 3)
    course(-96, 8, 163, 172, 2, WALL - 14, 38, 3)
    for z0, z1 in levels(-1, 110, 5):
        course(-128, 128, z0, z1, 6, WALL - 106, 18, 1.6)
    for y, z, w, h, d in ((-138, 62, 52, 7, 13), (-128, 108, 40, 6, 10), (132, 48, 48, 7, 12), (136, 92, 36, 6, 10), (-20, 128, 92, 6, 9), (64, 141, 50, 5, 8)):  # long shelves
        c.add("Root", "Wall", k.box((d + 8, w, h), 0.8, (WALL + d / 2 - 2, y, z), (0.9, 0.96)), dormant=True, part="wall")
    for y, x, w, h in ((-150, WALL + 16, 46, 40), (-117, WALL + 11, 26, 25), (118, WALL + 12, 30, 30), (152, WALL + 15, 44, 46), (-176, WALL - 6, 40, 60), (176, WALL - 6, 40, 54)):  # scree
        c.add("Root", "Wall", k.rock((w * 0.8, w, h), 0.8, 16, (x, y, h * 0.32)), dormant=True, part="wall")
    for y, x, w in ((-84, -40, 34), (-36, -46, 40), (20, -44, 46), (74, -42, 38), (-118, -26, 30), (116, -28, 36)):
        c.add("Root", "Sand", k.rock((w * 0.6, w, 7), 0.3, 16, (x, y, 0.2)), dormant=True, part="wall", until=1)
    if k.lod < 2:
        for y in (-113, 114):  # the jambs: pillars of stacked drums, half worn away
            for z0, z1 in levels(0, 99, 8 if k.lod == 0 else 4):
                c.add("Root", "Wall", k.box((9, 11 + k.u(-1, 1.5), z1 - z0 - 0.3), 0.8, (WALL + 4.5 + k.u(-1, 1), y, z0), k.u(0.94, 1)), dormant=True, part="wall")
        for i, y in enumerate(np.linspace(-98, 98, 15 if k.lod == 0 else 8)):  # teeth of the cornice
            c.add("Root", "Wall", k.box((9, 7.5, 6 + 2 * (i % 2)), 0.5, (WALL + 2.5, y, 103.5 - 2 * (i % 2)), (1, 1)), dormant=True, part="wall")
        for y, z, t in ((-141, 84, 22), (140, 116, 20), (-136, 26, 18), (146, 22, 16)):  # carved lozenges: the sign of the sun, as on its shields
            for s in (1.0, 0.56):
                ring = [(0, -t * s), (t * 0.62 * s, 0), (0, t * s), (-t * 0.62 * s, 0), (0, -t * s)]
                for a, b in zip(ring, ring[1:]):
                    x = WALL + 5.5 - z * 0.05
                    c.add("Root", "Wall", beam(k, (x - a[1] * 0.05, y + a[0], z + a[1]), (x - b[1] * 0.05, y + b[0], z + b[1]), 4.5, 3.0 * s + 0.6, (1, 0, 0), 0.4), dormant=True, part="wall")
        for i in range(22 if k.lod == 0 else 10):
            y = k.u(-160, 160)
            w = k.u(4, 11)
            c.add("Root", "Wall", k.rock((w, w * k.u(0.8, 1.4), w * 0.7), 0.5, 12, (WALL + k.u(14, 46), y, w * 0.2)), dormant=True, part="wall", until=1)
    for i, y in enumerate(LEDGES):  # the slabs that unfold
        n = f"Ledge{i + 1}"
        h = c.at(n)
        q = k.box((7.0, 52.6, 48), 1.0, h + (0, 0, -48), (1, 0.985))
        c.add(n, "Wall", q, dormant=True, part="ledge")
        for dy, dz, w, t, d in ((-11, -17, 27, 13, 4.5), (9, -31, 30, 11, 5.0), (13, -9, 20, 8, 3.5)):
            c.add(n, "Wall", k.box((d + 2, w, t), 0.6, h + (3.5 + d / 2 - 1, dy * (-1) ** i + k.u(-2, 2), dz - t / 2), 0.93), dormant=True, part="ledge")
        f = h + (4.0, 0, 0)
        m = (-1) ** i
        for line in ([(-24, -45), (-10, -45), (-4, -38), (18, -38), (24, -28)], [(-25, -23), (-6, -23), (0, -16), (0, -3)]):
            c.add(n, "Glow", *frieze(k, [f + (0, m * a, b) for a, b in line], (1, 0, 0), 1.3, 1.0), dormant=True, part="seam")
        c.add(n, "Copper", axle(k, h + (0, 0, -1), (0, 1, 0), 2.6, 22, 10), dormant=True, part="ledge", until=1)
    shadow = [(-95, 50), (-74, 66), (-88, 84), (-62, 78), (-66, 100), (-42, 86), (-30, 92), (-12, 88), (-16, 108), (6, 94), (30, 96), (60, 88), (92, 70), (100, 58), (84, 52), (88, 0), (66, 0), (62, 44), (34, 42), (36, 0), (14, 0), (10, 42), (-20, 42), (-22, 0), (-46, 0), (-44, 40), (-62, 34), (-72, 44)]
    mid_z = arr(shadow).mean(axis=0)
    c.add("Shade", "Shade", put(k.prism(shadow, 0.5, 0), c.at("Shade") + (0, 0, mid_z[1] * 0), (1, 0, 0)), dormant=True, part="shade")
    for i, y in enumerate((-70, -10, 50)):
        c.socket(f"SandRift{i + 1}", "Root", (WALL + 6, y, 100), (0.2, 1, -0.3))

    c.socket("Head", "Head", o + (0, -16, 8))
    c.socket("CoreExpose", "Head", o + (0, -13, 0))
    c.socket("SolarCore", "Head", o + (0, -13, 0))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.socket("Shield" + x, "Shield" + x, on_shield(0.5, 0.5, 6) * (s, 1, 1), FACE * (s, 1, 1))
        c.socket("CoreDoor" + x, "Door" + x, o + (s * 5, -17, 0))
        for i, n in enumerate("FMB"):
            W = LEG[n][2]
            c.socket(f"Foot_{i * 2 + (1 if s > 0 else 2)}", f"{n}3{x}", (s * W[0], W[1], 0.5), (0, 0, -1))
            a, b, w, f, _ = LEG[n]
            c.proxy(f"Shin{n}{x}", f"{n}2{x}", lerp(arr(b), arr(w), 0.45) * (s, 1, 1), (21 * f, 21 * f, 50))
            c.proxy(f"Foot{n}{x}", f"{n}3{x}", (s * w[0], w[1], 6), (28 * f, 28 * f, 12))
        c.proxy("Shield" + x, "Shield" + x, on_shield(0.5, 0.45, 1) * (s, 1, 1), (38, 10, 104), basis(-FACE * (s, 1, 1), UPV * (s, 1, 1)))
    c.socket("CliffGrip", "M3_R", arr(LEG["M"][2]) * (-1, 1, 1), (-1, 0, 0))
    c.socket("Landing", "Torso", (0, -30, 93), (0, 0, 1))
    c.proxy("Trunk", "Torso", (0, -16, 70), (54, 60, 38))
    c.proxy("Rear", "Pelvis", (0, 40, 68), (48, 52, 32))
    c.proxy("Keel", "Keel1", (0, 78, 64), (26, 40, 16))
    c.proxy("Glass", "Tier1", (0, 9, 103), (40, 34, 33))


VIEWS = {"wall": ((300, -50, 24), (-60, 0, 74), 46, None), "late": ((150, -230, 24), (-10, -4, 62), 46, None), "side": ((330, 0, 60), (0, 2, 58), 34, None), "face": ((70, -165, 60), (6, -50, 68), 40, None), "low": ((120, -230, 10), (0, -6, 60), 38, None), "rear": ((-150, 250, 90), (0, 10, 60), 36, None)}
AVATAR = (70, -110, 0)
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
READY = merge({"Pelvis": (-1.5, 0, 0, 0, 0, -1), "Neck": (1, 0, 3), "Head": (3, 0, 8), "Shield_L": (0, 0, 32), "Shield_R": (0, 0, -10)}, both("Door", (0, 0, 62)))
LOW = {f"Tier{i}": (0, 0, 0, 0, 0, -2.0) for i in (1, 2, 3, 4)}
SLEEP = merge({"Pelvis": (0, 0, 0, *DEN), "Neck": (6, 0, 0, 0, 5, 0), "Head": (20, 0, 0, 0, 4, 0), "Keel1": (-6, 0, 0), "Keel2": (-6, 0, 0)}, LOW, both("Shield", (0, 0, 0)), both("Door", (0, 0, 0)))
NEST = {f"{n}{x}": ((DEN[0] - s * a, b, 0), (0, 0, 0)) for n, a, b in (("F", 17, 8), ("M", 21, 0), ("B", 15, -10)) for s, x in ((1, "_L"), (-1, "_R"))}
OPEN = {f"Ledge{i + 1}": (0, -172, 0, 9, 0, 3) for i in range(4)}


def stand_shield(s, place, face, up):
    """(place, turn) of a shield whose face looks along `face` and whose upper tip points along `up`."""
    m = (s, 1, 1)
    return arr(place), basis(face, up) @ basis(FACE * m, UPV * m).T


def clips(rig):
    b = Beast(rig, 90, READY, STANCE, SLEEP, NEST, spine=("Pelvis", "Torso", "Neck", "Head"), tail=("Keel1", "Keel2"), seam=0.8, dim=0.04, lag=(26, 7, 0.8))
    lying = {"_R": stand_shield(-1, (WALL - 12, -62, 27), (1, 0, 0), (0, -1, 0)), "_L": stand_shield(1, (WALL - 12, 61, 26), (1, 0, 0), (0, 1, 0))}

    def rest(c):  # shields that are part of the wall
        for x, (p, m) in lying.items():
            c.pin("Shield" + x, lambda t, p=p, m=m: (m, p, 1.0))

    def after(c):  # everything the wall did stays done
        for n, v in OPEN.items():
            c.keys.pop((n, "r"), None), c.keys.pop((n, "p"), None)
            c.key(0, n, r=v[:3], p=v[3:])
        c.show(0, "shade", False)

    d = b.dormant(8, 0.0, 0.06)
    rest(d)
    d.add(lambda t: {"Shade": (0.5 * math.sin(2 * math.pi * t / 8), 0, 0)})

    # ---- Reveal, 13 s
    T = 13.0
    c = b.asleep("Reveal", T)
    # 0-3: the shadow turns against the sun and does not follow the stone
    c.key(0.2, "Shade", r=(0, 0, 0), p=(0, 0, 0)).key(1.3, "Shade", r=(-9, 0, 0), p=(0, 16, 0), ease="io").key(2.5, "Shade", r=(13, 0, 0), p=(0, -44, 6), ease="io").key(3.0, "Shade", r=(19, 0, 0), p=(-9, -58, 9), ease="in")
    c.show(0, "shade", True).show(3.0, "shade", False)
    # 3-6: the wall unfolds
    for i, t0 in enumerate((3.0, 3.35, 3.2, 3.6)):
        n, v = f"Ledge{i + 1}", OPEN[f"Ledge{i + 1}"]
        c.key(t0 - 0.7, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0, n, r=(0, -7, 0), p=(1.5, 0, -1.0), ease="heavy").key(t0 + 1.15, n, r=(0, -96, 0), p=(5, 0, 0), ease="in").key(t0 + 1.95, n, r=v[:3], p=v[3:], ease="land")
        c.mark(t0 + 1.9, f"LEDGE_{i + 1}")
    # the shields rise, close into one sun, and part again around the head
    pl, pr = lying["_L"], lying["_R"]
    up, out = (0, 0, 1), (1, 0, 0)
    L = track([(3.5, *pl), (4.2, pl[0] + (22, -3, 5), pl[1]), (5.6, *stand_shield(1, (-58, 13, 69), out, up)), (6.5, *stand_shield(1, (-55, 13, 69), out, up)), (7.7, *stand_shield(1, (-24, -6, 65), (0.98, -0.18, 0.06), (-0.1, 0, 1))), (8.9, *stand_shield(1, (20, -46, 62), FACE, UPV))])
    R = track([(3.5, *pr), (4.1, pr[0] + (22, 3, 5), pr[1]), (5.45, *stand_shield(-1, (-58, -48, 69), out, up)), (6.1, *stand_shield(-1, (-55, -48, 69), out, up)), (7.1, *stand_shield(-1, (-30, -98, 68), (0.72, -0.70, 0), up)), (8.3, *stand_shield(-1, (-38, -106, 65), (-0.1, -1, 0), up)), (9.9, *stand_shield(-1, (-46, -56, 64), FACE * (-1, 1, 1), UPV * (-1, 1, 1)))])
    c.pin("Shield_L", lambda t: (*L(t), 1 - float(smoothstep(7.4, 8.9, t))))
    c.pin("Shield_R", lambda t: (*R(t), 1 - float(smoothstep(8.8, 10.0, t))))
    # 6-10: six legs leave the cliff
    far = {"_L": -64, "_R": -72}
    for n, a, a1, e, e1 in (("M_L", 6.0, 6.85, 8.0, 8.75), ("B_L", 6.4, 7.2, 7.8, 8.55), ("F_L", 6.9, 7.7, 8.4, 9.15), ("F_R", 7.35, 8.1, 8.7, 9.4), ("B_R", 7.6, 8.3, 9.05, 9.75), ("M_R", 7.8, 8.5, 8.9, 9.6)):
        c.step(a, a1, n, (far[n[1:]], {"F": -3, "M": 0, "B": 4}[n[0]], 0), 17, toe=8)
        c.step(e, e1, n, (0, 0, 0), 15, toe=8)
        c.mark(a1, "FOOT_" + n).mark(e1, "FOOT_" + n)
    c.add(lambda t: {"Pelvis": (0, 0, 0, 0.25 * math.sin(t * 44), 0, 0.2 * math.sin(t * 57))} if 4.6 < t < 6.4 else {})
    D = DEN
    c.key(5.8, "Pelvis", r=(0, 0, 0), p=D).key(6.5, "Pelvis", r=(0, -5, 0), p=D + (3, 0, 3), ease="io").key(7.4, "Pelvis", r=(1, 5, 2), p=(-86, -1, -21), ease="sine").key(8.3, "Pelvis", r=(-1, 4, -1), p=(-45, -1, -14), ease="sine").key(9.2, "Pelvis", r=(1, -4, 1), p=(-10, 0, -7), ease="sine").key(9.9, "Pelvis", r=(1, 0, 0), p=(0, 0, -9), ease="land").key(11.4, "Pelvis", r=(-4, 0, 0), p=(0, 2, 3), ease="heavy").key(T, "Pelvis", r=READY["Pelvis"][:3], p=READY["Pelvis"][3:])
    c.key(7.0, "Torso", r=(0, 0, 0)).key(8.4, "Torso", r=(0, -3, 4)).key(9.8, "Torso", r=(3, 0, 0)).key(11.4, "Torso", r=(-3, 0, 2), ease="heavy").key(T, "Torso", r=(0, 0, 0))
    for n, a, t0 in (("Keel1", 10, 7.2), ("Keel2", 12, 7.4)):
        c.key(t0, n, r=(-6, 0, 0)).key(t0 + 1.8, n, r=(a, 0, 0), ease="io").key(t0 + 3.2, n, r=(-4, 0, 0)).key(T, n, r=(0, 0, 0))
    for i in range(4):
        c.key(9.9 + 0.12 * i, f"Tier{i + 1}", p=(0, 0, -2)).key(11.0 + 0.16 * i, f"Tier{i + 1}", p=(0, 0, 2.2), ease="over").key(12.4 + 0.1 * i, f"Tier{i + 1}", p=(0, 0, 0))
    # 10-13: the head turns to whoever stands there and the core shows itself
    c.key(8.6, "Neck", r=SLEEP["Neck"][:3], p=SLEEP["Neck"][3:]).key(10.0, "Neck", r=(4, 0, -4), p=(0, 0, 0), ease="heavy").key(11.2, "Neck", r=(-2, 0, 22), ease="heavy").key(12.2, "Neck", r=(-2, 0, 20)).key(T, "Neck", r=READY["Neck"])
    c.key(8.6, "Head", r=SLEEP["Head"][:3], p=SLEEP["Head"][3:]).key(10.0, "Head", r=(10, 0, -4), p=(0, 0, 0), ease="heavy").key(11.3, "Head", r=(-3, 0, 42), ease="heavy").key(12.2, "Head", r=(0, 0, 40)).key(T, "Head", r=READY["Head"])
    c.key(10.0, "Shield_L", r=(0, 0, 0)).key(11.2, "Shield_L", r=(4, 0, 70), ease="heavy").key(12.1, "Shield_L", r=(4, 0, 66)).key(T, "Shield_L", r=READY["Shield_L"])  # it opens the way for the eyes
    c.key(10.2, "Shield_R", r=(0, 0, 0)).key(11.4, "Shield_R", r=(0, 0, -24), ease="heavy").key(T, "Shield_R", r=READY["Shield_R"])
    for x, m in (("_L", 1), ("_R", -1)):
        c.key(10.9, "Door" + x, r=(0, 0, 0)).key(11.6, "Door" + x, r=(0, 0, 128 * m), ease="over").key(12.2, "Door" + x, r=(0, 0, 122 * m)).key(T, "Door" + x, r=(0, 0, 62 * m))
    for t, v in ((0.4, 0.04), (1.1, 0.35), (1.6, 0.18), (2.4, 0.95), (3.4, 0.6), (5.6, 0.7), (6.0, 1.7), (6.9, 0.9), (T, 0.8)):
        c.light(t, "seam", v)
    c.light(9.8, "eye", 0).light(10.3, "eye", 1.4).light(T, "eye", 1.0).light(10.9, "core", 0.0).light(11.6, "core", 1.9).light(12.2, "core", 1.6).light(T, "core", 1.0)
    for t, m in ((0.0, "DISCOVERED"), (0.25, "OMEN_START"), (3.0, "PART_RELEASE"), (5.6, "SHIELD_FORMED"), (9.9, "ASSEMBLED"), (10.3, "EYE_REVEAL"), (11.6, "CORE_EXPOSED"), (12.9, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    glass = lambda t, w, a=1.0: {f"Tier{i + 1}": (0, 0, 0, 0, 0, a * (0.5 + 0.5 * math.sin(w * t - 0.7 * i))) for i in range(4)}
    w8 = 2 * math.pi / 8
    b.idle(8, 0.7, 0.8, extra=lambda t: merge(glass(t, 2 * w8), both("Shield", (1.1 * math.sin(2 * w8 * t - 0.9), 0, 1.4 * math.sin(w8 * t))), both("Door", (0, 0, 5 * math.sin(2 * w8 * t - 0.4)))))
    b.look(8, (2, 5, 16, 30)).add(lambda t: glass(t, 2 * w8))
    global STEP
    wl = 2 * math.pi / 3.2
    STEP = b.walk({"F_L": 0.0, "M_R": 0.06, "B_L": 0.12, "F_R": 0.5, "M_L": 0.56, "B_R": 0.62}, 42, 3.2, 13, 0.60, 7, bob=0.75, twist=0.8, roll=1.2, pitch=0.7, drop=2.5, extra=lambda t: merge(glass(t, 2 * wl, 0.7), both("Shield", (0, 0, 0)), {"Shield_L": (2.2 * math.sin(wl * t), 0, -10 + 3 * math.sin(wl * t - 0.6)), "Shield_R": (2.2 * math.sin(wl * t + math.pi), 0, 3 * math.sin(wl * t - 0.6))}))
    walk = b.out[-1]
    for s, x in ((1, "_L"), (-1, "_R")):  # the fortress carries its walls upright, whatever the legs do
        walk.pin("Shield" + x, lambda t, s=s: (euler(1.5 * math.sin(wl * t + (0 if s > 0 else math.pi)), 0, s * 10 + 2.0 * math.sin(wl * t - 0.6)), None, 0.78))
    # the gate: it rears with open shields, comes down with both front feet and shuts them before its face
    b.strike({"Pelvis": (-13, 0, 0, 0, 9, 7), "Torso": (-5, 0, 0), "Neck": (4, 0, 0), "Head": (10, 0, -8), **both("Shield", (0, 0, 30)), **both("Door", (0, 0, 40)), **{f"Tier{i}": (0, 0, 0, 0, 0, 1.5) for i in (1, 2, 3, 4)}, "Keel1": (-10, 0, 0), "Keel2": (-10, 0, 0)},
             {"Pelvis": (6, 0, 0, 0, -9, -8), "Torso": (3, 0, 0), "Neck": (-4, 0, 0), "Head": (4, 0, -8), **both("Shield", (0, 0, -46)), **both("Door", (0, 0, -62)), **{f"Tier{i}": (0, 0, 0, 0, 0, -1.8) for i in (1, 2, 3, 4)}, "Keel1": (8, 0, 0), "Keel2": (10, 0, 0)},
             feet={"F_L": ((5, -12, 46), (-26, 0, 0)), "F_R": ((-5, -12, 38), (-26, 0, 0))}, feet2={"F_L": ((3, -15, 0), (0, 0, 0)), "F_R": ((-3, -15, 0), (0, 0, 0))}, t=(1.7, 0.5, 2.3), hold=0.5, lift=4)
    b.stagger({"Pelvis": (-6, 8, 5, 5, 7, -7), "Torso": (-5, 4, 6), "Neck": (-8, 0, 8), "Head": (-14, 6, 12), **both("Shield", (0, 0, 20)), **both("Door", (0, 0, 40))}, 2.2)
    b.core({"Pelvis": (-7, 0, 0, 0, 5, 5), "Torso": (-4, 0, 0), "Neck": (4, 0, 0), "Head": (13, 0, 2), **both("Shield", (0, 0, 40)), **both("Door", (0, 0, 66)), **{f"Tier{i}": (0, 0, 0, 0, 0, 3.2) for i in (1, 2, 3, 4)}}, 1.6)
    for q in b.out:
        if q.name not in ("Dormant", "Reveal"):
            after(q)
    return b.out


STEP = dict(stride=42 / 0.60, seconds=3.2)
RESET_SECONDS = 7.0
LOOK = {"Torso": (0.15, 6, 3), "Neck": (0.45, 20, 8), "Head": (1.0, 46, 16)}
MAPPING = {"CANYON_WALL": ["Root"], "HINGED_SLABS": ["Ledge1", "Ledge2", "Ledge3", "Ledge4"], "CARVED_RELIEF_LOW": ["Shield_L", "Shield_R"], "SHADOW": ["Shade"], "FORTRESS_IN_THE_NICHE": ["Pelvis", "Torso", "Neck", "Head", "Door_L", "Door_R", "Keel1", "Keel2", "Tier1", "Tier2", "Tier3", "Tier4"], "PILLARS_IN_THE_NICHE": [f"{n}{i}{x}" for n in "FMB" for i in (1, 2, 3) for x in ("_L", "_R")]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#FFB347", range=46, power=5), dict(socket="Shield_L", channel="seam", color="#FFA637", range=40, power=2), dict(socket="Shield_R", channel="seam", color="#FFA637", range=40, power=2)]
NOTES = {"site": "The visitor stands at its left side (+x): the site turns the creature a quarter. The wall is a prop of the site, hollow, and no public wall is moved.", "field": "The root may stand on any local normal; the clips hold no world direction. Mirrored walls are previewed in the lab with the LATERAL field."}
FX = {"Dormant": [dict(t=0, kind="sand", socket="SandRift2", size=5, seconds=8, wide=70, rate=0.25)],
      "Reveal": [dict(t=0.6, kind="sand", socket="SandRift1", size=8, seconds=5.2, wide=60, rate=1.0), dict(t=1.0, kind="sand", socket="SandRift2", size=8, seconds=5.4, wide=60, rate=1.0), dict(t=1.4, kind="sand", socket="SandRift3", size=8, seconds=5.4, wide=60, rate=1.0), dict(t=3.2, kind="dust", socket="SandRift2", size=14, seconds=2.4, wide=150, rate=0.7)]
      + [dict(t=t, kind="dust", socket=f"Foot_{i}", size=9, seconds=0.35, wide=26, rate=1.6) for t, i in ((6.85, 3), (7.2, 5), (7.7, 1), (8.55, 5), (8.75, 3), (9.15, 1), (9.4, 2), (9.6, 4), (9.75, 6))],
      "ActionPreview": [dict(t=0.46, kind="dust", socket="Foot_1", size=15, seconds=0.4, wide=40, rate=3), dict(t=0.46, kind="dust", socket="Foot_2", size=15, seconds=0.4, wide=40, rate=3)]}
