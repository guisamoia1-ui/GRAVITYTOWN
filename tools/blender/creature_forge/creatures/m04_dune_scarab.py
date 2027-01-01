"""GT_M04_DUNE_SCARAB: a low dome of overlapping slabs with sunlight between them. Asleep it is a heap of sand; the sand
rises in a circle, the slabs of its back open one after the other and six legs unroll."""
import math

import numpy as np

from ..beast import Beast, eye, gem
from ..dune import axle, looks as dune_looks, put, shape, slab
from ..forge import Look, arr, basis, lerp, noise, unit
from ..motion import Clip, both, merge

SEED = 441
REACH = 2.0
Z = 3.3
# hip, knee, ankle of the left side and where the foot points
LEG = {"F": ((2.0, -2.5, 3.1), (3.3, -4.1, 4.35), (3.9, -5.3, 1.1), (0.35, -1, 0)),
       "M": ((2.4, 0.3, 3.1), (3.75, 0.1, 4.5), (4.25, -0.1, 1.1), (1, -0.15, 0)),
       "B": ((2.1, 3.0, 3.1), (3.35, 4.6, 4.3), (3.9, 6.0, 1.1), (0.45, 1, 0))}


def bend(n, s):
    h, k, a = (arr(p) * (s, 1, 1) for p in LEG[n][:3])
    d = unit(a - h)
    return tuple(unit((k - h) - d * np.dot(k - h, d)))


LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=bend(n, s)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}
# ---- the dome: f goes from the front (0) to the back (pi), a across it (0 on top, degrees)
MID, RX, RY, RZ = arr((0, 1.5, 3.25)), 3.75, 5.75, 3.95


def dome(f, a, off=0.0):
    a = math.radians(a)
    r = max(0.02, math.sin(f)) ** 0.72
    p = arr((RX * r * math.sin(a), -RY * math.cos(f), RZ * r * math.cos(a)))
    n = unit(p / arr((RX * RX, RY * RY, RZ * RZ)))
    return MID + p + n * off


BANDS = ((0.50, 1.16), (0.96, 1.66), (1.44, 2.16), (1.92, 2.72))


def looks():
    return dune_looks(2.6, 0.22) + [
        Look("Shell", "#9A4A29", "#35130A", "#F0A26A", "redstone", tile=3.0, ao=1.2, edge=1.0, vary=0.12, rough=0.66),
        Look("Dune", "#D9AE74", "#9A6A3C", "#F4D9A8", "snow", tile=4.0, ao=0.7, edge=0.1, vary=0.10, rough=0.9)]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 0.6, Z))
    c.joint("Torso", "Pelvis", (0, -2.0, Z + 0.3))
    c.joint("Head", "Torso", (0, -4.2, Z + 0.5))
    for i, (f0, _) in enumerate(BANDS):
        c.joint(f"Shell{i + 1}", "Pelvis", dome(f0, 0, -0.1))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, p in LEG.items():
            last = "Torso" if n == "F" else "Pelvis"
            for i in range(3):
                c.joint(f"{n}{i + 1}{x}", last, arr(p[i]) * (s, 1, 1))
                last = f"{n}{i + 1}{x}"
    c.joint("Mound", "Root", (0, 0.5, 0))
    c.joint("Ring1", "Root", (0, 0.5, 0))
    c.joint("Ring2", "Root", (0, 0.5, 0))

    def pair(joint, look, *ch, **kw):
        for q in ch:
            c.add(joint + "_L", look, q, **kw)
            c.add(joint + "_R", look, q.mirror(), **kw)

    def mid(joint, look, *ch, **kw):
        for q in ch:
            c.add(joint, look, q, q.mirror(), **kw)

    # ---- the body under the dome
    c.add("Pelvis", "Joint", gem(k, [((0, -2.4, Z), 2.1, 1.1), ((0, 0.6, Z), 2.75, 1.5), ((0, 3.6, Z), 2.3, 1.3), ((0, 6.0, Z + 0.2), 1.1, 0.8)], 12, 0.12))
    for y, w, l in ((-2.0, 3.4, 1.9), (-0.1, 4.0, 2.0), (1.9, 3.8, 2.0), (3.8, 3.0, 1.9)):
        c.add("Pelvis", "Sand", put(slab(k, shape(w, l), 0.55, 0.82, 0.07), (0, y, Z - 1.38 + 0.04 * abs(y)), (0, -0.08, -1), (0, 1, 0)), until=1)
    c.add("Pelvis", "Glow", k.stone([(x, y, Z - 1.5 + z) for x, y in ((0, -1.1), (0.55, 0.9), (-0.55, 0.9), (0, 1.6)) for z in (0, -0.34)], 0), part="core")
    # ---- light under the slabs
    for i, (f0, f1) in enumerate(BANDS):
        g = np.array([[dome(lerp(f0 + 0.04, f1 + 0.10, v), a, -0.06 + 0.16 * v) for a in np.linspace(-84, 84, k.n(9, 5))] for v in np.linspace(0, 1, k.n(4, 2))])
        c.add(f"Shell{i + 1}", "Glow", k.sheet(g, 0.1, 60), part="seam")

    # ---- the slabs: three to a band, each with a broken edge and a raised middle
    def slab_on(f0, f1, a0, a1, peak, off, rows, cols, ridge):
        g = np.zeros((rows + 1, cols + 1, 3))
        for i in range(rows + 1):
            v = i / rows
            for j in range(cols + 1):
                u = 2 * j / cols - 1
                tip = peak * (1 - abs(u)) * v ** 2 - 0.05 * abs(u) ** 3 * v
                h = off + 0.30 * v ** 1.5 + ridge * (1 - abs(u)) * (0.35 + 0.65 * v)
                n = 0.035 * (((i * 7 + j * 5) % 5) - 2) * (0 < i) * (0 < j < cols)
                g[i, j] = dome(lerp(f0, f1, v) + tip, lerp(a0, a1, j / cols), h + n)
        return k.sheet(g, 0.34, 28)

    for i, (f0, f1) in enumerate(BANDS):
        j = f"Shell{i + 1}"
        last = i == 3
        c.add(j, "Shell", slab_on(f0, f1, -37, 37, 0.20, 0.16, k.n(4, 2), 6 if k.lod < 2 else 4, 0.26))
        mid(j, "Sun", slab_on(f0 + 0.05, f1 + (0.0 if last else 0.04), 30, 71, 0.06, -0.04, k.n(4, 2), 4 if k.lod < 2 else 2, 0.10))  # glass, and a slab over its upper half
        mid(j, "Shell", slab_on(f0 + 0.02, f1 - 0.10, 33, 58, 0.24, 0.10, k.n(4, 2), 4 if k.lod < 2 else 2, 0.20))
        mid(j, "Sand", slab_on(f0 + 0.02, f1 + 0.02, 65, 98, 0.10, 0.02, k.n(3, 2), 4 if k.lod < 2 else 2, 0.16))
    for i, (f0, f1) in enumerate(BANDS[:3]):  # light spills over the edge of every slab
        edge = [dome(f1 + 0.20 * (1 - abs(a) / 37) + 0.05, a, 0.20) for a in np.linspace(-37, 37, 7)]
        c.add(f"Shell{i + 1}", "Glow", k.tube(edge, 0.13, 4, smooth=False), part="seam", until=1)
    # cracks where the sun comes out, over the slabs
    for i, a0, line in ((0, 0, ((0.70, 4), (0.86, -7), (0.98, 2), (1.14, -3))), (1, 1, ((1.16, 9), (1.30, 3), (1.45, 12), (1.66, 6))), (1, 1, ((1.30, 3), (1.38, -9), (1.52, -14))), (2, 1, ((1.66, 8), (1.82, 15), (1.95, 8), (2.16, 14)))):
        pts = [dome(f, a, 0.36 + 0.34 * ((f - BANDS[i][0]) / (BANDS[i][1] - BANDS[i][0]))) for f, a in line]
        c.add(f"Shell{i + 1}", "Glow", k.tube(pts, 0.10, 4, smooth=False), part="seam", until=1)
    for i, line in ((1, ((1.25, 46), (1.38, 52), (1.50, 47), (1.70, 51))), (2, ((1.72, 50), (1.86, 44), (2.02, 51)))):
        mid(f"Shell{i + 1}", "Glow", k.tube([dome(f, a, 0.42 + 0.2 * n / 3) for n, (f, a) in enumerate(line)], 0.065, 4, smooth=False), part="seam", until=1)

    # ---- the collar behind the head
    for q, look in ((slab(k, shape(4.6, 2.3, 0.34), 0.7, 0.8, 0.07), "Shell"),):
        c.add("Torso", look, put(q, (0, -3.35, Z + 1.75), (0, -0.62, 0.78), (0, 0.78, 0.62)))
    mid("Torso", "Copper", put(slab(k, shape(2.1, 2.4, 0.34), 0.62, 0.8, 0.07), (2.15, -3.1, Z + 1.0), (0.72, -0.5, 0.45), (-0.3, 0.5, 0.8)))
    mid("Torso", "Shell", put(slab(k, shape(1.7, 1.9, 0.34), 0.55, 0.8, 0.07), (2.35, -3.1, Z - 0.1), (0.85, -0.5, -0.1), (0, 0.2, 1)), until=1)
    c.add("Torso", "Joint", gem(k, [((0, -1.6, Z + 0.2), 2.2, 1.4), ((0, -3.6, Z + 0.3), 1.9, 1.25), ((0, -4.6, Z + 0.3), 1.2, 0.9)], 10, 0.1))

    # ---- the head: a wedge with a mask of sandstone and two horns
    o = arr((0, -4.9, Z + 0.25))
    grow = lambda q: q.scale(1.18, o)
    c.add("Head", "Joint", grow(k.stone([o + p for p in ((1.25, 0.7, 0.6), (-1.25, 0.7, 0.6), (1.1, 0.6, -0.8), (-1.1, 0.6, -0.8), (0.8, -1.2, 0.1), (-0.8, -1.2, 0.1), (0.3, -2.0, -1.0), (-0.3, -2.0, -1.0), (0.5, -0.9, -1.25), (-0.5, -0.9, -1.25))], 0.08)))
    brow = [(0, -0.1, 1.15), (0, -1.1, 0.95), (0, -2.35, -0.35), (0.35, -2.2, -0.45), (1.25, -0.75, 0.72), (1.65, 0.15, 1.35), (0.7, 0.3, 1.1), (0.3, -2.45, -0.75), (1.2, -0.5, 0.45)]
    mid("Head", "Sand", grow(k.stone([o + p for p in brow], 0.07)))
    mid("Head", "Sand", grow(k.blade([o + (1.15, -0.15, 0.95), o + (1.75, 0.15, 1.55), o + (1.85, 0.75, 2.35)], [0.66, 0.50, 0.03], 0.8, 6)))  # horns
    c.add("Head", "Shell", grow(k.stone([o + p for p in ((0.28, -0.3, 1.1), (-0.28, -0.3, 1.1), (0, -2.15, 0.1), (0, -1.2, 1.25), (0, 0.5, 1.55), (0.5, 0.4, 1.0), (-0.5, 0.4, 1.0))], 0.06)))
    cheek = [(0.55, -1.75, -0.75), (1.35, -0.6, -0.15), (1.5, 0.3, 0.1), (1.2, 0.1, -1.0), (0.5, -1.5, -1.35), (0.25, -2.25, -1.25), (0.3, -2.1, -0.85)]
    mid("Head", "Sand", grow(k.stone([o + p for p in cheek], 0.06)))
    for s in (1, -1):
        c.add("Head", "Glow", grow(k.stone([o + (s * x, y, z) for x, y, z in ((0.52, -1.92, -0.50), (1.22, -0.92, 0.30), (1.26, -0.80, 0.02), (0.78, -1.58, -0.58), (0.9, -1.55, -0.12))], 0)), part="eye")

    # ---- six legs
    for n, (A, B, W, d) in LEG.items():
        A, B, W = arr(A), arr(B), arr(W)
        d = unit(d)
        hinge = unit(np.cross(B - A, W - B))
        up = unit(B - lerp(A, W, 0.4))
        pair(n + "1", "Joint", k.ball(0.85, 9, A), until=1)
        pair(n + "1", "Joint", gem(k, [(A, 0.7, 0.7), (lerp(A, B, 0.5), 0.78, 0.78), (B, 0.6, 0.6)], 7, 0.06))
        pair(n + "1", "Copper", put(slab(k, shape(1.5, 1.9, 0.34), 0.62, 0.76, 0.06), lerp(A, B, 0.55) + up * 0.55, up, unit(B - A)))
        pair(n + "2", "Copper", axle(k, B, hinge, 0.72, 0.62, 10))
        pair(n + "2", "Joint", axle(k, B, hinge, 0.42, 0.76, 8), until=1)
        front = unit(d + 0.45 * up)
        side = np.cross(front, unit(B - W))
        pair(n + "2", "Joint", gem(k, [(lerp(B, W, 0.05), 0.5, 0.5), (lerp(B, W, 0.55), 0.68, 0.66), (W, 0.46, 0.46)], 7, 0.05))
        for i, (t0, t1, w, look) in enumerate(((-0.10, 0.50, 0.98, "Sand"), (0.34, 0.80, 0.90, "Sand"), (0.66, 1.06, 0.72, "Copper"))):  # pointed plates, one over the other
            p0, p1 = lerp(B, W, t0), lerp(B, W, t1)
            out = front * (0.34 + 0.10 * (2 - i))
            pts = []
            for q in (-1, 1):
                pts += [p0 + side * q * w * 0.62 + out * 0.9, p0 + side * q * w * 0.9 - front * 0.30, lerp(p0, p1, 0.6) + side * q * w * 0.95 - front * 0.34, lerp(p0, p1, 0.62) + side * q * w * 0.55 + out * 1.35]
            pts += [p1 + out * 1.1, p1 + out * 0.4, lerp(p0, p1, 0.35) + out * 1.9]
            pair(n + "2", look, k.stone(pts, 0.06), until=2 if i < 2 else 1)
        tip = arr((W[0], W[1], 0)) + d * 0.35
        pair(n + "3", "Joint", k.ball(0.52, 8, W), until=1)
        pair(n + "3", "Sand", k.stone([W + side * q * 0.56 + front * f * 0.5 + (0, 0, 0.05) for q in (-1, 1) for f in (-1, 1)] + [tip + side * q * 0.32 + front * f * 0.3 * (1, 1, 0) + (0, 0, 0.0) for q in (-1, 1) for f in (-1, 1)] + [lerp(W, tip, 0.45) + side * q * 0.66 for q in (-1, 1)] + [lerp(W, tip, 0.35) + front * 0.72], 0.05))

    # ---- asleep: the heap of sand, and the sand that goes up in a circle
    n = k.n(26, 12)
    heap = []
    for i in range(k.n(9, 5) + 1):
        r = i / k.n(9, 5)
        row = []
        for j in range(n + 1):
            a = 2 * math.pi * (j % n) / n
            x, y = math.cos(a) * r * 8.6, math.sin(a) * r * 10.4
            z = 4.75 * (1 - r ** 1.8) ** 1.1 * (1 + 0.12 * math.sin(2 * a + 0.6)) + 0.35 * math.sin(3 * a + r * 5) * r * (1 - r) * 2 - 0.25
            row.append((x, y + 0.6, z))
        heap.append(row)
    c.add("Mound", "Dune", k.sheet(np.array(heap), 0.2, 70), dormant=True, part="mound")
    for a, r, w in ((0.5, 8.4, 1.5), (2.2, 8.0, 1.1), (3.6, 9.0, 1.7), (5.1, 8.8, 1.2), (4.4, 9.6, 0.9), (1.4, 10.0, 1.3)):
        c.add("Root", "Sand", k.rock((w * 1.3, w, w * 0.9), 0.08, 12, (math.cos(a) * r, math.sin(a) * r + 0.6, w * 0.15)), dormant=True, part="bed", until=1)
    for ring, (m, r, z) in enumerate(((16, 6.9, 0.0), (11, 5.6, 0.0))):
        for i in range(k.n(m, 6)):
            a = 2 * math.pi * (i + 0.3 * math.sin(i * 2.1)) / k.n(m, 6)
            w = k.u(0.28, 0.62)
            c.add(f"Ring{ring + 1}", "Dune" if i % 3 else "Sand", k.rock((w, w * 1.2, w * 0.8), 0.04, 8, (math.cos(a) * r, 0.5 + math.sin(a) * r * 1.15, z + k.u(-0.4, 0.4) - 0.6)), dormant=True, part="ring")
    c.socket("Head", "Head", o + (0, -1.4, 0.4))
    c.socket("CoreExpose", "Pelvis", (0, 0.3, Z - 1.8), (0, 0, -1))
    c.socket("HornHit", "Head", o + (0, -2.9, -0.7))
    c.socket("SpawnDust", "Root", (0, 0.5, 0.3))
    c.socket("SandFall", "Pelvis", (0, 1.5, 6.4))
    c.proxy("Body", "Pelvis", (0, 1.4, 4.6), (7.2, 10.6, 4.6))
    c.proxy("Head", "Head", (0, -5.8, 3.4), (3.0, 3.4, 2.6))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, (A, B, W, d) in LEG.items():
            p = (arr(B) + arr(W)) / 2
            c.proxy(f"Leg{n}{x}", f"{n}2{x}", (p[0] * s, p[1], p[2]), (1.6, 1.6, 3.8))


VIEWS = {"hero": ((-11, -19, 6.0), (0, 0.3, 3.4), 40, None), "close": ((-5.5, -14, 5), (0, -3.5, 3.6), 40, None), "sleep": ((9, -25, 7.5), (0, 0, 2.6), 40, None), "back": ((8, 20, 8), (0, 0, 3.4), 40, None)}
AVATAR = (8.4, -5.5, 0)
READY = {"Pelvis": (-2, 0, 0), "Head": (4, 0, 0)}
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
DOWN = -2.95
SLEEP = merge({"Pelvis": (0, 0, 0, 0, 0, DOWN), "Torso": (4, 0, 0), "Head": (24, 0, 0, 0, 1.0, -0.2)}, {f"Shell{i}": (-2.0, 0, 0) for i in (1, 2, 3, 4)})
DEN = {f"{n}{x}": ((-s * a, b, 0.0), (0, 0, 0)) for n, a, b in (("F", 1.9, 2.2), ("M", 1.5, 0.3), ("B", 1.9, -2.4)) for s, x in ((1, "_L"), (-1, "_R"))}


def clips(rig):
    b = Beast(rig, 8, READY, STANCE, SLEEP, DEN, spine=("Pelvis", "Torso", "Head"))

    def after(c):
        c.show(0, "mound", False).show(0, "ring", False)
        return c

    d = b.asleep("Dormant", 6, True)
    w6 = 2 * math.pi / 6
    d.add(lambda t: {"Pelvis": (0, 0, 0, 0, 0, 0.06 * math.sin(w6 * t)), **{f"Shell{i}": (1.1 * max(0, math.sin(w6 * t - 0.35 * i)), 0, 0) for i in (1, 2, 3, 4)}})
    d.light(2.6, "seam", 0.22).light(4.6, "seam", 0.06).light(6, "seam", 0.06)
    d.show(0, "ring", False)
    b.out.append(d)

    T = 4.6
    c = b.asleep("Reveal", T)
    c.show(0, "ring", True).show(2.75, "ring", False).show(0, "mound", True).show(2.5, "mound", False)
    # the sand goes up in a circle while the heap drains away
    c.key(0.15, "Ring1", r=(0, 0, 0), p=(0, 0, -0.6)).key(1.3, "Ring1", r=(0, 0, 95), p=(0, 0, 4.6), ease="io").key(1.9, "Ring1", r=(0, 0, 150), p=(0, 0, 4.9), ease="sine").key(2.6, "Ring1", r=(0, 0, 185), p=(0, 0, -1.2), ease="in")
    c.key(0.35, "Ring2", r=(0, 0, 0), p=(0, 0, -0.6)).key(1.5, "Ring2", r=(0, 0, -110), p=(0, 0, 6.6), ease="io").key(2.0, "Ring2", r=(0, 0, -160), p=(0, 0, 6.8), ease="sine").key(2.7, "Ring2", r=(0, 0, -190), p=(0, 0, -1.2), ease="in")
    c.key(0.5, "Mound", p=(0, 0, 0)).key(1.5, "Mound", p=(0, 0, -2.4), ease="io").key(2.4, "Mound", p=(0, 0, -4.9), ease="io")
    # the slabs rise one after the other, and shut when it stands
    for i in range(4):
        n, t0 = f"Shell{4 - i}", 0.95 + 0.17 * i
        c.key(t0, n, r=(-2, 0, 0)).key(t0 + 0.34, n, r=(30 - 3 * i, 0, 0), ease="over").key(2.9 + 0.07 * i, n, r=(24 - 3 * i, 0, 0)).key(3.35 + 0.1 * i, n, r=(0, 0, 0), ease="land")
        c.mark(t0 + 0.3, f"SLAB_{4 - i}")
    for t, v in ((0.5, 0.06), (1.5, 1.1), (2.4, 1.3), (3.4, 0.7), (T, 0.85)):
        c.light(t, "seam", v)
    c.light(2.2, "eye", 0).light(2.45, "eye", 1.5).light(T, "eye", 1).light(2.4, "core", 0).light(3.2, "core", 1)
    for i, n in enumerate(("M_L", "M_R", "F_L", "B_R", "F_R", "B_L")):
        t0 = 1.75 + 0.15 * i
        p = arr(DEN[n][0])
        c.foot(t0, n, p=p, r=(0, 0, 0)).foot(t0 + 0.24, n, p=(-p[0] * 0.55, p[1] * 0.2, 2.0), ease="out").foot(t0 + 0.42, n, p=(0, 0, 0), ease="in").mark(t0 + 0.42, "FOOT_" + n)
    c.key(2.35, "Pelvis", r=(0, 0, 0), p=(0, 0, DOWN)).key(2.55, "Pelvis", r=(2, 0, 0), p=(0, 0, DOWN - 0.1)).key(3.25, "Pelvis", r=(-6, 0, 0), p=(0, 0, 0.45), ease="out").key(3.6, "Pelvis", r=(1, 0, 0), p=(0, 0, -0.25), ease="io").key(4.3, "Pelvis", r=READY["Pelvis"], p=(0, 0, 0))
    c.key(2.3, "Head", r=(24, 0, 0), p=(0, 1.0, -0.2)).key(3.0, "Head", r=(-14, 0, 0), p=(0, 0, 0), ease="out").key(3.5, "Head", r=(8, 0, -16), ease="io").key(4.0, "Head", r=(4, 0, 12), ease="io").key(T, "Head", r=READY["Head"])
    c.key(2.5, "Torso", r=(4, 0, 0)).key(3.2, "Torso", r=(0, 0, 0))
    for t, m in ((0.0, "DISCOVERED"), (0.2, "OMEN_START"), (1.0, "PART_RELEASE"), (2.45, "EYE_REVEAL"), (3.7, "ASSEMBLED"), (4.5, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    plates = lambda t, w, a=1.0: {f"Shell{i}": (a * 1.6 * (0.5 + 0.5 * math.sin(w * t - 0.7 * i)), 0, 0) for i in (1, 2, 3, 4)}
    after(b.idle(6, 1.0, 0.8, extra=lambda t: plates(t, 2 * w6)))
    after(b.look(5, (5, 8, 24))).add(lambda t: plates(t, 4 * math.pi / 5))
    global STEP
    wl = 2 * math.pi / 0.78
    STEP = b.walk({"F_L": 0.0, "M_R": 0.06, "B_L": 0.12, "F_R": 0.5, "M_L": 0.56, "B_R": 0.62}, 2.5, 0.78, 1.15, 0.56, 10, bob=0.7, twist=0.7, roll=1.0, pitch=0.6, drop=0.15, extra=lambda t: plates(t, 2 * wl, 1.2))
    after(b.out[-1])
    # brace: it clamps itself to the ground; then a short dash with the horns low
    shut = {f"Shell{i}": (-1.5, 0, 0) for i in (1, 2, 3, 4)}
    wide = {f"{n}{x}": ((s * 0.35, {"F": -0.3, "M": 0, "B": 0.4}[n], 0), (0, 0, 0)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}
    dash = {n: ((p[0] * 0.5, p[1] - 3.2, 0), (0, 0, 0)) for n, (p, _) in wide.items()}
    for q in b.strike({"Pelvis": (3, 0, 0, 0, 1.3, -1.05), "Torso": (3, 0, 0), "Head": (14, 0, 0), **shut}, {"Pelvis": (-4, 0, 0, 0, -3.9, 0.1), "Torso": (-2, 0, 0), "Head": (-20, 0, 0), **{f"Shell{i}": (7, 0, 0) for i in (1, 2, 3, 4)}}, feet=wide, feet2=dash, t=(0.85, 0.28, 1.5), hop=0.7, glow="seam"):
        after(q)
    after(b.stagger({"Pelvis": (-9, 9, 8, 0.5, 0.9, -0.7), "Torso": (-4, 0, 6), "Head": (-16, 0, 14), **{f"Shell{i}": (12, 0, 0) for i in (1, 2, 3, 4)}}))

    # the test of the flip: it turns on its dome, shows what is under it, and comes back
    over = {"Pelvis": (0, 168, 0, 1.2, 0, 1.15), "Head": (-10, 0, 0), **{f"Shell{i}": (-1.5, 0, 0) for i in (1, 2, 3, 4)}}
    wave = lambda t: {f"{n}{j}{x}": (0, 9 * s * math.sin(9 * t + i) * (1 if j == 1 else -1.4), 0) for i, n in enumerate("FMB") for j in (1, 2) for s, x in ((1, "_L"), (-1, "_R"))}
    o = after(b.awake("CoreOpen", 1.6))
    o.key(0.22, "Pelvis", r=(0, -8, 0), p=(-0.3, 0, -0.5), ease="io").key(0.75, "Pelvis", r=(0, 96, 0), p=(1.6, 0, 2.2), ease="io").key(1.15, "Pelvis", r=over["Pelvis"][:3], p=over["Pelvis"][3:], ease="in").key(1.6, "Pelvis", r=(0, 172, 0), p=(1.2, 0, 1.1))
    o.key(1.1, "Head", r=(-10, 0, 0))
    q = after(b.awake("CoreClose", 1.5, pose=merge(READY, over, {"Pelvis": (0, 172, 0, 1.2, 0, 1.1)})))
    q.key(0.3, "Pelvis", r=(0, 184, 0), p=(1.0, 0, 1.1), ease="io").key(0.8, "Pelvis", r=(0, 84, 0), p=(1.4, 0, 2.5), ease="io").key(1.15, "Pelvis", r=(1, -4, 0), p=(0, 0, -0.4), ease="in").key(1.5, "Pelvis", r=READY["Pelvis"], p=(0, 0, 0))
    q.key(1.1, "Head", r=READY["Head"])
    for n in LEGS:
        o.feet[n]["w"] = [(0.0, np.array([1.0]), "io"), (0.35, np.array([1.0]), "io"), (0.6, np.array([0.0]), "io")]
        q.feet[n]["w"] = [(0.0, np.array([0.0]), "io"), (0.8, np.array([0.0]), "io"), (1.1, np.array([1.0]), "io")]
    o.add(lambda t: {n: tuple(v * min(1, max(0, (t - 0.5) * 3)) for v in r) for n, r in wave(t).items()})
    q.add(lambda t: {n: tuple(v * min(1, max(0, (1.0 - t) * 3)) for v in r) for n, r in wave(t + 1.6).items()})
    o.light(1.1, "core", 2.0).mark(1.15, "CORE_EXPOSED")
    q.light(0, "core", 2.0).light(1.3, "core", 1.0).mark(1.15, "LANDED")
    b.out += [o, q]
    return b.out


STEP = dict(stride=2.5 / 0.56, seconds=0.78)
RESET_SECONDS = 3.4
LOOK = {"Torso": (0.3, 10, 4), "Head": (1.0, 30, 14)}
MAPPING = {"SAND_HEAP": ["Mound"], "RISING_RING": ["Ring1", "Ring2"], "SLABS_IN_THE_SAND": ["Shell1", "Shell2", "Shell3", "Shell4"], "UNDER_THE_SAND": ["Pelvis", "Torso", "Head"], "SIX_LEGS": [f"{n}{i}{x}" for n in "FMB" for i in (1, 2, 3) for x in ("_L", "_R")]}
LAMPS = [dict(socket="SandFall", channel="seam", color="#FFAA3C", range=14, power=1.6)]
NOTES = {"clips": "Crawl = Locomotion, brace = TelegraphPreview, short dash = ActionPreview, flip test = CoreOpen and CoreClose, burrow = Reset."}
FX = {"Reveal": [dict(t=0.2, kind="sand", socket="SpawnDust", size=1.3, seconds=2.2, wide=14, rate=1.4), dict(t=0.3, kind="dust", socket="SpawnDust", size=1.6, seconds=2.0, wide=15, rate=1.0, color="#E2BC84"), dict(t=1.2, kind="sand", socket="SandFall", size=1.0, seconds=2.2, wide=6, rate=1.5)],
      "ActionPreview": [dict(t=0.05, kind="dust", socket="SpawnDust", size=1.4, seconds=0.35, wide=7, rate=2.5, color="#E2BC84")],
      "CoreOpen": [dict(t=1.12, kind="dust", socket="SpawnDust", size=1.4, seconds=0.25, wide=8, rate=2.5, color="#E2BC84")]}
