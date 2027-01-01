"""GT_B06_GLACIAL_BEHEMOTH: a glacier that lies under the snow and gets up. Four legs like the pillars of an ice cave, a low
wide head between two crescents of ice, a ridge of shards for a back. Always on four feet."""
import math

import numpy as np

from ..beast import Beast, eye, gem, taper
from ..dune import put, shape, slab
from ..forge import arr, basis, curve, euler, lerp, noise, smoothstep, unit
from ..frost import CYAN, Bone, Crust, drape, ice, icicle, looks as frost_looks, shard
from ..motion import both, m_euler, merge, track
from ..storm import Trunk, crack

SEED = 606
REACH = 9.0
# hip, knee, ankle of the left side
LEG = {"F": ((23.5, -29, 80), (34.5, -15, 46), (31.5, -33, 15)), "B": ((19, 45, 62), (29, 33, 37), (27.5, 50, 12))}
WIDE = {"F": 15.5, "B": 12.8}  # half the width of a paw
T = Trunk([(-72, 11, 11, 79), (-58, 17, 16, 82), (-40, 28, 25, 85), (-20, 34, 29, 87), (4, 33, 28, 83), (26, 29, 24, 75), (46, 23, 19, 64), (62, 15, 13, 52), (72, 10, 9, 45)])
TAIL = [(0, 60, 54), (0, 78, 37), (0, 93, 22), (0, 107, 9)]
O = arr((0, -66, 79))  # the joint of the head


def bend(n, s):
    h, k, a = (arr(p) * (s, 1, 1) for p in LEG[n])
    d = unit(a - h)
    return tuple(unit((k - h) - d * np.dot(k - h, d)))


LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=bend(n, s)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}


def looks():
    return frost_looks()


def leg(c, k, n, s, x):
    A, B, W = (arr(p) * (s, 1, 1) for p in LEG[n])
    f, w = (1.0, WIDE[n]) if n == "F" else (0.80, WIDE[n])
    up = unit(arr((s * 0.55, 0.1, 0.8)) if n == "F" else arr((s * 0.7, -0.2, 0.7)))
    a = Bone(A, B, [(0, 15.5 * f), (0.3, 19.5 * f), (0.7, 16.0 * f), (1, 12.0 * f)], up)
    # ---- shoulder and upper arm
    c.add(n + "1" + x, "Joint", k.ball(13 * f, 12, A), until=1)
    c.add(n + "1" + x, "Deep", a.core(k, 0.96, 9, (-0.12, 0.96), 5, 0.5, 12))
    for t0, t1, q0, q1, look in ((-0.06, 0.74, 34, 146, "Frost"), (0.02, 0.84, -34, 36, "Deep"), (0.02, 0.84, 144, 214, "Deep"), (0.44, 1.02, 48, 132, "Deep")):
        c.add(n + "1" + x, look, a.mail(k, t0 * a.size, t1 * a.size, q0, q1, (2.2, 4.0) if look == "Frost" else (0.5, 1.8), 5.0 * f, 4.6 * f if look == "Frost" else 2.2 * f, 3.0 * f, 0.74, 0.70, 0.4), until=1 if look == "Deep" else 2)
    c.add(n + "1" + x, "Snow", drape(k, a.point, (-8, 188), (-0.34 * a.size, 0.40 * a.size), 2.4 * f, 6, 16, (0.0, 0.42), 6, 3.0 * f, swap=True))
    # ---- forearm: it widens downwards
    face = unit(arr((s * 0.35, -1, 0.1)) if n == "F" else arr((s * 0.5, -0.9, 0.2)))
    b = Bone(B, W + (0, 0, 1.0), [(0, 11.5 * f), (0.25, 15.5 * f), (0.7, 17.0 * f), (1, 14.0 * f)], face)
    c.add(n + "2" + x, "Joint", k.ball(11.5 * f, 12, B), until=1)
    c.add(n + "2" + x, "Deep", b.core(k, 0.93, 9, (-0.06, 1.0), 5, 0.5, 8))
    plates = [(-0.02, 0.50, 40, 140), (0.40, 0.95, 50, 130), (0.06, 0.78, -42, 34), (0.06, 0.78, 146, 222), (0.10, 0.85, 228, 312)]
    for i, (t0, t1, q0, q1) in enumerate(plates):
        c.add(n + "2" + x, "Deep", b.mail(k, t0 * b.size, t1 * b.size, q0, q1, (0.4, 1.6), 3.6 * f, 1.8 * f, 2.0 * f, 0.76, 0.84, 0.4), until=1)
    back = unit(arr((s * 0.35, 0.9, 0.5)))
    elbow = put(slab(k, shape(17 * f, 22 * f, 0.34), 6 * f, 0.72, 0.5), B + back * 10.5 * f + (0, 0, 2 * f), back, unit(A - B))
    c.add(n + "2" + x, "Frost", elbow)
    c.add(n + "2" + x, "Snow", drape(k, b.point, (10, 196) if s > 0 else (-16, 170), (-0.12 * b.size, 0.10 * b.size), 1.3 * f, 4, 14, (0.0, 0.9), 6, 1.6 * f, swap=True), until=1)
    c.add(n + "2" + x, "Snow", drape(k, b.point, (-116, 296), (0.60 * b.size, 0.80 * b.size), 1.7 * f, 5, 26, (0.35, 0.85), 11, 1.5 * f, swap=True, round_=0))
    if k.lod < 2:
        c.add(n + "2" + x, "Glow", crack(k, b.core(k, 0.97, 9, (-0.06, 1.0), 5, 0, 8), b.m[:, 2], [b.point(t * b.size, q, 1) for t, q in ((0.20, 122), (0.38, 100), (0.50, 108), (0.62, 88))], 0.75 * f, 0.9, 2, 1.6 * f), part="seam", until=1)
    # ---- the paw
    j = n + "3" + x
    g = arr((W[0], W[1], 0))
    m = euler(0, 0, s * (9 if n == "F" else 14))  # toes look a little outwards
    P = lambda *p: g + m @ arr((s * p[0], p[1], p[2]))
    c.add(j, "Joint", k.ball(11 * f, 10, W), until=1)
    body = gem(k, [(P(0, 9 * f, 8 * f), w * 0.72, 8 * f), (P(0, -1 * f, 9 * f), w * 0.97, 9.5 * f), (P(0, -12 * f, 7.5 * f), w * 1.0, 7.6 * f), (P(0, -18 * f, 5.5 * f), w * 0.92, 5.4 * f)], 10, 0.5, 9)
    body.v[:, 2] = np.maximum(body.v[:, 2], 0)
    c.add(j, "Deep", body)
    for i in range(4):
        q = (i + 0.5) / 2 - 1  # from the inner to the outer toe
        l, wide = (1.0 - 0.20 * abs(q) ** 1.5) * f, w * 0.245
        h = euler(0, 0, -s * q * 20)
        R = lambda *p: P(q * w * 0.76, -12 * f, 0) + m @ h @ arr((s * p[0], p[1], p[2]))
        c.add(j, "Deep", k.stone([R(u * wide * e, y * l, z * f) for u in (-1, 1) for y, z, e in ((6, 0, 0.9), (6, 15, 0.62), (-5, 15.5, 0.70), (-13, 10, 0.86), (-14, 0, 0.98), (0, 6, 1.06), (-9, 5, 1.08))], 0.6))
        c.add(j, "Claw", k.stone([R(u * wide * e, y * l, z * f) for u in (-1, 1) for y, z, e in ((-10, 0, 0.84), (-10.5, 9.8, 0.66), (-16, 9.4, 0.60), (-20.5, 5.0, 0.60), (-22.5, 0, 0.66), (-16, 0, 0.94), (-15, 4.5, 0.94))], 0.8))
    cap = Bone(P(0, 5 * f, 13 * f), P(0, -17 * f, 8 * f), [(0, 11 * f), (0.5, 13 * f), (1, 11 * f)], (0, 0, 1), 0.62)
    cap.m = basis(cap.b - cap.a, (0, 0, 1))
    c.add(j, "Snow", drape(k, lambda u, v, l: cap.point(u, 90 + (v - 90) * w / (13.5 * f), l), (0, cap.size * 0.86), (38, 142), 1.7 * f, 5, 8, (0.16, 0.16), 4, 1.0 * f, swap=False), until=1)
    for dx, dy, size, lean in (((-5, -5, 15, -0.25), (4, -7, 20, 0.10), (11, -2, 13, 0.45)) if n == "F" else ((-3, -5, 12, -0.1), (5, -3, 14, 0.3))):
        c.add(j, "Shard", shard(k, P(dx * f, dy * f, 15 * f), m @ arr((s * lean, -0.34, 0.9)), size, size * 0.27, (0, -1, 0.3), 0.7, 0.3))


def head(c, k):
    P = lambda *p: O + p
    both_ = lambda fn: [fn(s) for s in (1, -1)]
    c.add("Head", "Deep", gem(k, [(P(0, 6, 0), 12, 11), (P(0, -7, 2), 15, 12), (P(0, -20, 0), 12, 9), (P(0, -31, -3), 8, 6)], 9, 0.5))
    c.add("Head", "Deep", k.stone([P(x * u, y, z) for u in (-1, 1) for x, y, z in ((3.4, -19, 11), (4.6, -27, 6), (3.6, -36, 2), (5.4, -35, -2.5), (6.8, -27, -2), (4.5, -18, 2))] + [P(0, -20, 12), P(0, -36.5, 3.2)], 0.5))
    c.add("Head", "Joint", k.stone([P(x * u, y, z) for u in (-1, 1) for x, y, z in ((3.0, -36, 1.2), (2.2, -38.4, -0.4), (1.2, -37.8, -3.0), (3.4, -34, -3.0))], 0.3), until=1)
    # ---- jaw
    c.add("Jaw", "Deep", k.stone([P(x * u, y, z) for u in (-1, 1) for x, y, z in ((11, -5, -8), (12.5, -9, -13), (8.5, -24, -11), (5.5, -32, -10), (4.5, -30, -14.5), (8, -14, -18), (7, -4, -16))], 0.5))
    c.add("Jaw", "Joint", gem(k, [(P(0, -3, -9), 9, 5), (P(0, -18, -8.5), 8, 3.4), (P(0, -29, -8.2), 5, 2.2)], 7, 0), until=1)
    for s in (1, -1):
        M = lambda *p: O + arr((s * p[0], p[1], p[2]))
        st = lambda pts, w=0.4: k.stone([M(*p) for p in pts], w)
        # the brow: two slabs that meet over the nose and throw a shadow on the eyes
        c.add("Head", "Frost", st([(1.4, -28, 8.0), (1.4, -24, 12.5), (13.5, -19.5, 11.5), (15.5, -15, 9.0), (19, -3, 15), (17.5, -2, 19), (8, -6, 19), (1.5, -14, 17), (13.0, -18, 7.8), (2.2, -26.5, 6.4)], 0.5))
        c.add("Head", "Snow", drape(k, lambda u, v, l: M(lerp(1.5, 15.5, v), lerp(-22, 0, u), lerp(14.8, 18.8, u) + 1.4 * math.sin(math.pi * v) - 2.6 * v + l), (0, 1), (0, 1), 1.1, 4, 6, (0.0, 0.16), 3, 0.5), until=1)
        # eye socket, eye, cheek, lip
        c.add("Head", "Joint", st([(5, -24.6, 7.5), (13.6, -16, 9), (14.6, -14, 1.5), (6.2, -25.0, 1.4), (8, -14, 4)], 0))
        c.add("Head", "Glow", eye(k, M(9.9, -21.0, 4.7), (s * 0.62, -0.78, 0), 3.5, 20, s, 0.44), part="eye")
        c.add("Head", "Deep", st([(5.6, -33, -3.5), (7.4, -25.5, 1.4), (14.8, -15.6, 1.8), (17.5, -9, -2), (15, -9, -9), (7.5, -28, -8), (5.2, -33, -7.2), (10, -20, -9)]))
        c.add("Head", "Deep", st([(13.5, -15, 3.5), (18.2, -6, 8), (20.5, 2, 2), (18, 3, -9), (13.5, -5, -12), (17, -9, -6), (19.5, -3, 0)]))
        c.add("Head", "Frost", st([(16.5, -3, 15), (15, 6, 17), (19, 9, 8), (21.5, 3, 5), (19, -5, 7), (20, 1, 11)]), until=1)
        # teeth of ice on the lip, a beard of ice under the jaw
        for i, (x, y, l) in enumerate(((3.2, -34.6, 6.5), (5.6, -32.4, 11.5), (7.0, -28.4, 7.5), (8.6, -25.0, 10.0), (10.6, -21.0, 6.5))):
            c.add("Head", "Shard", icicle(k, M(x, y, -5.6), l, 1.7, (s * 0.10, -0.08, 0)), until=1 if i in (0, 2, 4) else 2)
        for i, (x, y, l) in enumerate(((2.0, -29.5, 9), (5.2, -25, 14), (7.2, -18, 10), (8.0, -11, 13))):
            c.add("Jaw", "Shard", icicle(k, M(x, y, -13.4 - 0.25 * (30 + y) * 0.6), l, 2.1, (s * 0.12, 0.10, 0)), until=1 if i in (0, 2) else 2)
        # the crest over the head
        for x, y, z, dx, dy, dz, l, r in ((4.5, -15, 15, 0.16, 0.52, 0.84, 17, 4.2), (10.5, -11, 15, 0.42, 0.60, 0.68, 15, 4.0), (16, -4, 13, 0.72, 0.60, 0.42, 14, 3.8), (7, -4, 16, 0.24, 0.78, 0.60, 21, 5.0)):
            c.add("Head", "Shard", shard(k, M(x, y, z), (s * dx, dy, dz), l, r, (s * 0.4, -0.6, 0.6), 0.6), until=2 if l > 16 else 1)
        # a crescent of ice on the cheek
        cy, cz, R = -20.0, -3.5, 19.5
        path, width = [], []
        for t in np.linspace(0, 1, 9):
            a = math.radians(lerp(104, -122, t))
            out = 18.5 + 4.0 * math.sin(math.pi * t) ** 0.8 + 0.46 * (R - R * math.cos(a)) * (0.8 + 0.3 * t)
            path.append(M(out, cy + R * math.cos(a), cz + R * math.sin(a) * (1.0 + 0.12 * t)))
            width.append(0.25 + 8.2 * math.sin(math.pi * min(1, 0.02 + 0.96 * t ** 0.9)) ** 0.75)
        horn = k.blade(path, width, 0.44, 6, (s, 0.45, 0.1), 34)
        u = np.linspace(0, 1, len(horn.v))
        horn.tint = arr([lerp(rgb_ice(abs(2 * t - 1)), ice(0.25 + 0.5 * abs(2 * t - 1)), 0.6) for t in u])
        c.add("Head", "Shard", horn)
        c.add("Head", "Frost", st([(15, -6, 4), (16, 2, 3), (16, 2, -9), (15, -7, -10), (24, -6, 1), (24.5, -1, -2), (24, -5, -7)], 0.5))
    c.add("Head", "Shard", shard(k, P(0, -18, 15), (0, 0.46, 0.88), 20, 5.2, (0, -1, 0.5), 0.62))
    c.add("Head", "Shard", shard(k, P(0, -7, 17), (0, 0.72, 0.70), 25, 6.4, (0, -1, 0.9), 0.62))


def rgb_ice(t):
    return lerp(arr((0.30, 0.56, 0.88)), arr((0.86, 0.94, 1.0)), t)


def body(c, k):
    for j, y0, y1 in (("Neck", -73, -50), ("Chest", -56, -4), ("Torso", -14, 26), ("Pelvis", 18, 72)):
        c.add(j, "Deep", T.core(k, y0, y1, 0.95, 12, 5))
    joint = lambda y: "Neck" if y < -54 else "Chest" if y < -12 else "Torso" if y < 18 else "Pelvis"
    # ---- flanks and belly: old stone in the ice, each scale under the one before
    for y0, y1, rows in ((-52, -26, ((-62, -22), (-24, 16))), (-30, -2, ((-64, -24), (-26, 18))), (-6, 20, ((-62, -22), (-24, 18), (14, 44))), (16, 42, ((-62, -20), (-22, 20), (16, 46))), (38, 62, ((-56, -12), (-14, 34)))):
        for i, (a0, a1) in enumerate(rows):
            for m in (0, 1):
                q0, q1 = (a0, a1) if not m else (180 - a1, 180 - a0)
                d = k.u(-2, 2)
                c.add(joint((y0 + y1) / 2), "Deep", T.mail(k, y0 + d, y1 + d, q0, q1, (0.2, 2.6), 4.5, 1.6, 3.5, 0.84, 0.82, 0.5), until=1)
    for y0, y1, w in ((-46, -28, 22), (-12, 8, 30), (5, 25, 27), (22, 42, 24)):
        c.add(joint((y0 + y1) / 2), "Deep", T.mail(k, y0, y1, -90 - w, -90 + w, (0.2, 2.2), 4.5, 1.6, 2.5, 0.84, 0.84, 0.5), until=1)
    # ---- the back: broken plates of ice with snow on them
    for i, (y0, y1) in enumerate(((-66, -48), (-52, -28), (-32, -8), (-12, 12), (8, 30), (26, 48), (44, 66))):
        for m in (0, 1):
            for a0, a1, part in ((26, 62, 1), (56, 92, 2)):
                q0, q1 = (a0, a1) if not m else (180 - a1, 180 - a0)
                d = k.u(-2.5, 2.5)
                c.add(joint((y0 + y1) / 2), "Frost", T.mail(k, y0 + d, y1 + d, q0, q1, (0.6, 5.2), 6.0, 2.0, 6.0, 0.80, 0.62, 0.5), until=part)
    for j, y0, y1, low, lift, n in (("Neck", -70, -50, 36, 3.0, 4), ("Chest", -54, -8, 30, 4.4, 8), ("Torso", -14, 24, 34, 4.4, 7), ("Pelvis", 16, 66, 30, 4.0, 8)):
        for m in (0, 1):
            fn = (lambda y, a, l: T.point(y, a, l)) if not m else (lambda y, a, l: T.point(y, 180 - a, l))
            c.add(j, "Snow", drape(k, fn, (y0, y1), (91, low + k.u(-3, 3)), 2.5, 6, 2 * n + 2, (0.0, 0.30), n, lift))
    # ---- the ridge
    row = [(-58, 16, 6.0), (-48, 24, 8.6), (-35, 25, 9.0), (-23, 36, 12.5), (-7, 33, 12.0), (8, 37, 12.6), (25, 26, 9.6), (38, 27, 9.2), (52, 17, 7.0), (64, 15, 5.6)]
    crest = lambda y: "Neck" if y < -54 else "Crest1" if y < -12 else "Crest2" if y < 18 else "Crest3"
    for i, (y, l, r) in enumerate(row):
        c.add(crest(y), "Shard", shard(k, T.point(y, 90, -2), (k.u(-0.10, 0.10), 0.60 + k.u(-0.05, 0.05), 0.80), l * 1.10, r, (1, 0, 0), 0.50, 0.5, hue=k.u(0, 0.8)))
        for s in (1, -1):
            for a, f, back, last in ((66, 0.74, 6.5, 2), (47, 0.50, 2.0, 1), (30, 0.36, 8.0, 0)):
                if a == 30 and (i < 2 or i > 7):
                    continue
                q = a if s > 0 else 180 - a
                at = T.point(y + back, q, 2.5)
                d = T.out(y + back, q) * 0.75 + arr((0, 0.72 + k.u(-0.06, 0.06), 0.30))
                c.add(crest(y + 1), "Shard", shard(k, at, d, l * f * k.u(0.9, 1.1), r * f * 1.04, T.out(y, q), 0.6, 0.4, hue=k.u(0, 1)), until=last)
    # ---- the core under the sternum, and the two plates that close it
    top = T.point(-32, -90)[2]
    ring = [(math.cos(a) * 9.5, -32 + math.sin(a) * 11, top + 3) for a in np.linspace(0, 2 * math.pi, 7)[:-1]]
    c.add("Chest", "Ember", k.stone(ring + [(x * 0.84, -32 + (y + 32) * 0.84, top - 6) for x, y, _ in ring] + [(0, -33.5, top - 15), (1.5, -30, top - 13.5)], 0.5), part="core")
    for i in range(6):  # a cage of dark ribs
        a = 2 * math.pi * (i + 0.5) / 6
        p = lambda r, z: (math.cos(a) * r, -32 + math.sin(a) * r * 1.16, z)
        c.add("Chest", "Deep", k.blade([p(13.5, top + 6), p(12.4, top - 3), p(8.4, top - 9.5)], [4.4, 3.2, 0.6], 0.55, 4, (math.cos(a), math.sin(a), 0)), until=1)
    for s, x in ((1, "_L"), (-1, "_R")):
        h = lambda *p: (s * p[0], p[1], top + p[2])
        c.add("Gate" + x, "Deep", k.stone([h(*p) for p in ((13, -45, 3), (13, -20, 3), (14.5, -33, 4), (11.5, -45, -5), (11.5, -21, -5), (0.8, -42, -13), (0.8, -27, -13.5), (1.2, -33, -18), (9, -33, -12.5))], 0.6))
        c.add("Gate" + x, "Frost", k.stone([h(*p) for p in ((12.5, -44, -3), (11.5, -47, -6), (1.0, -44.5, -13.5), (3, -43, -9.5), (9, -42, -3.4), (6, -46.4, -9.5))], 0.4), until=1)


def tail(c, k):
    r = [13.5, 10.8, 8.0, 3.2]
    for i in range(3):
        a, b = arr(TAIL[i]), arr(TAIL[i + 1])
        d = unit(b - a)
        up = unit(arr((0, 0, 1)) - d * d[2])
        q = Bone(a - d * 2, b + d * 1.5, [(0, r[i]), (0.3, r[i] * 1.06), (1, r[i + 1])], up, 0.86)
        j = f"Tail{i + 1}"
        c.add(j, "Deep", q.core(k, 0.95, 9, (0, 1), 4, 0.5, 0))
        for a0, a1 in ((-40, 20), (160, 220)):
            c.add(j, "Deep", q.mail(k, 0.06 * q.size, 0.98 * q.size, a0, a1, (0.3, 1.8), 3, 1.2, 2, 0.8, 0.8, 0.4), until=1)
        for t0, t1 in ((0.0, 0.56), (0.44, 1.02)):
            c.add(j, "Frost", q.mail(k, t0 * q.size, t1 * q.size, 26, 154, (0.5, 3.0), 3.6, 2.4, 3.5, 0.8, 0.60, 0.4))
        c.add(j, "Snow", drape(k, q.point, (0.0, q.size * 0.92), (14, 166), 1.8, 6, 9, (0.14, 0.14), 4, 2.2), until=1)
        for t, l in ((0.14, 1.0), (0.44, 0.9), (0.74, 0.76)):
            s = (13 - 2.4 * i) * l
            c.add(j, "Shard", shard(k, q.point(t * q.size, 90, 1), d * 0.72 + up * 0.72, s * 1.15, s * 0.34, up - d, 0.6, 0.3, hue=k.u(0, 1)), until=2 if t < 0.5 else 1)
            for e in (48, 132):
                c.add(j, "Shard", shard(k, q.point((t + 0.12) * q.size, e, 1), d * 0.75 + (q.point(5, e, 1) - q.point(5, e, 0)) * 0.7, s * 0.66, s * 0.22, up, 0.6, 0.3, hue=k.u(0, 1)), until=0)


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 32, 70))
    J("Torso", "Pelvis", (0, 18, 78))
    J("Chest", "Torso", (0, -10, 84))
    J("Neck", "Chest", (0, -50, 82))
    J("Head", "Neck", O)
    J("Jaw", "Head", O + (0, -5, -8))
    J("Crest1", "Chest", (0, -34, 104))
    J("Crest2", "Torso", (0, 3, 106))
    J("Crest3", "Pelvis", (0, 34, 92))
    for i in range(3):
        J(f"Tail{i + 1}", "Pelvis" if i == 0 else f"Tail{i}", TAIL[i])
    top = T.point(-32, -90)[2]
    for s, x in ((1, "_L"), (-1, "_R")):
        J("Gate" + x, "Chest", (s * 13.5, -32, top + 2))
        for n, p in LEG.items():
            last = "Chest" if n == "F" else "Pelvis"
            for i in range(3):
                J(f"{n}{i + 1}{x}", last, arr(p[i]) * (s, 1, 1))
                last = f"{n}{i + 1}{x}"
    body(c, k)
    tail(c, k)
    head(c, k)
    for s, x in ((1, "_L"), (-1, "_R")):
        for n in "FB":
            leg(c, k, n, s, x)
    for n in PLATES:
        J(n, "Root", SNOW.centre(n))
    field(c, k)
    marks(c)


# ------------------------------------------------------------------------------------ the snow it sleeps under
SNOW = Crust(arr([(-136, 0, 34), (-126, 12, 56), (-112, 31, 70), (-97, 45, 80), (-76, 52, 92), (-50, 67, 104), (-20, 77, 108), (6, 71, 102), (30, 63, 94), (54, 45, 80), (80, 35, 62), (104, 19, 46), (122, 8, 30), (134, 0, 18)]),
             (-136, -97, -71, -40, -6, 28, 62, 96, 134),
             ((0.0, 0.50, 1.03), (0.0, 0.50, 1.03), (0.12, 0.54, 1.03), (0.10, 0.52, 1.03), (0.10, 0.52, 1.03), (0.10, 0.52, 1.03), (0.12, 1.03), (0.0, 1.03)))
PLATES = SNOW.plates


def bank(x, y):
    """The snow that always lies around."""
    e = math.hypot(x / 92, y / 130)
    h = 8.5 * float(smoothstep(0.92, 1.14, e) * smoothstep(1.95, 1.2, e)) * (0.62 + 0.5 * float(noise(arr([(x, y, 0)]), 0.03, 91, 2)[0]))
    return h * (1 - 0.75 * float(smoothstep(-70, -115, y) * smoothstep(64, 36, abs(x)))) + 0.5 * float(smoothstep(2.0, 1.7, e))


def field(c, k):
    for n, (i, j, s) in PLATES.items():
        m = SNOW.normal(n)
        c.add(n, "Snow", SNOW.sheet(k, n, 5.6), dormant=True, part="crust")
        for a, b, l in ((0.3, 0.35, 15), (0.72, 0.6, 20), (0.5, 0.8, 11)):
            if (i * 5 + j * 3 + (s > 0) + int(l)) % 3 == 0 and i > 0:
                c.add(n, "Shard", shard(k, SNOW.at(i, j, s, a, b) - m * 2, m * 0.7 + arr((0, 0.35, 0.55)), l, l * 0.24, (0, -1, 0.3), 0.7, 0.3, hue=k.u(0, 0.6)), dormant=True, part="crust", until=1)
    # cracks of light between the plates of the head
    for s in (1, -1):
        for i, j in ((0, 0), (1, 0), (0, 1)):
            n = k.n(13, 5)
            path = [SNOW.at(i, j, s, u, 1.0) for u in np.linspace(0, 1, n)]
            edge = [SNOW.at(i, j, s, 1.0, v) for v in np.linspace(0, 1, n)]
            for line in (path, edge):
                line = [p + arr((k.u(-1.1, 1.1), k.u(-1.1, 1.1), k.u(-0.4, 0.5))) for p in line]
                c.add("Root", "Glow", k.tube(line, [0.75 * (0.35 + 0.65 * abs(math.sin(2.1 * q + i + 2 * j))) for q in range(n)], 4, smooth=False), dormant=True, part="crack" if i == 0 and j == 0 else "crack2")
    rho, n = (0.0, 0.55, 0.92, 1.03, 1.14, 1.3, 1.55, 1.95, 2.1), k.n(44, 14)
    g = np.zeros((len(rho), n + 1, 3))
    for a, r in enumerate(rho):
        for b in range(n + 1):
            t = 2 * math.pi * b / n
            x, y = math.cos(t) * r * 92, math.sin(t) * r * 130
            g[a, b] = (x, y, bank(x, y) - 0.9 * (r > 2))
    c.add("Root", "Snow", k.sheet(g, 0.5, 60), dormant=True, part="field")
    for x, y, l, tilt in ((118, -58, 30, 0.35), (-126, -40, 38, -0.3), (134, 30, 46, 0.25), (-132, 62, 50, -0.2), (96, 118, 34, 0.3), (-84, 128, 28, -0.4), (-104, -112, 20, -0.5)):
        for q in range(3):
            d = (tilt + k.u(-0.35, 0.35), k.u(-0.3, 0.3), 1)
            c.add("Root", "Shard", shard(k, (x + k.u(-9, 9), y + k.u(-9, 9), bank(x, y) - 2), d, l * (1, 0.66, 0.45)[q], l * (0.20, 0.17, 0.14)[q], (0, -1, 0.2), 0.7, 0.4, hue=k.u(0, 0.7)), dormant=True, part="field", until=2 if q == 0 else 1)
        c.add("Root", "Frost", k.rock((l * 0.9, l * 0.7, l * 0.34), 0.5, 14, (x + 8, y - 6, bank(x, y) + l * 0.03)), dormant=True, part="field", until=1)


def marks(c):
    top = T.point(-32, -90)[2]
    c.socket("Head", "Head", O + (0, -30, 5))
    c.socket("CoreExpose", "Chest", (0, -34, top - 12), (0, -0.6, -1))
    c.socket("SternumCore", "Chest", (0, -33, top - 10), (0, 0, -1))
    c.socket("BreathFrost", "Jaw", O + (0, -37, -8))
    c.socket("IceSeam", "Root", (0, -98, 42), (0, 0, 1))
    c.socket("GlacialDust", "Root", (0, 0, 2), (0, 0, 1))
    c.socket("Pulse", "Root", (0, -60, 3), (0, 0, 1))
    c.socket("Landing", "Torso", T.point(3, 90, 6), (0, 0, 1))
    c.socket("Recovery", "Root", (0, -108, 2))
    for i, y in enumerate((-32, 0, 34)):
        c.socket(f"BackCrest_{i + 1}", f"Crest{i + 1}", T.point(y, 90, 24), (0, 0, 1))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.socket("IceCheek" + x, "Head", O + (s * 24, -4, -4), (s, 0, 0))
        for i, n in enumerate("FB"):
            h, kn, a = (arr(p) * (s, 1, 1) for p in LEG[n])
            w = WIDE[n]
            c.socket(f"Foot_{i * 2 + (1 if s > 0 else 2)}", f"{n}3{x}", (a[0], a[1] - 8, 0.5), (0, 0, -1))
            c.proxy(f"Arm{n}{x}", f"{n}1{x}", lerp(h, kn, 0.5), (w * 1.9, 40 if n == "F" else 30, w * 1.9), basis(kn - h))
            c.proxy(f"Shin{n}{x}", f"{n}2{x}", lerp(kn, a, 0.5), (w * 1.9, w * 2.0, 30 if n == "F" else 24))
            c.proxy(f"Paw{n}{x}", f"{n}3{x}", (a[0], a[1] - 9, 8), (w * 2.1, w * 2.8, 16))
    c.proxy("Chest", "Chest", (0, -28, 88), (62, 52, 54))
    c.proxy("Loin", "Torso", (0, 10, 82), (58, 36, 50))
    c.proxy("Rear", "Pelvis", (0, 46, 66), (44, 44, 40))
    c.proxy("Skull", "Head", O + (0, -14, 2), (40, 44, 32))
    for i in range(3):
        a, b = arr(TAIL[i]), arr(TAIL[i + 1])
        c.proxy(f"Tail{i + 1}", f"Tail{i + 1}", lerp(a, b, 0.5), (22 - 5 * i, float(np.linalg.norm(b - a)), 20 - 5 * i), basis(b - a))


VIEWS = {"face": ((60, -230, 50), (0, -50, 72), 36, None), "late": ((170, -230, 30), (0, 0, 62), 46, None), "side": ((370, 0, 60), (0, 6, 62), 34, None), "front": ((0, -370, 60), (0, 0, 66), 30, None), "rear": ((-190, 250, 110), (0, 10, 55), 40, None), "low": ((60, -170, 8), (0, -30, 62), 52, None), "visit": ((40, -290, 16), (0, -20, 50), 48, None), "above": ((210, -240, 190), (0, 0, 20), 46, None)}
AVATAR = (40, -160, 0)
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
READY = {"Pelvis": (-1, 0, 0), "Neck": (3, 0, 3), "Head": (4, 0, 5), "Jaw": (2, 0, 0)}
SLEEP = {"Pelvis": (8, 0, 0, 0, 3, -46), "Torso": (1, 0, 0), "Chest": (-1, 0, 0), "Neck": (-5, 0, 0), "Head": (-3, 0, 0), "Tail1": (26, 0, 8), "Tail2": (9, 0, 14), "Tail3": (4, 0, 16), **both("Gate", (0, 0, 0)), "Crest1": (-6, 0, 0, 0, 0, -3), "Crest2": (-6, 0, 0, 0, 0, -4), "Crest3": (-6, 0, 0, 0, 0, -3)}


def over(n):
    """Where a plate of snow ends: flat on the bank around, as (turn, shift) from where it lies at first."""
    i, j, s = PLATES[n]
    p = SNOW.centre(n)
    if i == 0:
        q = arr((s * (48 if j == 0 else 84), -128 if j == 0 else -104, 0))
    else:
        d = arr((p[0] * 1.35 + s * 16, p[1] * (0.95 if i < 7 else 1.2), 0))
        q = d * ((1.16 if j else 1.50) / math.hypot(d[0] / 92, d[1] / 130))
    q[2] = bank(q[0], q[1]) + (2.0 if j else 3.6)
    return SNOW.lie(n, q)


def clips(rig):
    den = {leg: (tuple(arr(p) - rig.rest(leg)), r) for leg, (p, r) in {"F_L": ((40, -60, 14), (0, 0, 6)), "F_R": ((-38, -64, 14), (0, 0, -6)), "B_L": ((37, 32, 11), (0, 0, 12)), "B_R": ((-37, 32, 11), (0, 0, -12))}.items()}
    b = Beast(rig, 110, READY, STANCE, SLEEP, den, spine=("Pelvis", "Chest", "Neck", "Head"), tail=("Tail1", "Tail2", "Tail3"), jaw="Jaw", seam=0.8, dim=0.0, channels=("eye", "core", "seam"), lag=(24, 6, 0.8))
    end = {n: over(n) for n in PLATES}

    def after(c):  # the broken snow stays where it fell
        for n, (r, p) in end.items():
            c.key(0, n, r=r, p=p)
        return c.show(0, "crack", False).show(0, "crack2", False)

    d = b.dormant(8, 0.5, 0.0)
    d.show(0, "crack", False).show(0, "crack2", False)
    w8 = 2 * math.pi / 8
    d.add(lambda t: {n: (0, 0, 0, 0, 0, 0.45 * math.sin(w8 * t - 0.25 * PLATES[n][0]) * (PLATES[n][0] > 0)) for n in PLATES})

    # ---- 13 s
    T_ = 13.0
    c = b.asleep("Reveal", T_)
    for part, t1 in (("crack", 1.5), ("crack2", 3.45)):
        c.show(0, part, False).show(0.6, part, True).show(t1, part, False)
        for t, v in ((0.6, 0.0), (0.95, 1.3), (1.4, 0.5), (2.2, 0.35), (3.0, 1.4), (T_, 0)):
            c.light(t, part, v)
    # 0-3: two lids of snow slip and two eyes look out; then all the snow lifts, as if it weighed less
    for t, v in ((1.35, 0), (1.75, 1.0), (2.45, 1.0), (2.55, 0.0), (2.72, 1.1), (T_, 1.0)):
        c.light(t, "eye", v)
    FALL = 7.7  # the pulse lets go
    for n, (i, j, s) in PLATES.items():
        r, p = end[n]
        far = arr((p[0], p[1], 0))
        late = 0.11 * i + (0.05 if s < 0 else 0)
        c.key(0.0, n, r=(0, 0, 0), p=(0, 0, 0))
        if i == 0 and j == 0:  # the lids
            c.key(1.1 + late, n, r=(0, 0, 0), p=(0, 0, 0)).key(1.35 + late, n, r=(2, 0, 0), p=(0, -2, 0.5), ease="io").key(2.0 + late, n, r=(r[0] * 0.55, r[1] * 0.4, r[2] * 0.4), p=(s * 7, -15, -21), ease="in")
            c.key(3.1, n, r=(r[0] * 0.55, r[1] * 0.4, r[2] * 0.4), p=(s * 7, -15, -21)).key(4.0, n, r=r, p=p, ease="out")
            continue
        lift = (1.0 + 0.10 * i) * (1 if j == 0 or i > 5 else 0.5)
        c.key(1.9 + late, n, r=(0, 0, 0), p=(0, 0, 0)).key(2.9 + late * 0.5, n, r=(0.6 * s, 0.9 * s, 0), p=(0, 0, 2.6 * lift), ease="sine")
        t0 = {0: 3.35, 1: 3.45 if j else 3.55, 2: 3.4 if j else 4.2}.get(i, (4.5 if j else 4.7) + 0.12 * (i - 3)) + (0.95 if s < 0 and i in (1, 2) and j else 0)
        if j or i in (0, 6, 7):  # the low ones are pushed aside by the limbs
            c.key(t0, n, r=(0.6 * s, 0.9 * s, 0), p=(0, 0, 2.8 * lift)).key(t0 + 0.55, n, r=arr(r) * 0.45, p=far * 0.5 + (0, 0, max(6, p[2] * 0.3 + 12)), ease="out").key(t0 + 1.25, n, r=r, p=p, ease="land")
        else:  # the high ones float off in the pulse and fall when it ends
            up = 34 + 7 * math.sin(3 * i + s)
            c.key(t0, n, r=(0.6 * s, 0.9 * s, 0), p=(0, 0, 2.8 * lift)).key(t0 + 1.3, n, r=arr(r) * 0.30 + (6, 0, 9 * s), p=far * 0.62 + (0, 0, up), ease="io")
            c.key(FALL + 0.08 * i, n, r=arr(r) * 0.55 + (11, 5 * s, 20 * s), p=far * 0.95 + (0, 0, up + 9), ease="sine").key(FALL + 0.85 + 0.08 * i, n, r=r, p=p, ease="land")
    # 3-6: a paw, the head, the other paw
    at = lambda leg, x, y, z=0: tuple(arr((x, y, z + LEG[leg[0]][2][2])) - rig.rest(leg))
    c.foot(3.0, "F_L", *den["F_L"]).foot(3.55, "F_L", p=at("F_L", 48, -80, 34), r=(16, 0, 14), ease="io").foot(4.0, "F_L", p=at("F_L", 42, -78), r=(0, 0, 8), ease="in")
    c.foot(3.95, "F_R", *den["F_R"]).foot(4.5, "F_R", p=at("F_R", -48, -84, 32), r=(16, 0, -14), ease="io").foot(4.95, "F_R", p=at("F_R", -42, -82), r=(0, 0, -8), ease="in")
    c.step(8.1, 8.75, "F_L", (0, 0, 0), 13, toe=8).step(8.9, 9.55, "F_R", (0, 0, 0), 13, toe=8)
    c.step(6.3, 7.0, "B_L", at("B_L", 31, 40), 8, (0, 0, 6), toe=6).step(7.1, 7.75, "B_R", at("B_R", -31, 40), 8, (0, 0, -6), toe=6)
    c.step(9.5, 10.0, "B_L", (0, 0, 0), 6, toe=5).step(9.95, 10.45, "B_R", (0, 0, 0), 6, toe=5)
    for t, leg in ((4.0, "F_L"), (4.95, "F_R"), (7.0, "B_L"), (7.75, "B_R"), (8.75, "F_L"), (9.55, "F_R"), (10.0, "B_L"), (10.45, "B_R")):
        c.mark(t, "FOOT_" + leg)
    K = lambda n, *keys: [c.key(t, n, r=v[:3], p=v[3:] if len(v) > 3 else None, ease=e) for t, v, e in keys]
    K("Pelvis", (2.9, SLEEP["Pelvis"], "io"), (4.1, (4, 2, 1, 0, 1, -43), "heavy"), (5.1, (-2, -2, -1, 0, -2, -40), "sine"), (6.4, (-12, 0, 0, 0, -3, -31), "sine"), (7.9, (-3, 0, 0, 0, -6, -12), "sine"), (9.1, (2, 0, 0, 0, -2, -3), "sine"), (10.5, (-5, 0, 0, 0, 2, -1), "heavy"), (11.3, (-6, 0, 0, 0, 2, -1), "io"), (12.6, (*READY["Pelvis"][:3], 0, 0, 0), "sine"))
    K("Torso", (3.0, SLEEP["Torso"], "io"), (4.2, (-3, 0, 2), "heavy"), (6.4, (-4, 0, 0), "sine"), (9.2, (2, 0, 0), "sine"), (10.6, (-2, 0, 0), "sine"), (12.6, (0, 0, 0), "sine"))
    K("Chest", (3.0, SLEEP["Chest"], "io"), (4.1, (-6, 0, 3), "heavy"), (5.1, (-5, 0, -3), "sine"), (6.4, (-6, 0, 0), "sine"), (9.2, (4, 0, 0), "sine"), (10.6, (-6, 0, 0), "heavy"), (12.6, (0, 0, 0), "sine"))
    K("Neck", (3.3, SLEEP["Neck"], "io"), (4.3, (-16, 0, 4), "heavy"), (5.4, (-8, 0, -5), "sine"), (6.6, (-4, 0, 2), "sine"), (9.0, (12, 0, 0), "sine"), (10.5, (-14, 0, 0), "heavy"), (11.4, (-13, 0, 0), "io"), (12.7, READY["Neck"], "sine"))
    K("Head", (3.2, SLEEP["Head"], "io"), (4.2, (-10, 0, 6), "heavy"), (4.6, (-6, 10, -4), "io"), (5.0, (-8, -9, 4), "io"), (5.7, (6, 0, -6), "sine"), (6.8, (4, 0, 4), "sine"), (9.0, (14, 0, 0), "sine"), (10.5, (-14, 0, 0), "heavy"), (11.4, (-13, 0, 0), "io"), (12.8, READY["Head"], "sine"))
    K("Jaw", (3.5, (0, 0, 0), "io"), (4.3, (16, 0, 0), "out"), (5.2, (3, 0, 0), "io"), (9.9, (0, 0, 0), "io"), (10.6, (26, 0, 0), "out"), (11.4, (22, 0, 0), "io"), (12.2, READY["Jaw"], "io"))
    for i, n in enumerate(("Tail1", "Tail2", "Tail3")):
        K(n, (4.6 + 0.1 * i, SLEEP[n], "io"), (6.6 + 0.15 * i, (14 - 5 * i, 0, -10), "sine"), (8.6 + 0.15 * i, (-2, 0, 9), "sine"), (10.4 + 0.1 * i, (8, 0, -3), "sine"), (12.7, (0, 0, 0), "sine"))
    for i, n in enumerate(("Crest1", "Crest2", "Crest3")):  # the ridge spreads from the neck to the tail
        K(n, (8.9 + 0.2 * i, SLEEP[n], "io"), (10.3 + 0.15 * i, (9, 0, 0, 0, 0, 3), "over"), (11.5, (8, 0, 0, 0, 0, 2.5), "io"), (12.8, (0, 0, 0, 0, 0, 0), "sine"))
    shake = lambda t: float(smoothstep(8.7, 9.0, t) * smoothstep(10.1, 9.6, t))  # it shakes the last snow off
    c.add(lambda t: {"Pelvis": (0, 2.6 * shake(t) * math.sin(15 * t), 0), "Chest": (0, 3.6 * shake(t) * math.sin(15 * t - 0.7), 0), "Head": (0, 6 * shake(t) * math.sin(15 * t - 1.6), 0), "Tail2": (0, 0, 7 * shake(t) * math.sin(15 * t + 1.0))} if 8.6 < t < 10.2 else {})
    c.add(lambda t: {"Pelvis": (0, 0, 0, 0.35 * math.sin(41 * t), 0, 0.3 * math.sin(53 * t))} if 2.9 < t < 4.0 else {})
    for t, v in ((3.0, 0.0), (4.4, 0.9), (5.2, 1.6), (7.6, 1.2), (8.4, 0.7), (10.5, 1.5), (T_, 0.8)):
        c.light(t, "seam", v)
    for t, v in ((4.0, 0.0), (4.8, 2.0), (7.5, 1.6), (8.2, 0.7), (10.5, 1.7), (T_, 1.0)):
        c.light(t, "core", v)
    for t, m in ((0.0, "DISCOVERED"), (0.7, "OMEN_START"), (1.75, "EYE_REVEAL"), (3.1, "PART_RELEASE"), (4.8, "PULSE_START"), (FALL, "PULSE_END"), (9.0, "ASSEMBLED"), (12.6, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)
    first = len(b.out)

    b.idle(8, 1.0, 0.8, extra=lambda t: {"Crest1": (0.9 * math.sin(2 * w8 * t - 0.6), 0, 0), "Crest2": (0.9 * math.sin(2 * w8 * t - 1.0), 0, 0), "Crest3": (0.8 * math.sin(2 * w8 * t - 1.4), 0, 0)})
    b.look(7, (3, 7, 16, 24))
    global STEP
    STEP = b.walk({"F_L": 0.0, "B_R": 0.14, "F_R": 0.5, "B_L": 0.64}, 40, 4.2, 15, 0.64, 9, bob=0.8, twist=0.7, roll=1.1, pitch=0.9, drop=3)
    # it draws back behind its crescents, then throws them up
    b.strike({"Pelvis": (2, 0, 0, 0, 17, -9), "Torso": (4, 0, 0), "Chest": (9, 0, 0), "Neck": (17, 0, -8), "Head": (15, 0, -10), "Crest1": (12, 0, 0), "Crest2": (12, 0, 0), "Crest3": (10, 0, 0), "Tail1": (16, 0, 0), "Tail2": (9, 0, 0)},
             {"Pelvis": (-10, 0, 0, 0, -20, 2), "Torso": (-5, 0, 0), "Chest": (-10, 0, 3), "Neck": (-21, 0, 7), "Head": (-26, 0, 9), "Jaw": (20, 0, 0), "Crest1": (-5, 0, 0), "Crest2": (-5, 0, 0), "Crest3": (-4, 0, 0), "Tail1": (-6, 0, 0), "Tail2": (-6, 0, 0)},
             feet={"F_R": ((-3, 14, 0), (0, 0, 0))}, feet2={"F_R": ((-3, -30, 0), (0, 0, 0)), "F_L": ((2, -18, 0), (0, 0, 0))}, t=(1.7, 0.55, 2.4), hold=0.6, hop=11)
    b.stagger({"Pelvis": (-6, 5, 5, 4, 9, -5), "Chest": (-7, 5, 5), "Neck": (-10, 3, 8), "Head": (-14, 10, 12), "Jaw": (14, 0, 0), "Crest1": (-9, 0, 0), "Crest2": (-9, 0, 0), "Crest3": (-9, 0, 0)}, 2.2)
    b.core({"Pelvis": (-9, 0, 0, 0, 6, 0), "Torso": (-4, 0, 0), "Chest": (-7, 0, 0), "Neck": (-10, 0, 0), "Head": (2, 0, 0), "Crest1": (10, 0, 0), "Crest2": (10, 0, 0), "Crest3": (8, 0, 0), "Gate_L": (0, -74, 0), "Gate_R": (0, 74, 0)}, 1.5)
    for q in b.out[first:]:
        after(q)
    return b.out


STEP = dict(stride=40 / 0.64, seconds=4.2)
RESET_SECONDS = 7.5
LOOK = {"Chest": (0.2, 10, 5), "Neck": (0.5, 20, 10), "Head": (1.0, 34, 20)}
MAPPING = {"SNOW_OVER_THE_EYES": ["Head", "Jaw"], "GLACIAL_RIDGE": ["Crest1", "Crest2", "Crest3", "Tail1", "Tail2", "Tail3"], "SNOW_FIELD_MASS": ["Pelvis", "Torso", "Chest", "Neck"], "DRIFTS_BESIDE_THE_HEAD": [f"F{i}{x}" for i in (1, 2, 3) for x in ("_L", "_R")], "DRIFTS_BEHIND": [f"B{i}{x}" for i in (1, 2, 3) for x in ("_L", "_R")], "FALSE_SNOW": list(PLATES), "SNOW_BANK_AND_SHARDS": ["Root"]}
LAMPS = [dict(socket="SternumCore", channel="core", color="#FFA735", range=52, power=6), dict(socket="Head", channel="eye", color=CYAN, range=26, power=3)]
NOTES = {"pose": "Measured standing on four feet on level ground. It never stands on two: the storyboard A06 shows a taller figure, the dossier and the board B06 rule.", "site": "The snow it sleeps under is its own false snow: 26 plates that crack and fall around it. No ground of the world moves.", "pulse": "PULSE_START and PULSE_END bracket the visible gravity pulse. Lifting a visitor is a service of the lab, opt-in, without damage; the clip never moves anybody."}
FX = {"Dormant": [dict(t=0, kind="mist", socket="GlacialDust", size=16, seconds=8, wide=230, rate=0.9, color="#E8F1FA")],
      "Reveal": [dict(t=0, kind="mist", socket="GlacialDust", size=16, seconds=9, wide=230, rate=0.9, color="#E8F1FA"), dict(t=1.15, kind="snow", socket="IceSeam", size=9, seconds=1.2, wide=56, rate=1.4), dict(t=1.9, kind="dust", socket="Recovery", size=9, seconds=0.5, wide=60, rate=1.6, color="#F2F7FC"),
                 dict(t=2.4, kind="snow", socket="GlacialDust", size=10, seconds=5.2, wide=170, rate=1.6, pull=-1.6), dict(t=3.3, kind="snow", socket="IceSeam", size=15, seconds=1.6, wide=90, rate=3),
                 dict(t=3.95, kind="dust", socket="Foot_1", size=13, seconds=0.45, wide=34, rate=2.6, color="#F2F7FC"), dict(t=4.9, kind="dust", socket="Foot_2", size=13, seconds=0.45, wide=34, rate=2.6, color="#F2F7FC"),
                 dict(t=4.8, kind="pulse", socket="Pulse", size=170, seconds=2.9, color=CYAN), dict(t=8.4, kind="dust", socket="GlacialDust", size=17, seconds=0.9, wide=210, rate=3.0, color="#F2F7FC"),
                 dict(t=9.0, kind="snow", socket="BackCrest_2", size=12, seconds=1.0, wide=80, rate=4, pull=3), dict(t=10.5, kind="mist", socket="BreathFrost", size=9, seconds=1.1, wide=8, rate=5, color="#E8F6FC"), dict(t=10.5, kind="snow", socket="BackCrest_1", size=10, seconds=0.8, wide=70, rate=2.4)],
      "ReadyIdle": [dict(t=1.2, kind="mist", socket="BreathFrost", size=7, seconds=1.0, wide=5, rate=2.2, color="#E8F6FC"), dict(t=5.2, kind="mist", socket="BreathFrost", size=7, seconds=1.0, wide=5, rate=2.2, color="#E8F6FC")],
      "ActionPreview": [dict(t=0.5, kind="dust", socket="Recovery", size=14, seconds=0.5, wide=90, rate=3.5, color="#F2F7FC"), dict(t=0.4, kind="snow", socket="Head", size=12, seconds=0.5, wide=40, rate=3)]}
