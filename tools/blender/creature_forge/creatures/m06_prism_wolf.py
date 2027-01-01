"""GT_M06_PRISM_WOLF: a trail of ice crystals lights up, one after the other, and ends at a drift of snow. The drift shakes
itself and is a wolf: fur like matt prisms, a cobalt belly, a crest of ice that grew more on one side."""
import math

import numpy as np

from ..beast import Beast, eye, gem, paw, taper
from ..forge import Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..frost import AMBER, Bone, Crust, drape, looks as frost_looks, shard, tuft
from ..motion import Clip, both, merge
from ..storm import Trunk

SEED = 616
REACH = 1.5
FRONT, HIND = ((1.02, -2.35, 5.15), (1.30, -1.5, 3.05), (1.28, -2.35, 0.95)), ((0.92, 3.5, 5.0), (1.28, 2.5, 3.1), (1.22, 4.45, 1.55))
LEGS = {f"F_{x}": dict(hip=f"FUpper_{x}", knee=f"FLower_{x}", ankle=f"FFoot_{x}", pole=(0.2 * s, 1, 0)) for s, x in ((1, "L"), (-1, "R"))}
LEGS.update({f"H_{x}": dict(hip=f"HUpper_{x}", knee=f"HLower_{x}", ankle=f"HFoot_{x}", pole=(0.2 * s, -1, 0)) for s, x in ((1, "L"), (-1, "R"))})
T = Trunk([(-5.2, 0.62, 0.66, 6.55), (-4.2, 0.80, 0.95, 6.25), (-2.9, 1.16, 1.45, 5.65), (-1.5, 1.36, 1.66, 5.30), (0.2, 1.18, 1.36, 5.35), (1.7, 0.92, 1.02, 5.38), (3.1, 1.08, 1.16, 5.20), (4.5, 0.66, 0.72, 5.0)])
TAIL = [(0, 4.5, 5.15), (0, 6.0, 4.45), (0, 7.5, 3.45), (0, 9.0, 2.35)]
O = arr((0, -5.1, 6.7))
TRAIL = [(1.6, -24.5), (0.4, -21.0), (-0.9, -17.8), (0.5, -14.6), (1.5, -11.8)]
SNOW = Crust([(-8.6, 0, 1.6), (-7.9, 1.4, 2.6), (-6.4, 3.0, 3.6), (-4.4, 3.9, 4.6), (-2.0, 4.35, 5.3), (0.6, 4.2, 5.0), (3.0, 4.1, 4.4), (5.2, 2.8, 3.5), (7.2, 1.3, 2.2), (8.2, 0, 1.2)],
             (-8.6, -5.7, -2.6, 0.9, 4.2, 8.2), ((0.0, 1.03), (0.0, 0.52, 1.03), (0.0, 0.52, 1.03), (0.0, 0.52, 1.03), (0.0, 1.03)), 0.062, 13.0, 340)
PLATES = SNOW.plates


def looks():
    def fur(p, n, c, ao, joint):
        low = smoothstep(0.25, -0.7, n[:, 2])
        side = 0.5 + 0.5 * n[:, 0]
        c = lerp(c, rgb("#BCC2EA"), (0.34 * side)[:, None])
        return lerp(c, rgb("#7382D0"), (low * 0.45)[:, None]) * (1 + 0.06 * noise(p, 0.9, 4, 2))[:, None]

    o = {l.name: l for l in frost_looks(4.0, 0.16, 1.9)}
    o["Deep"] = Look("Deep", "#3E5598", "#0F1A40", "#86A2E6", "deepstone", tile=3.6, ao=0.9, edge=0.5, vary=0.08, rough=0.6)
    o["Joint"] = Look("Joint", "#1C2858", "#070B1E", "#4560B0", "deepstone", tile=3.2, ao=0.9, edge=0.4, vary=0.06, rough=0.6)
    return [Look("Fur", "#EEF0F8", "#5567B6", "#FFFFFF", "snow", tile=4.0, ao=0.85, edge=0.45, vary=0.05, rough=0.7, paint=fur), *o.values()]


def coat(c, k, joint, ys, angles, l, w, lean=17.0, droop=0.0, last=2, look="Fur"):
    """Rows of tufts on the trunk, each over the one behind it."""
    for i, y in enumerate(ys):
        for j, a in enumerate(angles):
            q = a + (i % 2) * (angles[1] - angles[0]) / 2 + k.u(-4, 4)
            n = T.out(y, q)
            back = unit(T.point(y + 0.4, q) - T.point(y - 0.4, q))
            d = unit(back * math.cos(math.radians(lean)) + n * math.sin(math.radians(lean)) - arr((0, 0, droop)))
            g = l * k.u(0.88, 1.15)
            c.add(joint, look, tuft(k, T.point(y, q, -0.10), d, n, g, w * k.u(0.9, 1.1), 0.17, 0.10), until=last if (i + j) % 2 else min(last, 1))


def legs(c, k, s, x):
    G = lambda *p: arr((s * p[0], p[1], p[2]))
    for n, P, r in (("F", FRONT, 1.0), ("H", HIND, 1.15)):
        A, B, W = (G(*p) for p in P)
        up = unit(G(1, 0.1 if n == "F" else -0.1, 0.25))
        a = Bone(A + (0, 0, 0.25), B, [(0, 0.72 * r), (0.35, 0.92 * r), (0.75, 0.68 * r), (1, 0.50 * r)], up, 0.9)
        c.add(f"{n}Upper_{x}", "Fur", a.core(k, 0.96, 8, (-0.2, 1.0), 5, 0.05))
        for t, q, l in ((0.02, 95, 1.5), (0.10, 45, 1.35), (0.10, 140, 1.35), (0.34, 75, 1.25), (0.36, 118, 1.25), (0.56, 95, 1.05)):
            p, n_ = a.point(t * a.size, q, -0.06), unit(a.point(1, q, 1) - a.point(1, q, 0))
            c.add(f"{n}Upper_{x}", "Fur", tuft(k, p, unit(B - A) * 0.9 + n_ * 0.22 + arr((0, 0.35, 0)), n_, l * 1.08 * r, 0.42 * r, 0.16, 0.1), until=2 if t < 0.2 and q != 45 else 1)
        b = Bone(B, W, [(0, 0.52), (0.3, 0.55 if n == "F" else 0.50), (1, 0.40)], unit(G(0.5, -1, 0.2)), 1.0)
        c.add(f"{n}Lower_{x}", "Deep", b.core(k, 1.0, 7, (-0.08, 1.05), 4, 0.04))
        for t, q, l in ((-0.06, 90, 1.5), (-0.04, 25, 1.35), (-0.04, 155, 1.35), (0.30, 62, 1.25), (0.30, 122, 1.25), (0.52, 90, 0.95)):
            p, n_ = b.point(t * b.size, q, -0.05), unit(b.point(1, q, 1) - b.point(1, q, 0))
            c.add(f"{n}Lower_{x}", "Fur", tuft(k, p, unit(W - B) * 0.95 + n_ * 0.16, n_, l, 0.40, 0.14, 0.06), until=2 if q == 90 else 1)
        back = unit(G(0.25, 1, 0.1))
        for z, l in ((0.05, 1.05), (-0.45, 0.85)):  # the feather of the elbow or the heel
            c.add(f"{n}Lower_{x}", "Fur", tuft(k, B + back * 0.22 + (0, 0, z), back * 0.8 + arr((0, 0, -0.55)), back * 0.4 + arr((0, 0, 0.8)), l * 1.1, 0.27, 0.12, 0.05), until=1)
        f = f"{n}Foot_{x}"
        if n == "H":  # the long foot of the hind leg
            g = arr((W[0], W[1] - 0.95, 0))
            c.add(f, "Deep", gem(k, taper(W + (0, 0.16, 0.14), g + (0, 0.12, 0.45), 0.34, 0.34, 1.0), 7, 0.04))
            c.add(f, "Fur", tuft(k, W + (0, 0.28, 0.28), (0, 0.35, -0.95), (0, 1, 0.2), 0.95, 0.24, 0.12, 0.05, 0.02), until=1)
        else:
            g = arr((W[0], W[1] - 0.25, 0))
            c.add(f, "Deep", k.ball(0.38, 8, W), until=1)
        body, toes, claws = paw(k, g, 0.84, 4, 30, 0.62)
        c.add(f, "Deep", body, *toes)
        for q in claws:
            q.tint = np.tile(rgb("#A9DEF8"), (len(q.v), 1))
        c.add(f, "Shard", *claws, until=1)
        c.add(f, "Fur", tuft(k, g + (0, 0.05, 0.72), (0, -0.85, -0.42), (0, -0.4, 0.9), 0.8, 0.34, 0.12, 0.05, 0.02), until=1)
        c.proxy(f"{n}Leg_{x}", f"{n}Lower_{x}", (A + W) / 2 - (0, 0, 0.4), (1.1, 1.8, 4.2))


def head(c, k):
    P = lambda *p: O + p
    c.add("Head", "Fur", k.stone([P(u * x, y, z) for u in (-1, 1) for x, y, z in ((0.60, 0.35, 0.05), (0.74, -0.15, 0.20), (0.50, 0.15, 0.66), (0.34, -0.62, 0.64), (0.56, -0.75, 0.10), (0.42, 0.25, -0.45), (0.44, -0.7, -0.30))], 0.05))
    c.add("Head", "Fur", k.stone([P(u * x, y, z) for u in (-1, 1) for x, y, z in ((0.34, -0.55, 0.52), (0.40, -0.70, 0.0), (0.24, -1.55, 0.14), (0.27, -1.68, -0.16), (0.20, -2.02, 0.03), (0.20, -2.02, -0.20), (0.36, -0.7, -0.24))], 0.04))
    c.add("Head", "Joint", k.stone([P(u * x, y, z) for u in (-1, 1) for x, y, z in ((0.17, -1.96, 0.13), (0.19, -2.16, 0.05), (0.10, -2.20, -0.10), (0.13, -2.0, -0.13))], 0.02))
    c.add("Jaw", "Fur", k.stone([P(u * x, y, z) for u in (-1, 1) for x, y, z in ((0.38, -0.25, -0.30), (0.34, -0.3, -0.56), (0.21, -1.72, -0.24), (0.15, -1.66, -0.42), (0.26, -0.9, -0.56))], 0.03))
    c.add("Jaw", "Joint", k.stone([P(u * x, y, z) for u in (-1, 1) for x, y, z in ((0.33, -0.3, -0.24), (0.19, -1.66, -0.19), (0.30, -0.3, -0.4), (0.15, -1.5, -0.34))], 0), until=1)
    for s, x in ((1, "_L"), (-1, "_R")):
        M = lambda *p: O + arr((s * p[0], p[1], p[2]))
        D = lambda *p: arr((s * p[0], p[1], p[2]))
        c.add("Head", "Joint", k.stone([M(*p) for p in ((0.28, -0.98, 0.36), (0.66, -0.42, 0.44), (0.66, -0.44, 0.10), (0.34, -1.02, 0.06), (0.4, -0.5, 0.25))], 0), until=1)
        c.add("Head", "Ember", eye(k, M(0.49, -0.82, 0.25), (s * 0.66, -0.75, 0), 0.215, 20, s, 0.46), part="eye")
        c.add("Head", "Fur", k.stone([M(*p) for p in ((0.10, -1.20, 0.34), (0.08, -0.95, 0.60), (0.56, -0.72, 0.58), (0.78, -0.30, 0.62), (0.70, 0.05, 0.80), (0.20, -0.20, 0.82), (0.60, -0.80, 0.42), (0.16, -1.15, 0.27))], 0.03))
        for i in range(3):  # fangs
            c.add("Head", "Shard", k.blade([M(0.20 - 0.01 * i, -1.86 + 0.28 * i, -0.18), M(0.20, -1.86 + 0.28 * i, -0.18 - (0.34, 0.18, 0.16)[i])], [0.055, 0.01], 0.9, 4), until=1 if i == 0 else 0)
        # ears: tall, cobalt inside
        e = lambda t: 0.33 * (1 - t ** 1.5) + 0.02
        ear = k.plate(1.55, e, 0.10, 0.12, bend=-8, rows=4, edge=0.03)
        c.add("Ear" + x, "Fur", ear.turn(basis(D(0.34, 0.34, 0.88), D(-0.45, 0.85, -0.1))).move(M(0.50, 0.02, 0.58)))
        inner = k.plate(1.2, lambda t: 0.7 * e(t), 0.03, 0.05, bend=-8, rows=3, edge=0.02)
        c.add("Ear" + x, "Deep", inner.turn(basis(D(0.34, 0.34, 0.88), D(0.45, -0.85, 0.1))).move(M(0.505, -0.06, 0.66)), until=1)
        # the ruff
        for p, d, n, l, w in (((0.62, -0.55, -0.02), (0.55, 0.80, -0.35), (0.9, -0.3, 0.1), 1.35, 0.30), ((0.66, -0.25, 0.30), (0.62, 0.78, -0.05), (0.9, -0.3, 0.3), 1.45, 0.30), ((0.46, -0.45, -0.34), (0.40, 0.75, -0.62), (0.8, -0.3, -0.4), 1.30, 0.28), ((0.60, 0.05, 0.62), (0.45, 0.85, 0.22), (0.5, -0.3, 0.9), 1.35, 0.30), ((0.30, -1.30, 0.02), (0.45, 0.88, -0.10), (0.9, -0.2, 0.2), 0.95, 0.17), ((0.16, 0.0, 0.76), (0.12, 0.92, 0.36), (0.1, -0.3, 1), 1.30, 0.30)):
            c.add("Head", "Fur", tuft(k, M(*p), D(*d), D(*n), l, w, 0.13, 0.08, 0.02), until=2 if l > 1.32 else 1)


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 3.0, 5.1))
    J("Torso", "Pelvis", (0, 1.3, 5.35))
    J("Chest", "Torso", (0, -0.9, 5.35))
    J("Neck", "Chest", (0, -3.0, 5.8))
    J("Head", "Neck", O + (0, 0.25, -0.1))
    J("Jaw", "Head", O + (0, -0.35, -0.28))
    J("Crest", "Chest", (0, -1.6, 6.8))
    for i in range(3):
        J(f"Tail{i + 1}", "Pelvis" if i == 0 else f"Tail{i}", TAIL[i])
    for s, x in ((1, "_L"), (-1, "_R")):
        J("Ear" + x, "Head", O + (s * 0.5, 0, 0.55))
        for n, P, last in (("F", FRONT, "Chest"), ("H", HIND, "Pelvis")):
            for p, m in zip(P, ("Upper", "Lower", "Foot")):
                last = J(n + m + x, last, arr(p) * (s, 1, 1)) is not None and n + m + x
    for n in PLATES:
        J(n, "Root", SNOW.centre(n))
    # ---- the body: cobalt below, prisms above
    for j, y0, y1 in (("Neck", -5.1, -2.8), ("Chest", -3.2, 0.4), ("Torso", -0.2, 2.2), ("Pelvis", 1.6, 4.7)):
        c.add(j, "Deep", T.core(k, y0, y1, 0.97, 10, 4))
    coat(c, k, "Neck", (-4.9, -4.2, -3.5), range(-50, 231, 35), 1.75, 0.46, 20, 0.12)
    coat(c, k, "Chest", (-3.1, -2.4, -1.6, -0.8), range(-18, 199, 31), 1.85, 0.50, 16, 0.10)
    coat(c, k, "Torso", (0.0, 0.8, 1.5), range(22, 159, 34), 1.5, 0.44, 13, 0.02)
    coat(c, k, "Pelvis", (2.1, 2.8, 3.5, 4.1), range(2, 179, 35), 1.5, 0.46, 15, 0.06)
    for i, (y, a, l) in enumerate(((-4.3, -90, 1.5), (-3.7, -74, 1.7), (-3.7, -106, 1.7), (-3.0, -90, 1.7), (-2.3, -72, 1.3), (-2.3, -108, 1.3))):  # the breast
        n = T.out(y, a)
        c.add("Neck" if y < -3.4 else "Chest", "Fur", tuft(k, T.point(y, a, -0.08), unit(arr((0, 0.62, -0.72)) + n * 0.3), n, l, 0.44, 0.17, 0.08), until=2 if a == -90 else 1)
    # ---- tail: a brush of long prisms, blue at the ends
    for i in range(3):
        a, b = arr(TAIL[i]), arr(TAIL[i + 1])
        d = unit(b - a)
        q = Bone(a, b, [(0, (0.46, 0.50, 0.44)[i]), (1, (0.50, 0.44, 0.15)[i])], (0, 0, 1))
        j = f"Tail{i + 1}"
        c.add(j, "Deep", q.core(k, 0.9, 7, (-0.05, 1.0), 3, 0.03))
        for r in range(2):
            for e in range(7):
                g = 360 * e / 7 + 26 * r + 13 * i + 90
                n = q.point(1, g, 1) - q.point(1, g, 0)
                l, w = (1.75, 1.95, 1.8)[i] * k.u(0.92, 1.1), (0.40, 0.46, 0.42)[i]
                t = tuft(k, q.point((0.06 + 0.5 * r) * q.size, g, -0.1), d + n * (0.30 if i else 0.22), n, l, w, 0.16, 0.06)
                blue = i * 0.34 + r * 0.16 > 0.45 and e % 2
                if blue:
                    t.tint = np.tile(rgb("#A7CDF4"), (len(t.v), 1))
                c.add(j, "Shard" if blue else "Fur", t, until=2 if (e + r) % 2 == 0 else 1)
        if i == 2:
            c.add(j, "Fur", tuft(k, b - d * 0.5, d, (0, 0.3, 1), 1.5, 0.34, 0.15, 0.04, 0.02))
    legs(c, k, 1, "L")
    legs(c, k, -1, "R")
    head(c, k)
    # ---- the crest: a great shard over the withers, more ice on the left
    for x, y, l, r, dx, dy, last in ((0.20, -2.75, 2.75, 0.44, 0.16, 0.60, 2), (-0.28, -3.05, 1.75, 0.30, -0.30, 0.62, 2), (0.62, -2.35, 1.85, 0.33, 0.50, 0.66, 2), (0.10, -1.85, 2.1, 0.38, 0.05, 0.85, 2), (0.66, -1.45, 1.45, 0.27, 0.50, 0.95, 1), (-0.30, -1.2, 1.3, 0.25, -0.18, 1.0, 1), (0.16, -0.75, 1.55, 0.29, 0.12, 1.1, 2), (0.50, -0.3, 1.05, 0.21, 0.4, 1.2, 1), (0.0, 0.35, 1.2, 0.23, -0.04, 1.2, 1), (0.1, 1.2, 0.95, 0.19, 0.1, 1.3, 1)):
        z = T.at(y)
        up = z[2] + z[1] * math.sqrt(max(0, 1 - (x / z[0]) ** 2)) - 0.12
        c.add("Crest" if y < 0 else "Torso", "Shard", shard(k, (x, y, up), (dx, dy, 1), l, r, (1, 0, 0), 0.6, 0.03, hue=k.u(0, 0.3)), until=last)
    c.add("Neck", "Shard", shard(k, (0.18, -4.1, 7.0), (0.14, 0.7, 0.9), 1.5, 0.26, (1, 0, 0), 0.6, 0.03))

    # ---- asleep: the drift and the trail that leads to it
    for n, (i, j, s) in PLATES.items():
        c.add(n, "Snow", SNOW.sheet(k, n, 0.42, 5, 5, 0.25), dormant=True, part="crust")
    q = curve([(-9.5, 0), (-7.0, 1.2), (-2, 5.6), (3, 5.0), (7.2, 2.6), (9.2, 0)], 3)
    rho, n = (0.0, 0.5, 0.9, 1.02, 1.15, 1.4, 1.8, 2.0), k.n(30, 12)
    g = np.zeros((len(rho), n + 1, 3))
    for a, r in enumerate(rho):
        for b in range(n + 1):
            t = 2 * math.pi * b / n
            x, y = math.cos(t) * r * 5.6, math.sin(t) * r * 9.2
            g[a, b] = (x, y, 0.06 + 0.55 * float(smoothstep(0.9, 1.12, r) * smoothstep(1.9, 1.25, r)) * (0.6 + 0.6 * float(noise(arr([(x, y, 0)]), 0.3, 9, 2)[0])) - 0.12 * (r > 1.9))
    c.add("Root", "Snow", k.sheet(g, 0.06, 60), dormant=True, part="field")
    for i, (x, y) in enumerate(TRAIL):  # steps of ice
        for u in range(3):
            a = 2.1 * u + i
            c.add("Root", "Shard", shard(k, (x + 0.34 * math.cos(a), y + 0.34 * math.sin(a), -0.05), (0.5 * math.cos(a), 0.5 * math.sin(a), 1), (1.15, 0.75, 0.9)[u], 0.17, (0, -1, 0), 0.8, 0.02), dormant=True, part="field", until=2 if u == 0 else 1)
        c.add("Root", "Glow", k.stone([(x + 0.30 * math.cos(0.8 * e), y + 0.30 * math.sin(0.8 * e), 0.10) for e in range(8)] + [(x, y, 0.42)], 0), dormant=True, part=f"trail{i + 1}")
    for x, y, l in ((5.6, 4.5, 3.2), (-6.0, 1.5, 2.6), (-4.4, 8.0, 2.0)):
        for u in range(3):
            c.add("Root", "Shard", shard(k, (x + k.u(-0.6, 0.6), y + k.u(-0.6, 0.6), -0.1), (k.u(-0.4, 0.4), k.u(-0.3, 0.3), 1), l * (1, 0.66, 0.45)[u], l * 0.18, (0, -1, 0), 0.7, 0.03), dormant=True, part="field", until=2 if u == 0 else 1)

    c.socket("Head", "Head", O + (0, -2.1, 0.1))
    c.socket("CoreExpose", "Chest", (0.2, -2.4, 8.3))
    c.socket("CrestGlow", "Crest", (0.3, -2.2, 8.6), (0, 0, 1))
    c.socket("Drift", "Root", (0, -1, 2.4), (0, 0, 1))
    c.socket("DriftNose", "Root", (0, -7.2, 1.2), (0, -0.5, 1))
    c.socket("Coat", "Torso", (0, 0, 6.6), (0, 0, 1))
    c.socket("TailTip", "Tail3", TAIL[3], (0, 1, -0.5))
    c.socket("Recovery", "Root", (0, -6, 0))
    for s, x in ((1, "L"), (-1, "R")):
        c.socket("FootF" + x, "FFoot_" + x, (s * 1.28, -2.7, 0), (0, 0, -1))
        c.socket("FootH" + x, "HFoot_" + x, (s * 1.22, 3.4, 0), (0, 0, -1))
    c.proxy("Body", "Chest", (0, -1.6, 5.4), (2.8, 4.0, 3.2))
    c.proxy("Hips", "Pelvis", (0, 2.6, 5.2), (2.3, 3.8, 2.3))
    c.proxy("Head", "Head", O + (0, -0.7, 0.1), (1.6, 2.6, 1.6))
    c.proxy("Brush", "Tail2", (0, 7.2, 3.6), (1.4, 4.2, 1.6))


VIEWS = {"close": ((9.5, -15, 6.0), (0, -0.4, 4.6), 42, None), "side": ((30, 0, 6), (0, 1.0, 4.4), 34, None), "front": ((0, -30, 6), (0, 0, 4.6), 24, None), "back": ((-10, 18, 9), (0, 1.5, 4.6), 42, None), "face": ((4.2, -13, 7), (0, -4.6, 6.4), 30, None), "sleep": ((9, -34, 7), (0, -7, 2.0), 40, None), "wake": ((9, -22, 6), (0, -1, 3.6), 36, None)}
AVATAR = (-6, -3, 0)
READY = {"Pelvis": (1, 0, 0, 0, 0, -0.35), "Chest": (3, 0, 0), "Neck": (8, 0, 4), "Head": (-3, 0, 5), "Tail1": (-4, 0, 4), "Tail2": (4, 0, 6), "Tail3": (8, 0, 6)}
STANCE = {"F_L": ((0.06, -0.45, 0), (0, 0, 5)), "F_R": ((-0.06, 0.35, 0), (0, 0, -5)), "H_L": ((0.12, 0.45, 0), (0, 0, 6)), "H_R": ((-0.12, -0.6, 0), (0, 0, -6))}
TAILS = ("Tail1", "Tail2", "Tail3")


def over(n):
    i, j, s = PLATES[n]
    p = SNOW.centre(n)
    d = arr((p[0] * 1.3 + s * 1.2, p[1], 0))
    q = d * ((1.18 if j else 1.5) / math.hypot(d[0] / 5.6, d[1] / 9.2))
    if i == 0:
        q = arr((s * 2.6, -10.2, 0))
    q[2] = 0.45 + 0.2 * j
    return SNOW.lie(n, q)


def clips(rig):
    sleep = {"Pelvis": (2, 0, 0, 0, 0.3, -3.55), "Torso": (4, 0, 0), "Chest": (2, 0, 0), "Neck": (26, 0, -4), "Head": (-20, 0, -4), "Crest": (0, 0, 0), "Tail1": (22, 0, 40), "Tail2": (6, 0, 38), "Tail3": (4, 0, 34), "Ear_L": (-48, 0, 10), "Ear_R": (-48, 0, -10)}
    lay = lambda leg, x, y, yaw: (tuple(arr((x, y, rig.rest(leg)[2])) - rig.rest(leg)), (0, 0, yaw))
    den = {"F_L": lay("F_L", 1.35, -4.3, 4), "F_R": lay("F_R", -1.35, -4.5, -4), "H_L": lay("H_L", 2.2, 3.2, 18), "H_R": lay("H_R", -2.2, 3.2, -18)}
    trail = [f"trail{i + 1}" for i in range(len(TRAIL))]
    b = Beast(rig, 6.5, READY, STANCE, sleep, den, spine=("Pelvis", "Chest", "Neck", "Head"), tail=TAILS, jaw="Jaw", channels=("eye", *trail), lag=(55, 8, 0.8))
    b.level.update({t: 0.7 for t in trail})
    b.night.update({t: 0.3 for t in trail})
    end = {n: over(n) for n in PLATES}

    def after(c):
        for n, (r, p) in end.items():
            c.key(0, n, r=r, p=p)
        return c

    d = b.dormant(6, 1.4)
    w6 = 2 * math.pi / 6
    d.add(lambda t: {n: (0, 0, 0, 0, 0, 0.05 * math.sin(w6 * t)) for n, (i, j, s) in PLATES.items() if 0 < i < 4})
    for i, n in enumerate(trail):  # a glimmer wanders along the steps
        d.light(0, n, 0.3).light(1.6 + 0.35 * i, n, 0.3).light(2.0 + 0.35 * i, n, 0.9).light(2.7 + 0.35 * i, n, 0.3).light(6, n, 0.3)

    # 4.6 s: the steps light up towards the drift, the drift shivers, a muzzle, two eyes, then the wolf shakes it all off
    T_ = 4.6
    c = b.asleep("Reveal", T_)
    for i, n in enumerate(trail):
        c.light(0.05 + 0.15 * i, n, 0.3).light(0.2 + 0.15 * i, n, 1.5).light(1.2 + 0.1 * i, n, 0.8).light(T_, n, 0.7)
    c.light(1.25, "eye", 0).light(1.4, "eye", 1.4).light(1.75, "eye", 1.2).light(1.8, "eye", 0.0).light(1.92, "eye", 1.3).light(T_, "eye", 1.0)
    shiver = lambda t: float(smoothstep(0.75, 0.9, t) * smoothstep(1.3, 1.1, t))
    shake = lambda t: float(smoothstep(2.0, 2.15, t) * smoothstep(3.0, 2.75, t))
    for n, (i, j, s) in PLATES.items():
        r, p = end[n]
        c.key(0, n, r=(0, 0, 0), p=(0, 0, 0))
        if i == 0:  # off the muzzle
            t0 = 1.0 + 0.1 * (s < 0)
            c.key(t0, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0 + 0.2, n, r=(-6, 0, 0), p=(0, -0.2, 0.35), ease="out").key(t0 + 0.6, n, r=r, p=p, ease="in")
            continue
        t0 = 2.02 + 0.10 * ((i * 2 + j + (s > 0)) % 4) + 0.1 * (i == 4)
        up = 2.6 + 1.3 * math.sin(3 * i + 2 * j + s) + (0.6 if j == 0 else 0)
        c.key(t0 - 0.35, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0, n, r=(2 * s, 4 * s, 0), p=(0.1 * s, 0, 0.5), ease="io").key(t0 + 0.36, n, r=arr(r) * 0.5 + (14, 10 * s, 24 * s), p=arr((p[0] * 0.55, p[1] * 0.55, up)), ease="out").key(t0 + 0.80, n, r=r, p=p, ease="land")
    c.add(lambda t: {n: (0, 1.2 * shiver(t) * math.sin(62 * t + i), 0, 0, 0, 0.10 * shiver(t) * (1 + math.sin(55 * t + 2 * i + j))) for n, (i, j, s) in PLATES.items()} if 0.7 < t < 1.35 else {})
    c.pose(0.95, sleep).key(1.35, "Head", r=(-14, 0, -2), ease="heavy").key(1.35, "Neck", r=(18, 0, -2), ease="heavy")
    c.key(1.5, "Ear_L", r=sleep["Ear_L"]).key(1.68, "Ear_L", r=(6, 0, 0), ease="over").key(1.6, "Ear_R", r=sleep["Ear_R"]).key(1.8, "Ear_R", r=(6, 0, 0), ease="over")
    rise = {"Pelvis": (-9, 0, 0, 0, 0.4, -1.7), "Torso": (-2, 0, 0), "Chest": (-4, 0, 0), "Neck": (-6, 0, 0), "Head": (4, 0, 0)}
    c.key(1.7, "Head", r=(-14, 0, -2)).key(1.7, "Neck", r=(18, 0, -2))
    c.pose(2.3, rise, "heavy")
    c.pose(2.85, {"Pelvis": (1, 0, 0, 0, 0.1, -0.3), "Torso": (0, 0, 0), "Chest": (2, 0, 0), "Neck": (6, 0, 0), "Head": (4, 0, 0), "Tail1": (-10, 0, 0), "Tail2": (-2, 0, 0), "Tail3": (4, 0, 0)}, "io")
    c.add(lambda t: {"Pelvis": (0, 7 * shake(t) * math.sin(27 * t), 0), "Chest": (0, 11 * shake(t) * math.sin(27 * t - 0.8), 0), "Neck": (0, 7 * shake(t) * math.sin(27 * t - 1.5), 0), "Head": (0, 14 * shake(t) * math.sin(27 * t - 2.1), 0), "Tail1": (0, 0, 10 * shake(t) * math.sin(27 * t + 1.2)), "Tail3": (0, 0, 20 * shake(t) * math.sin(27 * t + 0.4)), "Ear_L": (0, 18 * shake(t) * math.sin(27 * t - 2.6), 0), "Ear_R": (0, 18 * shake(t) * math.sin(27 * t - 2.6), 0)} if 1.95 < t < 3.05 else {})
    c.foot(1.75, "F_L", *den["F_L"]).foot(1.75, "F_R", *den["F_R"])
    for leg, t0, t1, lift in (("F_L", 1.75, 2.05, 0.9), ("F_R", 1.9, 2.2, 0.9), ("H_L", 2.15, 2.45, 0.7), ("H_R", 2.3, 2.6, 0.7)):
        c.step(t0, t1, leg, STANCE[leg][0], lift, STANCE[leg][1], 14)
        c.mark(t1, "FOOT_" + leg)
    # it lowers its shoulders and looks
    c.pose(3.1, {"Pelvis": (1, 0, 0, 0, 0.1, -0.3), "Chest": (2, 0, 0), "Neck": (6, 0, 0), "Head": (4, 0, 0)}).pose(3.7, {"Pelvis": (6, 0, 0, 0, 0.3, -0.75), "Torso": (2, 0, 0), "Chest": (6, 0, 0), "Neck": (14, 0, 6), "Head": (-14, 0, 8), "Tail1": (-16, 0, 0), "Tail2": (-6, 0, 0), "Tail3": (0, 0, 0), "Ear_L": (4, 0, 0), "Ear_R": (4, 0, 0)}, "heavy")
    c.pose(4.5, merge({"Torso": (0, 0, 0), "Ear_L": (0, 0, 0), "Ear_R": (0, 0, 0)}, READY), "sine")
    for t, m in ((0.0, "DISCOVERED"), (0.2, "OMEN_START"), (1.4, "EYE_REVEAL"), (2.05, "PART_RELEASE"), (3.0, "ASSEMBLED"), (4.5, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)
    first = len(b.out)

    b.idle(6, 1.0, 1.0, extra=lambda t: {"Ear_L": (4 * math.sin(w6 * t) * (1 + math.sin(3 * w6 * t)), 0, 6 * max(0, math.sin(w6 * t + 1)) ** 4), "Ear_R": (4 * math.sin(w6 * t + 2), 0, -6 * max(0, math.sin(w6 * t + 3)) ** 4), "Torso": (0.8 * math.sin(2 * w6 * t), 0, 0)})
    b.look(5, (4, 12, 24, 28))
    global STEP
    STEP = b.walk({"H_L": 0.0, "F_R": 0.06, "H_R": 0.5, "F_L": 0.56}, 2.9, 0.72, 1.0, 0.48, 30, bob=1.0, twist=1.0, roll=0.7, drop=0.2, extra=lambda t: {"Ear_L": (-14, 0, 0), "Ear_R": (-14, 0, 0), "Tail1": (-12, 0, 0), "Tail2": (-8, 0, 0)})
    b.strike({"Pelvis": (-8, 0, 0, 0, 1.3, -1.5), "Torso": (8, 0, 0), "Chest": (14, 0, 0), "Neck": (4, 0, 0), "Head": (-16, 0, 0), "Jaw": (10, 0, 0), "Tail1": (-22, 0, 0), "Tail2": (-10, 0, 0), "Tail3": (-4, 0, 0), "Ear_L": (-40, 0, 0), "Ear_R": (-40, 0, 0), "Crest": (10, 0, 0)},
             {"Pelvis": (12, 0, 0, 0, -7.0, -0.5), "Torso": (-8, 0, 0), "Chest": (-4, 0, 0), "Neck": (-4, 0, 0), "Head": (-12, 0, 0), "Jaw": (30, 0, 0), "Tail1": (20, 0, 0), "Tail2": (8, 0, 0), "Ear_L": (-40, 0, 0), "Ear_R": (-40, 0, 0)},
             feet={"H_L": ((0.3, 0.3, 0), (0, 0, 8)), "H_R": ((-0.3, 0.1, 0), (0, 0, -8))}, feet2={"F_L": ((0.35, -8.3, 0), (0, 0, 8)), "F_R": ((-0.35, -7.9, 0), (0, 0, -8)), "H_L": ((0.3, -6.1, 0), (0, 0, 8)), "H_R": ((-0.3, -6.5, 0), (0, 0, -8))}, t=(0.85, 0.42, 1.5), hold=0.4, hop=2.8, glow="none")
    b.stagger({"Pelvis": (-6, 6, 10, 0.5, 0.9, -0.8), "Torso": (-6, 4, 8), "Chest": (-8, 4, 8), "Neck": (-10, 0, 16), "Head": (-8, 12, 14), "Jaw": (22, 0, 0), "Ear_L": (-30, 0, 0), "Ear_R": (-30, 0, 0)})
    for q in b.out[first:]:
        after(q)
    return b.out


STEP = dict(stride=2.9 / 0.48, seconds=0.72)
RESET_SECONDS = 3.2
LOOK = {"Chest": (0.2, 12, 4), "Neck": (0.5, 28, 14), "Head": (1.0, 38, 24)}
MAPPING = {"SNOW_DRIFT": ["Pelvis", "Torso", "Chest", "Neck"], "ICE_ON_THE_DRIFT": ["Crest"], "MUZZLE_UNDER_SNOW": ["Head", "Jaw"], "FALSE_SNOW": list(PLATES), "TRAIL_OF_CRYSTALS": ["Root"]}
LAMPS = [dict(socket="CrestGlow", channel="eye", color="#8ED8F6", range=9, power=0.8), dict(socket="Head", channel="eye", color=AMBER, range=6, power=0.8)]
NOTES = {"site": "The trail and the drift are its own props: five steps of ice crystals lead the visitor to it."}
FX = {"Reveal": [dict(t=0.8, kind="snow", socket="Drift", size=0.8, seconds=0.5, wide=6, rate=1.2), dict(t=1.05, kind="snow", socket="DriftNose", size=0.8, seconds=0.4, wide=2.5, rate=1.6), dict(t=2.0, kind="dust", socket="Drift", size=1.5, seconds=0.5, wide=5, rate=1.6, color="#F2F7FC"), dict(t=2.05, kind="snow", socket="Coat", size=1.3, seconds=1.0, wide=4, rate=3.4)],
      "ReadyIdle": [dict(t=1.0, kind="mist", socket="Head", size=0.55, seconds=0.5, rate=1.6, color="#E8F6FC"), dict(t=4.0, kind="mist", socket="Head", size=0.55, seconds=0.5, rate=1.6, color="#E8F6FC")],
      "ActionPreview": [dict(t=0.38, kind="snow", socket="FootFL", size=1.2, seconds=0.25, wide=1, rate=2.4), dict(t=0.38, kind="snow", socket="FootFR", size=1.2, seconds=0.25, wide=1, rate=2.4)]}
