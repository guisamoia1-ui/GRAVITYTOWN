"""GT_M06_FROST_BORER: something runs under the snow. It stops, claws break the crust from below, and a digger in a shell of
ice plates pulls itself out, knocks the snow off its back and waits."""
import math

import numpy as np

from ..beast import Beast, eye, gem, taper
from ..forge import Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..frost import AMBER, Bone, drape, looks as frost_looks, shard, tuft
from ..motion import Clip, both, m_euler, merge
from ..storm import Trunk, crack

SEED = 626
REACH = 2.0
FRONT, HIND = ((2.0, -2.5, 4.5), (3.35, -1.5, 3.0), (3.15, -3.6, 1.25)), ((1.65, 3.3, 3.5), (2.75, 2.4, 2.35), (2.5, 4.1, 0.75))
LEGS = {f"F_{x}": dict(hip=f"FUpper_{x}", knee=f"FLower_{x}", ankle=f"FHand_{x}", pole=(0.9 * s, 0.8, 0.2)) for s, x in ((1, "L"), (-1, "R"))}
LEGS.update({f"H_{x}": dict(hip=f"HUpper_{x}", knee=f"HLower_{x}", ankle=f"HFoot_{x}", pole=(0.9 * s, -0.8, 0.2)) for s, x in ((1, "L"), (-1, "R"))})
T = Trunk([(-5.0, 0.95, 0.90, 3.95), (-3.6, 1.55, 1.45, 4.15), (-1.8, 2.15, 2.0, 4.45), (0.4, 2.45, 2.2, 4.45), (2.6, 2.2, 1.95, 4.0), (4.5, 1.45, 1.3, 3.25), (5.9, 0.7, 0.65, 2.65)])
O = arr((0, -5.0, 4.05))
SLABS = [f"Slab{i + 1}" for i in range(8)]
PIT, EDGE = 3.5, 5.3
RUN = curve([(-10.5, 11.5), (-9.0, 6.5), (-4.2, 5.2), (-0.4, 2.6), (0, 0)], 8)  # the way of the thing under the snow


def looks():
    def plate(p, n, c, ao, joint):
        d = noise(p, 0.55, 11, 3)
        c = lerp(c, rgb("#9C98D6"), (smoothstep(0.1, -0.6, d) * 0.5 + 0.25 * smoothstep(0.2, -0.6, n[:, 2]))[:, None])
        return lerp(c, rgb("#F4F6FF"), (smoothstep(0.5, 0.95, n[:, 2]) * 0.4)[:, None])

    o = {l.name: l for l in frost_looks(4.0, 0.16, 1.9)}
    o["Deep"] = Look("Deep", "#7A6EAE", "#231C45", "#B6ABE4", "hide", tile=3.4, ao=0.95, edge=0.45, vary=0.08, rough=0.7)
    o["Joint"] = Look("Joint", "#3A3366", "#120E26", "#7468AC", "deepstone", tile=3.0, ao=0.9, edge=0.4, vary=0.06, rough=0.65)
    return [Look("Plate", "#CBD0EC", "#47458C", "#FFFFFF", "ice", tile=4.5, ao=0.9, edge=0.6, vary=0.06, rough=0.6, paint=plate), *o.values()]


def arm(c, k, s, x):
    G = lambda *p: arr((s * p[0], p[1], p[2]))
    A, B, W = (G(*p) for p in FRONT)
    up = unit(G(0.8, -0.15, 0.75))
    a = Bone(A, B + unit(B - A) * 0.2, [(0, 1.0), (0.35, 1.22), (0.8, 0.98), (1, 0.8)], up, 0.95)
    c.add("FUpper_" + x, "Deep", a.core(k, 1.0, 9, (-0.25, 1.0), 5, 0.06))
    for t0, t1, q0, q1, last in ((-0.30, 0.62, 36, 144, 2), (0.34, 1.10, 44, 136, 1)):
        c.add("FUpper_" + x, "Plate", a.mail(k, t0 * a.size, t1 * a.size, q0, q1, (0.12, 0.34), 0.42, 0.26, 0.35, 0.78, 0.72, 0.06), until=last)
    face = unit(G(0.55, -0.75, 0.55))
    b = Bone(B, W, [(0, 0.86), (0.35, 1.12), (0.8, 1.16), (1, 0.95)], face, 0.95)
    c.add("FLower_" + x, "Deep", b.core(k, 1.0, 9, (-0.1, 1.08), 5, 0.06))
    c.add("FLower_" + x, "Plate", b.mail(k, -0.10 * b.size, 0.98 * b.size, 30, 150, (0.14, 0.34), 0.45, 0.30, 0.3, 0.72, 1.0, 0.07))
    c.add("FLower_" + x, "Plate", k.stone([B + G(*p) for p in ((0.35, 0.55, 0.75), (0.95, 0.25, 0.45), (0.9, 0.9, 0.1), (0.25, 1.05, 0.25), (0.75, 1.55, 0.35), (0.5, 0.4, -0.4))], 0.06), until=1)
    if k.lod < 2:
        c.add("FLower_" + x, "Glow", k.tube([b.point(t * b.size, q, 0.10) for t, q in ((0.15, 166), (0.45, 158), (0.62, 170), (0.9, 160))], [0.03, 0.07, 0.06, 0.02], 4, smooth=False), part="seam", until=1)
    # the shovel: a broad hand, four claws of ice as long as an avatar's arm
    m = euler(0, 0, -s * 7)
    P = lambda *p: arr((W[0], W[1], 0)) + m @ G(*p)
    j = "FHand_" + x
    c.add(j, "Deep", k.ball(0.92, 9, W), until=1)
    c.add(j, "Deep", k.stone([P(u * q, y, z) for u in (-1, 1) for q, y, z in ((0.80, 0.75, 0.25), (0.75, 0.7, 1.35), (1.12, -0.35, 1.45), (1.24, -0.5, 0.45), (1.2, -1.05, 1.02), (1.25, -1.1, 0.36), (0.9, 0.1, 0.05), (1.1, -0.9, 0.08))], 0.07))
    c.add(j, "Plate", k.stone([P(u * q, y, z) for u in (-1, 1) for q, y, z in ((0.72, 0.55, 1.42), (1.08, -0.35, 1.46), (1.14, -1.18, 1.00), (0.55, 0.35, 1.78), (0.8, -0.4, 1.84), (0.9, -1.22, 1.22), (1.12, -0.9, 0.95))], 0.06))
    for i in range(4):
        q = (i + 0.5) / 2 - 1
        d = lambda y, z, w=0.0: P(q * 0.98 + q * 0.30 * y + w, -1.0 - y, z)
        cl = k.blade([d(-0.15, 0.74), d(0.65, 0.82), d(1.45, 0.52), d(2.15 - 0.25 * abs(q), 0.03)], [0.25, 0.30, 0.21, 0.02], 0.85, 6, (0, 0, 1), 34)
        h = np.clip((cl.v - P(0, -1.0, 0)) @ (m @ G(0, -1, 0)) / 2.2, 0, 1)[:, None]
        cl.tint = lerp(rgb("#8FC4F2"), rgb("#F0F4FF"), h)
        c.add("FClaw_" + x, "Shard", cl)
    c.proxy("FArm_" + x, "FLower_" + x, (B + W) / 2, (2.2, 2.9, 2.6))
    c.proxy("FHand_" + x, j, P(0, -0.7, 0.9), (2.5, 2.6, 1.8))


def hind(c, k, s, x):
    G = lambda *p: arr((s * p[0], p[1], p[2]))
    A, B, W = (G(*p) for p in HIND)
    a = Bone(A, B + unit(B - A) * 0.15, [(0, 0.95), (0.4, 1.12), (1, 0.72)], unit(G(0.85, 0, 0.6)))
    c.add("HUpper_" + x, "Deep", a.core(k, 1.0, 8, (-0.2, 1.0), 4, 0.05))
    c.add("HUpper_" + x, "Plate", a.mail(k, -0.25 * a.size, 1.0 * a.size, 40, 140, (0.10, 0.26), 0.36, 0.22, 0.3, 0.8, 0.7, 0.05))
    b = Bone(B, W, [(0, 0.66), (0.5, 0.70), (1, 0.55)], unit(G(0.6, -0.7, 0.3)))
    c.add("HLower_" + x, "Deep", b.core(k, 1.0, 8, (-0.1, 1.1), 4, 0.05))
    c.add("HLower_" + x, "Plate", b.mail(k, 0.0, 0.9 * b.size, 35, 145, (0.08, 0.2), 0.3, 0.16, 0.2, 0.76, 0.9, 0.04), until=1)
    j, g = "HFoot_" + x, arr((W[0], W[1], 0))
    m = euler(0, 0, s * 14)
    P = lambda *p: g + m @ G(*p)
    c.add(j, "Deep", k.stone([P(u * q, y, z) for u in (-1, 1) for q, y, z in ((0.5, 0.65, 0.05), (0.45, 0.55, 0.85), (0.72, -0.2, 0.75), (0.82, -0.75, 0.40), (0.85, -0.8, 0.04))], 0.05))
    c.add(j, "Plate", k.stone([P(u * q, y, z) for u in (-1, 1) for q, y, z in ((0.45, 0.35, 0.92), (0.66, -0.2, 0.84), (0.72, -0.8, 0.46), (0.4, -0.2, 1.0))], 0.04), until=1)
    for i in range(3):
        q = (i - 1) * 0.52
        cl = k.blade([P(q, -0.7, 0.30), P(q * 1.12, -1.05, 0.28), P(q * 1.2, -1.45, 0.02)], [0.16, 0.15, 0.02], 0.8, 4, (0, 0, 1))
        cl.tint = np.tile(rgb("#CFE4FB"), (len(cl.v), 1))
        c.add(j, "Shard", cl, until=1)
    c.proxy("HLeg_" + x, "HLower_" + x, (A + W) / 2, (1.9, 2.4, 3.0))


def head(c, k):
    P = lambda *p: O + p
    pair_ = lambda pts: [P(u * x, y, z) for u in (-1, 1) for x, y, z in pts]
    c.add("Head", "Deep", k.stone(pair_([(0.95, 0.5, -0.5), (1.05, 0.3, 0.45), (0.92, -0.75, 0.35), (0.98, -0.5, -0.45), (0.45, -1.9, -0.25), (0.42, -1.85, -0.62), (0.6, 0.3, 0.9)]), 0.06))
    # the visor: one wedge from the nose to the nape
    c.add("Head", "Plate", k.stone(pair_([(0.20, -2.55, -0.52), (0.30, -2.35, -0.22), (0.56, -1.55, 0.18), (1.02, -0.72, 0.58), (1.16, 0.15, 0.95), (0.55, 0.45, 1.22), (0.22, -1.2, 0.62), (0.12, -2.45, -0.12)]) + [P(0, -0.4, 1.10), P(0, -2.68, -0.45)], 0.07))
    c.add("Head", "Plate", k.stone(pair_([(0.16, -2.60, -0.48), (0.34, -2.1, -0.30), (0.44, -1.75, -0.52), (0.14, -2.62, -0.98), (0.3, -2.1, -0.78)]), 0.04))  # the beak
    c.add("Jaw", "Plate", k.stone(pair_([(0.72, -0.15, -0.55), (0.66, -0.2, -0.92), (0.32, -1.95, -0.70), (0.20, -2.0, -0.95), (0.5, -1.0, -1.02), (0.6, -0.9, -0.62)]), 0.05))
    for s, x in ((1, "_L"), (-1, "_R")):
        M = lambda *p: O + arr((s * p[0], p[1], p[2]))
        D = lambda *p: arr((s * p[0], p[1], p[2]))
        c.add("Head", "Joint", k.stone([M(*p) for p in ((0.50, -1.62, 0.16), (1.03, -0.74, 0.52), (1.06, -0.70, 0.08), (0.58, -1.6, -0.18), (0.6, -1, 0.1))], 0), until=1)
        c.add("Head", "Ember", eye(k, M(0.83, -1.18, 0.19), D(0.86, -0.50, 0), 0.25, 20, s, 0.44), part="eye")
        c.add("Head", "Plate", k.stone([M(*p) for p in ((0.60, -1.55, -0.16), (1.10, -0.68, 0.10), (1.28, 0.10, 0.05), (1.0, 0.1, -0.62), (0.62, -1.45, -0.50), (1.22, -0.35, -0.30), (1.15, 0.55, -0.2))], 0.05))
        for p, d, n, l, w, last in (((0.92, 0.0, 0.85), (0.62, 0.95, 0.42), (0.3, -0.5, 1), 1.55, 0.36, 2), ((1.12, -0.05, 0.45), (0.95, 0.9, 0.12), (0.6, -0.5, 0.7), 1.35, 0.32, 2), ((1.08, 0.0, -0.25), (0.85, 0.95, -0.35), (0.9, -0.5, 0.0), 1.05, 0.28, 1), ((0.40, 0.15, 1.10), (0.22, 0.95, 0.60), (0.1, -0.6, 1), 1.45, 0.34, 2)):
            c.add("Head", "Plate", tuft(k, M(*p), D(*d), D(*n), l, w, 0.17, 0.05, 0.03), until=last)


def shell(c, k):
    rows = (("Shell1", -3.9, -1.4, ((90, 62), (36, 42), (2, 34))), ("Shell1", -2.1, 0.5, ((62, 52), (16, 46))), ("Shell2", -0.2, 2.4, ((90, 58), (36, 48), (-6, 40))), ("Shell2", 1.5, 3.9, ((62, 54), (16, 46))), ("Shell3", 3.1, 5.6, ((90, 70), (30, 58))), ("Shell3", 4.7, 6.6, ((90, 120),)))
    for i, (j, y0, y1, cells) in enumerate(rows):
        for a, w in cells:
            for side in (0, 1):
                if side and a == 90:
                    continue
                q = a if not side else 180 - a
                d = k.u(-0.12, 0.12)
                c.add(j, "Plate", T.mail(k, y0 + d, y1 + d, q - w / 2, q + w / 2, (0.16, 0.62), 0.42, 0.30, 0.62, 0.86, 0.62, 0.07), until=2 if a >= 30 else 1)
    for j, y, a, l, r, last in (("Shell1", -3.5, 90, 1.7, 0.42, 2), ("Shell1", -2.5, 64, 1.05, 0.28, 1), ("Shell1", -2.5, 116, 1.25, 0.30, 1), ("Shell1", -1.35, 92, 1.5, 0.40, 2), ("Shell2", -0.2, 72, 0.95, 0.26, 1), ("Shell2", 0.6, 96, 1.35, 0.36, 2), ("Shell2", 1.5, 116, 0.95, 0.25, 1), ("Shell2", 2.4, 88, 1.15, 0.32, 2), ("Shell3", 3.9, 92, 1.0, 0.28, 2), ("Shell3", 5.2, 88, 0.8, 0.22, 1)):
        n = T.out(y, a)
        c.add(j, "Shard", shard(k, T.point(y, a, 0.30), unit(n * 0.62 + arr((0, 0.95, 0.15))), l * 1.25, r, n, 0.6, 0.03, hue=k.u(0, 0.5)), until=last)
    for j, pts in (("Shell1", ((-1.9, 64), (-1.5, 50), (-1.6, 36), (-1.1, 24))), ("Shell2", ((1.6, 120), (1.9, 134), (1.7, 148), (2.2, 160))), ("Shell3", ((3.6, 62), (4.0, 46), (3.9, 30)))):  # light between the plates
        for m in (0, 1):
            c.add(j, "Glow", k.tube([T.point(y, a if not m else 180 - a, 0.30) for y, a in pts], [0.03, 0.08, 0.07, 0.02][: len(pts)], 4, smooth=False), part="seam", until=1)


def slab(k, i, lift=0.0):
    """A wedge of the false crust: a low dome broken into eight."""
    a0, a1 = 2 * math.pi * i / 8 + 0.2, 2 * math.pi * (i + 1) / 8 + 0.2
    rows, cols = k.n(5, 2), k.n(5, 2)
    jag = lambda t, e: 0.20 * float(noise(arr([(t * 2.0, e * 5.0, 0)]), 1.0, 51, 2)[0])
    g = np.zeros((rows + 1, cols + 1, 3))
    for r in range(rows + 1):
        q = r / rows
        for b in range(cols + 1):
            a = lerp(a0 + jag(q, i) + 0.012, a1 + jag(q, (i + 1) % 8) - 0.012, b / cols)
            d = lerp(0.12, EDGE * (1 + 0.10 * float(noise(arr([(2 * math.cos(a), 2 * math.sin(a), 0)]), 1.0, 53, 2)[0])), q)
            x, y = math.cos(a) * d, math.sin(a) * d * 1.06
            z = 1.25 * (1 - (d / (EDGE * 1.05)) ** 2) + 0.16 + 0.22 * float(noise(arr([(x, y, 0)]), 0.5, 31, 2)[0])
            g[r, b] = (x, y, max(0.10, z) + lift)
    return g


def site(c, k):
    for i, n in enumerate(SLABS):
        c.add(n, "Snow", k.sheet(slab(k, i) - (0, 0, 0.17), 0.36, 40), dormant=True, part="crust")
        g = slab(k, i, 0.0)
        c.add("Root", "Glow", k.tube([p + (0, 0, 0.05) for p in (g[:, 0] if k.lod == 0 else g[[0, len(g) // 2, -1], 0])], 0.055, 4, smooth=False), dormant=True, part="crack")
    c.add("Root", "Joint", k.lathe([(PIT, 0.05), (PIT * 0.96, 0.09), (0.01, 0.09)], 24), dormant=True, part="pit")
    n = k.n(30, 12)
    for radii, high, part in (((3.15, 3.6, 4.3, 5.2, 6.2, 8.6, 9.4), (0.05, 0.42, 0.62, 0.40, 0.22, 0.10, 0.0), "field"),):
        g = np.zeros((len(radii), n + 1, 3))
        for a, (r, h) in enumerate(zip(radii, high)):
            for b in range(n + 1):
                t = 2 * math.pi * (b % n) / n
                q = r * (1 + 0.10 * float(noise(arr([(math.cos(t) * 2, math.sin(t) * 2, 0)]), 1.0, 61, 2)[0]))
                g[a, b] = (math.cos(t) * q, math.sin(t) * q * 1.06, h * (0.75 + 0.6 * float(noise(arr([(math.cos(t) * r, math.sin(t) * r, 0)]), 0.45, 62, 2)[0])) - 0.06 * (a == len(radii) - 1))
        c.add("Root", "Snow", k.sheet(g, 0.06, 60), dormant=True, part=part)
    # the bulge that runs, and the furrow it leaves
    rings = [(0.05, 1.0), (0.45, 0.92), (0.8, 0.45), (1.0, 0.0)]
    m = k.n(16, 8)
    g = np.zeros((len(rings), m + 1, 3))
    at = arr((*RUN[0], 0))
    for a, (r, h) in enumerate(rings):
        for b in range(m + 1):
            t = 2 * math.pi * (b % m) / m
            g[a, b] = at + (math.cos(t) * r * 2.5, math.sin(t) * r * 2.5, 1.25 * h + 0.03 + 0.14 * h * math.sin(3 * t + 5 * r))
    c.add("Bulge", "Snow", k.sheet(g, 0.1, 60), dormant=True, part="bulge")
    p = [arr((x, y, 0)) for x, y in RUN]
    for i in range(1, len(p) - 6, 1 if k.lod == 0 else 2):
        d = unit(p[i + 1] - p[i])
        for s in (1, -1):
            w = k.u(0.5, 0.95)
            c.add("Root", "Snow", k.rock((w, w * 1.3, 0.55), 0, 9, p[i] + arr((-d[1], d[0], 0)) * s * k.u(1.3, 2.0) + (0, 0, 0.08)), dormant=True, part="field", until=1)
    for x, y, l in ((7.0, 3.6, 2.6), (-6.6, -3.0, 2.0), (4.6, 7.4, 1.8)):
        for u in range(3):
            c.add("Root", "Shard", shard(k, (x + k.u(-0.5, 0.5), y + k.u(-0.5, 0.5), -0.1), (k.u(-0.4, 0.4), k.u(-0.3, 0.3), 1), l * (1, 0.66, 0.45)[u], l * 0.18, (0, -1, 0), 0.7, 0.03), dormant=True, part="field", until=2 if u == 0 else 1)


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 2.6, 3.9))
    J("Chest", "Pelvis", (0, 0.4, 4.3))
    J("Neck", "Chest", (0, -3.4, 4.1))
    J("Head", "Neck", O + (0, 0.35, 0))
    J("Jaw", "Head", O + (0, -0.1, -0.6))
    J("Shell1", "Chest", (0, -2.6, 6.0))
    J("Shell2", "Chest", (0, 0.2, 6.5))
    J("Shell3", "Pelvis", (0, 3.0, 5.6))
    for s, x in ((1, "L"), (-1, "R")):
        for pts, names, last in ((FRONT, ("FUpper_", "FLower_", "FHand_"), "Chest"), (HIND, ("HUpper_", "HLower_", "HFoot_"), "Pelvis")):
            for p, n in zip(pts, names):
                J(n + x, last, arr(p) * (s, 1, 1))
                last = n + x
        J("FClaw_" + x, "FHand_" + x, (s * FRONT[2][0], FRONT[2][1] - 1.0, 0.75))
    J("Bulge", "Root", (*RUN[0], 0))
    for i, n in enumerate(SLABS):
        J(n, "Root", centre_of(i))
    for j, y0, y1 in (("Neck", -5.0, -3.0), ("Chest", -3.9, 1.6), ("Pelvis", 0.8, 5.9)):
        c.add(j, "Deep", T.core(k, y0, y1, 0.98, 11, 5))
    for y0, y1, j in ((-3.4, -1.4, "Chest"), (-1.6, 0.6, "Chest"), (0.5, 2.6, "Pelvis"), (2.4, 4.4, "Pelvis")):  # a belly in folds
        for a in (-128, -90, -52):
            c.add(j, "Joint", T.mail(k, y0, y1, a - 20, a + 20, (0.0, 0.16), 0.3, 0.08, 0.1, 0.9, 0.9, 0.03), until=1)
    shell(c, k)
    head(c, k)
    for s, x in ((1, "L"), (-1, "R")):
        arm(c, k, s, x)
        hind(c, k, s, x)
    site(c, k)
    c.socket("Head", "Head", O + (0, -2.4, 0.1))
    c.socket("CoreExpose", "Shell2", (0, 0.4, 7.2), (0, 0, 1))
    c.socket("ShellDust", "Chest", (0, -0.4, 7.0), (0, 0, 1))
    c.socket("Crust", "Root", (0, 0, 0.9), (0, 0, 1))
    c.socket("BulgeSnow", "Bulge", (*RUN[0], 1.0), (0, 0, 1))
    c.socket("Recovery", "Root", (0, -6, 0))
    for s, x in ((1, "L"), (-1, "R")):
        c.socket("Claw" + x, "FClaw_" + x, (s * 3.5, -6.2, 0.3), (0, -1, 0))
    c.proxy("Shell", "Chest", (0, -0.9, 4.8), (4.8, 5.0, 4.4))
    c.proxy("Rear", "Pelvis", (0, 3.8, 3.7), (3.8, 4.2, 3.4))
    c.proxy("Head", "Head", O + (0, -1.0, 0), (2.4, 3.2, 2.0))


def centre_of(i):
    """The middle of a slab, the same at every distance."""
    a = 2 * math.pi * (i + 0.5) / 8 + 0.2
    return arr((math.cos(a) * 2.7, math.sin(a) * 2.86, 1.0))


VIEWS = {"close": ((8.5, -13.5, 6.0), (0, -1.0, 3.6), 42, None), "side": ((26, 0, 5), (0, -0.5, 3.6), 34, None), "front": ((0, -26, 5), (0, 0, 3.6), 28, None), "back": ((-9, 15, 9), (0, 0.5, 3.6), 42, None), "sleep": ((9, -24, 9), (-2.5, 2, 1.0), 40, None), "wake": ((8, -19, 6), (0, -1, 2.6), 38, None)}
AVATAR = (-7, -3, 0)
READY = {"Pelvis": (0, 0, 0, 0, 0, -0.2), "Chest": (3, 0, 0), "Neck": (3, 0, 4), "Head": (4, 0, 5)}
STANCE = {"F_L": ((0.1, -0.35, 0), (0, 0, 5)), "F_R": ((-0.1, 0.35, 0), (0, 0, -5)), "H_L": ((0.05, 0.25, 0), (0, 0, 6)), "H_R": ((-0.05, -0.35, 0), (0, 0, -6))}
DEPTH = -8.6


def clips(rig):
    sleep = {"Pelvis": (0, 0, 0, 0, 0, DEPTH), "Chest": (4, 0, 0), "Neck": (8, 0, 0), "Head": (14, 0, 0), "Shell1": (0, 0, 0)}
    low = lambda leg, x, y, yaw, z=0.3: (tuple(arr((x, y, rig.rest(leg)[2] + DEPTH + 1.9 + z)) - rig.rest(leg)), (0, 0, yaw))
    den = {"F_L": low("F_L", 2.7, -3.6, 0), "F_R": low("F_R", -2.7, -3.6, 0), "H_L": low("H_L", 2.3, 3.2, 10), "H_R": low("H_R", -2.3, 3.2, -10)}
    b = Beast(rig, 6.0, READY, STANCE, sleep, den, spine=("Pelvis", "Chest", "Neck", "Head"), tail=(), jaw="Jaw", channels=("eye", "seam"), dim=0.0, seam=0.8)
    rest = {}
    for i, n in enumerate(SLABS):
        a = 2 * math.pi * (i + 0.5) / 8 + 0.2
        r = 7.0 + 0.9 * math.sin(3 * i)
        q = arr((math.cos(a) * r, math.sin(a) * r * 1.06, 0.50 + 0.12 * (i % 2)))
        axis = arr((-math.sin(a), math.cos(a), 0))  # falls outwards
        back = -2 if i % 2 else 172
        rest[n] = (axis, back, q - centre_of(i), a)

    def tip(axis, deg, yaw=0.0):
        f = arr(axis)
        c_, s_ = math.cos(math.radians(deg)), math.sin(math.radians(deg))
        K = np.array([[0, -f[2], f[1]], [f[2], 0, -f[0]], [-f[1], f[0], 0]])
        return euler(0, 0, yaw) @ (np.eye(3) + s_ * K + (1 - c_) * K @ K)

    end = {n: (m_euler(tip(ax, back, 14 * math.sin(5 * i))), p) for i, (n, (ax, back, p, a)) in enumerate(rest.items())}
    sunk = tuple(arr((*RUN[-1], -1.6)) - arr((*RUN[0], 0)))

    def after(c):
        for n, (r, p) in end.items():
            c.key(0, n, r=r, p=p)
        c.key(0, "Bulge", p=sunk)
        return c.show(0, "crack", False).show(0, "bulge", False)

    d = b.dormant(6, 1.0)
    w6 = 2 * math.pi / 6
    d.show(0, "crack", False)
    d.add(lambda t: {"Bulge": (0, 0, 0, 0.55 * math.sin(w6 * t), -0.9 * math.sin(w6 * t), 0.10 * math.sin(2 * w6 * t) - 0.05)})

    # 4.8 s
    T_ = 4.8
    c = b.asleep("Reveal", T_)
    c.show(0, "crack", False).show(1.25, "crack", True).show(1.95, "crack", False).show(0, "bulge", True).show(1.45, "bulge", False)
    way = np.linspace(0, 1, len(RUN))
    go = lambda t: float(smoothstep(0.15, 1.35, t)) ** 1.15
    c.add(lambda t: {"Bulge": (0, 0, 0, float(np.interp(go(t), way, RUN[:, 0])) - RUN[0][0], float(np.interp(go(t), way, RUN[:, 1])) - RUN[0][1], 0.16 * math.sin(31 * t) * (0.1 < t < 1.3) - 1.6 * float(smoothstep(1.2, 1.42, t)))})
    for i, n in enumerate(SLABS):
        ax, back, p, a = rest[n]
        front = math.cos(a + math.pi / 2)  # 1 in front
        t0 = 1.62 + 0.55 * (1 - front) / 2 + 0.04 * (i % 2)
        up = arr((math.cos(a), math.sin(a), 0))
        c.key(1.15, n, r=(0, 0, 0), p=(0, 0, 0)).key(1.32, n, r=m_euler(tip(ax, 5)), p=(0, 0, 0.26), ease="out").key(1.5, n, r=m_euler(tip(ax, 2)), p=(0, 0, 0.12), ease="io")
        c.key(t0, n, r=m_euler(tip(ax, 3)), p=(0, 0, 0.16)).key(t0 + 0.30, n, r=m_euler(tip(ax, 62 if back > 90 else 40)), p=up * 2.4 + (0, 0, 2.6 + 0.8 * math.sin(2 * i)), ease="out").key(t0 + 0.72, n, r=end[n][0], p=end[n][1], ease="land")
    for t, v in ((1.2, 0), (1.35, 1.5), (1.9, 1.0)):
        c.light(t, "crack", v)
    # one claw, then the other, then the weight of the whole body on them
    hook = lambda leg, x, y, z: tuple(arr((x, y, z)) - rig.rest(leg))
    c.foot(1.58, "F_L", *den["F_L"]).foot(1.88, "F_L", p=hook("F_L", 2.3, -2.9, 3.6), r=(-50, 0, 0), ease="out").foot(2.10, "F_L", p=hook("F_L", 2.9, -3.7, 1.55), r=(6, 0, 4), ease="in")
    c.foot(1.84, "F_R", *den["F_R"]).foot(2.14, "F_R", p=hook("F_R", -2.3, -2.9, 3.8), r=(-50, 0, 0), ease="out").foot(2.38, "F_R", p=hook("F_R", -2.9, -3.7, 1.55), r=(6, 0, -4), ease="in")
    c.pose(1.5, sleep)
    c.pose(2.05, {"Pelvis": (-46, 0, 0, 0, -0.4, -7.4), "Chest": (-10, 0, 3), "Neck": (4, 0, 0), "Head": (20, 0, 0)}, "io")
    c.pose(2.6, {"Pelvis": (-40, 0, 0, 0, 0.2, -3.9), "Chest": (-6, 0, -2), "Neck": (10, 0, 0), "Head": (20, 0, -3)}, "heavy")
    c.pose(3.05, {"Pelvis": (-8, 0, 0, 0, 0.1, -0.5), "Chest": (6, 0, 0), "Neck": (12, 0, 0), "Head": (14, 0, 0)}, "io")
    c.pose(3.25, {"Pelvis": (3, 0, 0, 0, 0, -0.7), "Chest": (6, 0, 0), "Neck": (10, 0, 0), "Head": (12, 0, 0)}, "out")
    for leg, t in (("H_L", 2.55), ("H_R", 2.75)):
        s = 1 if leg.endswith("L") else -1
        c.foot(2.05, leg, *den[leg]).foot(2.3, leg, p=tuple(arr(den[leg][0]) + (0, 0.6, 2.5)), r=(20, 0, 0))
        c.foot(t + 0.2, leg, p=hook(leg, s * 3.0, 3.6, 2.4), r=(-14, 0, 0), ease="io").foot(t + 0.5, leg, p=STANCE[leg][0], r=STANCE[leg][1], ease="in")
        c.mark(t + 0.5, "FOOT_" + leg)
    shake = lambda t: float(smoothstep(3.2, 3.35, t) * smoothstep(4.0, 3.75, t))
    c.add(lambda t: {"Pelvis": (0, 7 * shake(t) * math.sin(25 * t), 0), "Chest": (0, 9 * shake(t) * math.sin(25 * t - 0.8), 0), "Head": (0, 9 * shake(t) * math.sin(25 * t - 1.8), 0), "Shell1": (4 * shake(t) * math.sin(25 * t), 0, 0), "Shell2": (4 * shake(t) * math.sin(25 * t + 1), 0, 0), "Shell3": (5 * shake(t) * math.sin(25 * t + 2), 0, 0)} if 3.15 < t < 4.05 else {})
    c.step(3.9, 4.15, "F_L", STANCE["F_L"][0], 0.6, STANCE["F_L"][1], 8).step(4.1, 4.35, "F_R", STANCE["F_R"][0], 0.6, STANCE["F_R"][1], 8)
    c.pose(3.9, {"Pelvis": (3, 0, 0, 0, 0, -0.6), "Chest": (6, 0, 0), "Neck": (4, 0, 0), "Head": (2, 0, 0)}).pose(4.7, READY, "sine")
    c.key(2.9, "Jaw", r=(0, 0, 0)).key(3.1, "Jaw", r=(16, 0, 0), ease="out").key(3.5, "Jaw", r=(0, 0, 0))
    c.light(1.9, "eye", 0).light(2.3, "eye", 1.4).light(T_, "eye", 1.0).light(2.2, "seam", 0).light(3.2, "seam", 1.4).light(T_, "seam", 0.8)
    for t, m in ((0.0, "DISCOVERED"), (0.15, "OMEN_START"), (1.7, "PART_RELEASE"), (2.3, "EYE_REVEAL"), (3.25, "ASSEMBLED"), (4.7, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)
    first = len(b.out)

    sh = lambda t, a=1.0: {"Shell1": (a * math.sin(2 * w6 * t - 0.4), 0, 0), "Shell2": (a * math.sin(2 * w6 * t - 0.9), 0, 0), "Shell3": (a * math.sin(2 * w6 * t - 1.4), 0, 0)}
    b.idle(6, 1.0, 0.9, extra=lambda t: merge(sh(t, 1.6), {"FClaw_L": (5 * max(0, math.sin(w6 * t)) ** 6, 0, 0), "FClaw_R": (5 * max(0, math.sin(w6 * t + 2.4)) ** 6, 0, 0)}))
    b.look(5, (4, 10, 20, 22))
    global STEP
    STEP = b.walk({"F_L": 0.0, "H_R": 0.12, "F_R": 0.5, "H_L": 0.62}, 2.1, 1.15, 0.9, 0.6, 16, bob=0.7, twist=1.5, roll=1.6, drop=0.25, extra=lambda t: {"FClaw_L": (10 * math.sin(2 * math.pi * t / 1.15 + 2), 0, 0), "FClaw_R": (10 * math.sin(2 * math.pi * t / 1.15 - 1.1), 0, 0)})
    # both shovels up, then into the ground
    b.strike({"Pelvis": (-20, 0, 0, 0, 1.0, -0.2), "Chest": (-10, 0, 0), "Neck": (6, 0, 0), "Head": (12, 0, 0), "Jaw": (12, 0, 0), "Shell1": (-10, 0, 0), "Shell2": (-9, 0, 0), "Shell3": (-8, 0, 0)},
             {"Pelvis": (8, 0, 0, 0, -1.9, -0.9), "Chest": (11, 0, 0), "Neck": (-4, 0, 0), "Head": (-6, 0, 0), "Jaw": (20, 0, 0), "FClaw_L": (16, 0, 0), "FClaw_R": (16, 0, 0), "Shell1": (6, 0, 0), "Shell2": (6, 0, 0), "Shell3": (5, 0, 0)},
             feet={"F_L": ((-0.3, -1.6, 4.3), (-52, 0, 0)), "F_R": ((0.3, -1.6, 4.3), (-52, 0, 0))}, feet2={"F_L": ((-0.5, -2.7, 0), (4, 0, 6)), "F_R": ((0.5, -2.7, 0), (4, 0, -6))}, t=(0.95, 0.36, 1.5), hold=0.4, glow="seam")
    b.stagger({"Pelvis": (-8, 7, 8, 0.4, 0.8, -0.5), "Chest": (-8, 5, 6), "Neck": (-8, 0, 12), "Head": (-10, 10, 12), "Jaw": (20, 0, 0), "Shell1": (-14, 0, 0), "Shell2": (-14, 0, 0), "Shell3": (-12, 0, 0)})
    for q in b.out[first:]:
        after(q)
    return b.out


STEP = dict(stride=2.1 / 0.6, seconds=1.15)
RESET_SECONDS = 3.4
LOOK = {"Chest": (0.2, 10, 4), "Neck": (0.5, 24, 12), "Head": (1.0, 32, 20)}
MAPPING = {"UNDER_THE_CRUST": ["Pelvis", "Chest", "Neck", "Head", "Jaw", "Shell1", "Shell2", "Shell3"], "CLAWS_THAT_BREAK_OUT": ["FHand_L", "FClaw_L", "FHand_R", "FClaw_R"], "FALSE_CRUST": SLABS, "MOVING_BULGE": ["Bulge"], "PIT_AND_SNOW": ["Root"]}
LAMPS = [dict(socket="ShellDust", channel="seam", color="#7ADBE9", range=9, power=0.9), dict(socket="Head", channel="eye", color=AMBER, range=6, power=0.8)]
NOTES = {"site": "The crust, the pit and the bulge are its own props on top of the ground: no terrain changes. Asleep the body waits under the floor, down to 7 studs below the ground; the definitive site needs that much solid ground or a closed pocket."}
FX = {"Dormant": [dict(t=0, kind="snow", socket="BulgeSnow", size=0.6, seconds=6, wide=2, rate=0.12)],
      "Reveal": [dict(t=0.15, kind="snow", socket="BulgeSnow", size=1.0, seconds=1.15, wide=2, rate=1.8), dict(t=1.3, kind="snow", socket="Crust", size=1.0, seconds=0.3, wide=5, rate=2), dict(t=1.66, kind="dust", socket="Crust", size=1.7, seconds=0.5, wide=4, rate=1.8, color="#F2F7FC"), dict(t=1.7, kind="snow", socket="Crust", size=1.5, seconds=0.8, wide=5, rate=3), dict(t=3.3, kind="snow", socket="ShellDust", size=1.3, seconds=0.6, wide=4, rate=3)],
      "ActionPreview": [dict(t=0.33, kind="dust", socket="ClawL", size=1.4, seconds=0.25, wide=2, rate=2, color="#F2F7FC"), dict(t=0.33, kind="dust", socket="ClawR", size=1.4, seconds=0.25, wide=2, rate=2, color="#F2F7FC"), dict(t=0.33, kind="snow", socket="Recovery", size=1.3, seconds=0.3, wide=5, rate=3)]}
