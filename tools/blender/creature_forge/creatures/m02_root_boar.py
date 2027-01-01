"""GT_M02_ROOT_BOAR: a low, strong body of roots and bark plates, with a mane of ferns. Asleep it is a mound that breathes."""
import math

import numpy as np

from ..beast import Beast, gem, paw, taper
from ..flora import DARK, PALE, bigleaf, bundle, claw, fern, pad, wood
from ..forge import Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, both, merge, tilt

SEED = 221
BACK = 11.0
REACH = 2.0
LEGS = {
    "F_L": dict(hip="FUpper_L", knee="FLower_L", ankle="FFoot_L", pole=(0.3, 1, 0)), "F_R": dict(hip="FUpper_R", knee="FLower_R", ankle="FFoot_R", pole=(-0.3, 1, 0)),
    "H_L": dict(hip="HUpper_L", knee="HLower_L", ankle="HFoot_L", pole=(0.3, -1, 0)), "H_R": dict(hip="HUpper_R", knee="HLower_R", ankle="HFoot_R", pole=(-0.3, -1, 0)),
}
CLODS = {n: (a, (6.2 * math.cos(math.radians(a)), 6.2 * math.sin(math.radians(a)), 0.2)) for n, a in (("Clod1", -142), ("Clod2", -38), ("Clod3", 42), ("Clod4", 138))}


def looks():
    return wood(0.5, 5.0) + [Look("Earth", "#6E553A", "#2C2015", "#9C8059", "deepstone", tile=5, ao=1.0, edge=0.4, vary=0.16, rough=0.95)]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 3.6, 5.2))
    c.joint("Torso", "Pelvis", (0, 0.6, 5.7))
    c.joint("Neck", "Torso", (0, -3.0, 6.0))
    c.joint("Head", "Neck", (0, -4.5, 5.8))
    c.joint("Jaw", "Head", (0, -5.3, 4.4))
    c.joint("Mane1", "Torso", (0, -2.2, 8.3))
    c.joint("Mane2", "Torso", (0, 1.2, 8.1))
    c.joint("Tail1", "Pelvis", (0, 6.1, 5.9))
    c.joint("Tail2", "Tail1", (0, 7.3, 5.0))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.joint("Ear" + x, "Head", (s * 1.25, -4.8, 7.3))
        c.joint("FUpper" + x, "Torso", (s * 2.2, -2.2, 5.5))
        c.joint("FLower" + x, "FUpper" + x, (s * 2.75, -1.3, 3.3))
        c.joint("FFoot" + x, "FLower" + x, (s * 2.85, -2.2, 1.2))
        c.joint("HUpper" + x, "Pelvis", (s * 1.9, 4.0, 5.2))
        c.joint("HLower" + x, "HUpper" + x, (s * 2.35, 3.0, 3.2))
        c.joint("HFoot" + x, "HLower" + x, (s * 2.4, 4.5, 1.3))
    for n, (a, p) in CLODS.items():
        c.joint(n, "Root", arr(p) + (0, BACK, 0))

    def strands(joint, *a, dark=True, **kw):
        made, inner = bundle(k, *a, **dict(dict(sides=5), **kw))
        c.add(joint, "Bark", *made)
        if inner is not None:
            c.add(joint, "Bark", inner, col=DARK if dark else None)

    def moss(joint, *spots, size=0.9):
        for i, (p, n) in enumerate(spots):
            f = basis(unit(np.cross(arr(n), (0.3, 0.9, 0.2))), n)
            for q in range(2 if k.lod == 0 else 1):
                a, z = q * 2.1 + i, size * k.u(0.7, 1.05) * (1.2 if q == 0 else 0.7)
                c.add(joint, "Moss", pad(k, arr(p) + (f[:, 0] * math.cos(a) + f[:, 1] * math.sin(a)) * (0 if q == 0 else size * 0.9) - unit(n) * z * 0.12, n, z, 0.34, i * 3 + q, 8), until=1)

    # ---- barrel: roots side by side from the chest to the hips
    strands("Torso", [(0, 2.6, 5.7), (0, 0.4, 5.9), (0, -2.2, 6.2), (0, -3.6, 6.1)], [2.45, 2.85, 3.0, 2.2], strands=10, thick=0.35, twist=38, steps=6, out=0.76, core=0.86)
    strands("Pelvis", [(0, 1.6, 5.6), (0, 3.8, 5.6), (0, 5.7, 5.6)], [2.5, 2.5, 1.35], strands=9, thick=0.38, twist=-34, steps=6, out=0.74, core=0.84)
    strands("Neck", [(0, -2.2, 6.1), (0, -3.6, 6.1), (0, -4.7, 5.9)], [2.35, 2.1, 1.6], strands=8, thick=0.40, twist=30, steps=5, out=0.72, core=0.86)
    for s, x in ((1, "_L"), (-1, "_R")):
        # plates of bark that curl over the shoulder and the hip
        for j, o, l, h, f, u, b in (("FUpper", (s * 2.3, -1.6, 7.9), 3.9, 1.35, (s * 0.45, -0.1, -0.9), (s, -0.25, 0.3), 30), ("FUpper", (s * 2.9, -3.1, 7.0), 2.9, 0.95, (s * 0.25, 0.25, -0.95), (s * 0.8, -0.6, 0.1), 26),
                                    ("HUpper", (s * 1.7, 4.0, 7.5), 3.6, 1.3, (s * 0.5, -0.05, -0.88), (s, 0.2, 0.35), 30), ("HUpper", (s * 2.2, 5.4, 6.9), 2.6, 0.9, (s * 0.4, 0.1, -0.9), (s * 0.7, 0.7, 0.2), 26)):
            c.add(j + x, "Bark", k.plate(l, lambda t, h=h: h * (0.45 + 0.75 * math.sin(math.pi * min(1, 0.15 + 0.8 * t))) * (1 - 0.75 * t ** 3), 0.35, 0.42, bend=b, rows=5, edge=0.12).turn(basis(f, u)).move(o))
        curl = curve([(s * 2.0, -0.4, 8.3), (s * 3.1, -2.0, 8.1), (s * 3.5, -3.3, 6.8), (s * 3.0, -3.9, 5.5)], 4)
        c.add("FUpper" + x, "Bark", k.tube(curl, np.linspace(0.62, 0.22, len(curl)), 7, smooth=False, knobs=0.14))
        # legs
        a, b, w = (c.at(n + x) for n in ("FUpper", "FLower", "FFoot"))
        strands("FUpper" + x, [a + (0, 0, 1.0), a + (s * 0.25, 0.1, -0.5), b + (0, 0, 0.1)], [1.25, 1.35, 0.95], strands=6, thick=0.46, twist=60 * s, steps=4, out=0.64, core=0.8)
        strands("FLower" + x, [b + (0, 0, 0.5), lerp(b, w, 0.5), w + (0, 0, -0.2)], [0.95, 0.9, 0.95], strands=6, thick=0.46, twist=-60 * s, steps=3, out=0.64, core=0.8)
        spur = claw(k, [b + (s * 0.5, -0.5, 0.3), b + (s * 0.6, 0.6, 0.35), b + (s * 0.5, 1.7, 0.9)], [0.5, 0.42, 0.05], 6)
        c.add("FLower" + x, "Bark", spur, until=1)
        body, toes, claws = paw(k, (w[0], w[1] - 0.35, 0), 1.75, 3, 30, 0.34, flat=0.8)
        c.add("FFoot" + x, "Bark", body, *toes)
        c.add("FFoot" + x, "Bark", *claws, col=PALE * 0.8, until=1)
        moss("FLower" + x, (b + (s * 0.75, -0.55, 0.1), (s * 0.6, -0.7, 0.4)), (lerp(b, w, 0.6) + (s * 0.7, 0.2, 0), (s, 0, 0.3)), size=0.72)
        moss("FUpper" + x, (a + (s * 1.0, -0.9, 2.0), (s * 0.6, -0.3, 1)), (a + (s * 1.5, 0.5, 1.0), (s, 0.1, 0.5)), size=1.05)
        a, b, w = (c.at(n + x) for n in ("HUpper", "HLower", "HFoot"))
        strands("HUpper" + x, [a + (0, 0.2, 0.9), a + (s * 0.25, 0, -0.4), b + (0, 0, 0)], [1.3, 1.35, 0.85], strands=6, thick=0.46, twist=50 * s, steps=4, out=0.64, core=0.8)
        strands("HLower" + x, [b + (0, 0, 0.35), lerp(b, w, 0.5), w + (0, 0, 0)], [0.85, 0.72, 0.68], strands=5, thick=0.5, twist=-50 * s, steps=3, out=0.6, core=0.8)
        g = arr((w[0], w[1] - 0.7, 0))
        c.add("HFoot" + x, "Bark", gem(k, [(w + (0, 0.2, 0.2), 0.62, 0.6), (g + (0, 0.1, 0.8), 0.8, 0.7)], 7, 0.08, up=(0, 1, 0)))
        body, toes, claws = paw(k, g, 1.55, 3, 28, 0.32, flat=0.8)
        c.add("HFoot" + x, "Bark", body, *toes)
        c.add("HFoot" + x, "Bark", *claws, col=PALE * 0.8, until=1)
        moss("HLower" + x, (b + (s * 0.6, -0.55, 0.3), (s * 0.5, -0.8, 0.4)), size=0.7)
        moss("HUpper" + x, (a + (s * 0.9, 0.3, 2.0), (s * 0.7, 0.2, 1)), (a + (s * 1.3, -0.7, 0.7), (s, -0.3, 0.3)), size=0.95)
        c.proxy("FLeg" + x, "FLower" + x, (s * 2.8, -1.9, 2.0), (2.2, 2.8, 4.0))
        c.proxy("HLeg" + x, "HLower" + x, (s * 2.4, 3.8, 2.0), (2.0, 2.8, 4.0))
    # ---- head: a wedge of old wood; brow, cheeks, a blunt snout
    c.add("Head", "Bark", gem(k, [((0, -3.9, 6.3), 1.5, 1.5), ((0, -5.1, 6.1), 1.7, 1.55), ((0, -6.3, 5.35), 1.2, 1.1), ((0, -7.9, 4.75), 0.86, 0.78)], 9, 0.14))
    snout = k.lathe([(0.0, 0.5), (0.72, 0.46), (0.98, 0.22), (1.0, -0.08), (0.8, -0.4)], 14, angle=45).scale((1.02, 0.94, 1))
    c.add("Head", "Bark", snout.turn(basis((0, 0.2, 1), (0, -1, 0.12))).move((0, -8.1, 4.75)), col=rgb("#8A6A4C"))
    for s in (1, -1):
        c.add("Head", "Bark", k.ball((0.2, 0.16, 0.3), 8, (s * 0.38, -8.58, 4.85)), col=DARK * 0.6, until=1)
        ridge = curve([(s * 0.25, -7.5, 5.55), (s * 0.55, -6.3, 6.35), (s * 1.3, -5.4, 7.0), (s * 1.75, -4.3, 7.2)], 4)
        c.add("Head", "Bark", k.tube(ridge, np.interp(np.linspace(0, 1, len(ridge)), [0, 0.45, 1], [0.16, 0.5, 0.32]), 7, smooth=False, knobs=0.12))
        for i, (o, f, l, h) in enumerate((((s * 1.2, -5.7, 5.7), (s * 0.45, 0.6, -0.65), 2.7, 0.75), ((s * 0.85, -6.9, 4.9), (s * 0.35, 0.85, -0.3), 2.6, 0.62))):
            c.add("Head", "Bark", k.plate(l, h, 0.25, 0.3, bend=-24, rows=5, edge=0.09).turn(basis(f, (s, -0.45, 0.2))).move(o), until=2 if i == 0 else 1)
        c.add("Head", "Glow", k.stone([(s * a, b, z) for a, b, z in ((0.55, -7.05, 5.55), (1.2, -6.4, 6.05), (1.66, -5.75, 6.2), (1.58, -5.95, 5.86), (1.1, -6.6, 5.5), (0.8, -5.9, 5.8))], 0), part="eye")
        t = curve([(s * 0.75, -6.7, 4.35), (s * 2.1, -7.25, 3.95), (s * 3.35, -7.5, 4.55), (s * 3.85, -7.2, 6.0)], 5)
        c.add("Head", "Bark", k.tube(t, np.interp(np.linspace(0, 1, len(t)), [0, 0.35, 0.75, 1], [0.52, 0.6, 0.4, 0.04]), 8, smooth=False, knobs=0.06), col=PALE)
        c.add("Head", "Bark", k.tube([(s * 2.5, -7.35, 4.3), (s * 2.75, -7.9, 4.6), (s * 2.9, -8.1, 5.2)], [0.26, 0.2, 0.03], 6), col=PALE, until=1)
        for q in (0, 1, 2):
            c.add("Head", "Leaf", bigleaf(k, (s * 3.0, -7.3, 4.9), (s * (0.5 - 0.5 * q), 0.5 - 0.3 * q, 0.8), (0, 1, 0.2), 0.95, 0.24, 30, tint=(1.2, 1.2, 0.8)), until=1)
        e = k.plate(2.0, lambda t: 0.62 * math.sin(math.pi * min(1, 0.22 + 0.78 * t)) + 0.02, 0.16, 0.2, bend=-16, rows=6, edge=0.06)
        c.add("Ear" + ("_L" if s > 0 else "_R"), "Bark", e.turn(basis((s * 0.62, 0.35, 0.75), (s * 0.3, -1, 0.3))).move((s * 1.2, -4.8, 7.15)))
        moss("Head", ((s * 1.5, -4.6, 7.0), (s * 0.8, -0.1, 0.8)), size=0.55)
        for i in range(4):  # leaves of the cheek
            c.add("Head", "Leaf", bigleaf(k, (s * (1.5 + 0.05 * i), -4.6 + 0.35 * i, 5.6 - 0.55 * i), (s * 0.55, 0.45, -0.75), (s, -0.3, 0.3), 1.7 - 0.15 * i, 0.42, 30, tint=(0.95, 1.05, 0.8)), until=1)
    c.add("Jaw", "Bark", gem(k, [((0, -5.0, 4.4), 0.95, 0.5), ((0, -6.4, 4.1), 0.72, 0.42), ((0, -7.6, 4.0), 0.5, 0.3)], 7, 0.08))
    for s in (1, -1):  # sap between the roots of the flanks
        for i, (y, z, l) in enumerate(((-0.3, 5.9, 0.85), (0.9, 5.3, 1.0), (2.0, 5.9, 0.75))):
            c.add("Torso", "Glow", k.stone([(0, -l, 0), (0, l, 0.1), (s * 0.22, 0, 0.2), (s * 0.22, 0.1, -0.16), (-s * 0.3, 0, 0)], 0).move((s * (2.72 - 0.08 * i), y, z)), part="core", until=2 if i == 1 else 1)
    strands("Torso", [(0, -2.0, 3.6), (0, -3.5, 3.9), (0, -4.2, 4.9)], [0.9, 1.2, 1.1], strands=6, thick=0.4, twist=20, steps=5, out=0.7, core=0.0)
    # ---- mane: fronds from the brow to the loins
    rows = [("Head", (0, -5.0, 7.5), 2.2, 28, 2), ("Neck", (0, -4.1, 7.9), 3.2, 40, 3), ("Mane1", (0, -3.0, 8.5), 4.3, 48, 3), ("Mane1", (0, -1.9, 8.75), 4.6, 40, 3), ("Mane1", (0, -0.8, 8.7), 4.3, 34, 3), ("Mane2", (0, 0.4, 8.5), 4.0, 30, 3), ("Mane2", (0, 1.7, 8.2), 3.6, 26, 3), ("Mane2", (0, 3.0, 7.8), 3.0, 22, 2)]
    for i, (j, p, l, a, n) in enumerate(rows):
        for q in range(n):
            v = (q - (n - 1) / 2) * (1.0 if n == 3 else 1.3)
            a1 = math.radians(a + k.u(-5, 5) - 12 * abs(v))
            d = (v * 0.55 + k.u(-0.08, 0.08), math.cos(a1), math.sin(a1))
            g = k.u(0.9, 1.15)
            c.add(j, "Leaf", *fern(k, arr(p) + (v * 0.75, 0.1 * abs(v), -0.28 * abs(v)), d, (v * 0.3, -math.sin(a1), math.cos(a1)), l * (1 if v == 0 else 0.86) * k.u(0.92, 1.08), l * 0.34, 7, 0.7, tint=(1.05 * g, 1.15 * g, 0.85 * g)), until=2 if v == 0 or n == 2 else 1)
    for p, j, a, r in ((((0, 5.9, 6.0), (0, 6.8, 5.7), (0, 7.3, 5.0)), "Tail1", 0, (0.34, 0.24, 0.17)), (((0, 7.3, 5.0), (0.2, 7.9, 4.2), (-0.1, 8.5, 4.1), (-0.3, 8.8, 4.7)), "Tail2", 0, (0.18, 0.14, 0.1, 0.03))):
        c.add(j, "Bark", k.tube(p, r, 6, knobs=0.15))
    for s in (1, -1):
        c.add("Tail2", "Leaf", bigleaf(k, (-0.2, 8.6, 4.4), (s * 0.7, 0.5, 0.4), (0, 0, 1), 1.0, 0.28, 30), until=1)
    # ---- asleep: a mound. Three clods give way; the ring of earth stays.
    def clod(joint, a, t, size, dormant=True):
        r, h = 7.4, 6.6
        q, e = math.radians(a), math.radians(90 * t)
        p = arr((math.cos(q) * math.cos(e) * r, math.sin(q) * math.cos(e) * r + BACK, math.sin(e) * h))
        n = unit((math.cos(q) * math.cos(e) * h, math.sin(q) * math.cos(e) * h, math.sin(e) * r))
        stone = k.rock((size * k.u(1.0, 1.25), size * k.u(0.9, 1.1), 1.5), 0.16, 15).turn(basis(unit(np.cross(n, (math.sin(q), -math.cos(q), 0.1))), n)).move(p - n * 0.5)
        c.add(joint, "Earth", stone, dormant=True, part="mound")
        if k.u(0, 1) < 0.62:
            b = pad(k, p + n * 0.25, n, size * 0.42, 0.24, int(a), 8)
            c.add(joint, "Moss", b, dormant=True, part="mound", until=1)
        return p, n

    for name, (mid, _) in CLODS.items():
        half = 44
        crust = k.lathe([(6.0, -0.3), (5.5, 2.3), (3.9, 4.3), (0.9, 5.3), (0.6, 5.9), (4.5, 4.9), (6.4, 2.7), (7.0, -0.3)], 8, arc=(mid - 46, mid + 46), angle=40)
        c.add(name, "Earth", crust.move((0, BACK, 0)), dormant=True, part="mound")
        for t, m, size in ((0.16, 4, 3.5), (0.45, 3, 3.5), (0.72, 2, 3.2)):
            for i in range(m):
                clod(name, mid - half + 2 * half * (i + 0.5) / m, t, size)
        for i in range(2):  # roots that hold the mound
            a = math.radians(mid + (i - 0.5) * 50)
            pts = [arr((math.cos(a + 0.1 * j) * math.cos(t * 1.57) * 7.6, math.sin(a + 0.1 * j) * math.cos(t * 1.57) * 7.6 + BACK, math.sin(t * 1.57) * 6.9)) for j, t in enumerate((0.86, 0.6, 0.34, 0.12))]
            c.add(name, "Bark", k.tube(pts, [0.16, 0.34, 0.42, 0.4], 6, knobs=0.2, seed=i), dormant=True, part="mound", until=1)
    for i in range(15):
        a = 2 * math.pi * i / 15 + 0.1
        z = k.u(1.6, 2.6)
        c.add("Root", "Earth", k.rock((z * 1.3, z * 1.2, z * 0.8), 0.14, 14, (math.cos(a) * k.u(8.0, 9.2), math.sin(a) * k.u(8.0, 9.2) + BACK, 0.25)), dormant=True, part="ring")
        if i % 3 == 0:
            c.add("Root", "Leaf", *fern(k, (math.cos(a) * 8.9, math.sin(a) * 8.9 + BACK, 0.6), (math.cos(a), math.sin(a), 0.8), (0, 0, 1), 2.4, 0.8, 7, 0.7), dormant=True, part="ring", until=1)
    for i in range(6):
        a = 2 * math.pi * (i + 0.3) / 6
        d = arr((math.cos(a), math.sin(a), 0))
        c.add("Root", "Bark", claw(k, [d * 6.8 + (0, BACK, 1.0), d * 8.8 + (0, BACK, 0.7), d * 10.6 + (-d[1], d[0] + BACK, 0.1)], [0.55, 0.45, 0.08], 6, seed=i), dormant=True, part="ring", until=1)
    c.socket("Head", "Head", (0, -8.2, 4.9))
    c.socket("CoreExpose", "Torso", (0, -3.2, 5.0))
    c.socket("TuskTip_L", "Head", (3.85, -7.2, 5.9))
    c.socket("TuskTip_R", "Head", (-3.85, -7.2, 5.9))
    c.socket("MoundTop", "Root", (0, BACK, 6.0))
    c.socket("MoundFront", "Root", (0, BACK - 6.5, 0.8))
    for s, x in ((1, "L"), (-1, "R")):
        c.socket("FootF" + x, "FFoot_" + x, (s * 2.85, -3.0, 0))
        c.socket("FootH" + x, "HFoot_" + x, (s * 2.4, 3.4, 0))
    c.proxy("Body", "Torso", (0, -0.9, 6.1), (6.2, 6.4, 5.4))
    c.proxy("Hips", "Pelvis", (0, 4.0, 5.6), (5.0, 4.0, 4.6))
    c.proxy("Head", "Head", (0, -6.2, 5.4), (3.2, 5.0, 3.2))


VIEWS = {"close": ((11, -19, 7), (0, -1.5, 5.0), 45, None), "sleep": ((15, -25, 8), (0, 4, 4.2), 40, None)}
AVATAR = (-8.5, -2, 0)
READY = {"Pelvis": (0, 0, 0, 0, 0, -0.35), "Torso": (2, 0, 0), "Neck": (6, 0, 0), "Head": (2, 0, 0)}
STANCE = {"F_L": ((0.2, -0.4, 0), (0, 0, 6)), "F_R": ((-0.2, 0.4, 0), (0, 0, -6)), "H_L": ((0.15, 0.4, 0), (0, 0, 6)), "H_R": ((-0.15, -0.4, 0), (0, 0, -6))}


def clips(rig):
    sleep = {"Pelvis": (0, 0, 6, 0, BACK - 0.4, -3.3), "Torso": (4, 0, 6), "Neck": (18, 0, -14), "Head": (10, 0, -16), "Mane1": (-8, 0, 0), "Mane2": (-4, 0, 0), "Ear_L": (-30, 0, 0), "Ear_R": (-30, 0, 0), "Tail1": (-30, 0, 30)}
    at = lambda leg, x, y, z: tuple(arr((x, y + BACK, z)) - rig.rest(leg))
    den = {"F_L": (at("F_L", 2.9, -3.6, 1.2), (0, 0, 0)), "F_R": (at("F_R", -2.9, -3.6, 1.2), (0, 0, 0)), "H_L": (at("H_L", 2.9, 2.2, 1.3), (0, 0, 10)), "H_R": (at("H_R", -2.9, 2.2, 1.3), (0, 0, -10))}
    b = Beast(rig, 7.5, READY, STANCE, sleep, den, tail=["Tail1", "Tail2"], jaw="Jaw", channels=("eye", "core"))
    breath = lambda t, w, a: {n: tilt(CLODS[n][0], 1.1 * a * (1 + math.sin(w * t))) + (0, 0, 0.05 * a * (1 + math.sin(w * t))) for n in CLODS}
    d = b.dormant(6, 0.6)
    d.add(lambda t: breath(t, 2 * math.pi / 3, 0.7))

    # 4.8 s: the mound breathes, shakes, a snout comes out and smells; then the clods give way
    c = b.asleep("Reveal", 4.8)
    shake = lambda t, a, e: float(smoothstep(a, a + 0.25, t) * smoothstep(e, e - 0.2, t))
    c.add(lambda t: {n: (1.4 * math.sin(t * 41 + i) * shake(t, 0.35, 2.3), 1.2 * math.sin(t * 37 + 2 * i) * shake(t, 0.35, 2.3), 0, 0, 0, 0.10 * (1 + math.sin(t * 9)) * shake(t, 0.0, 2.3)) for i, n in enumerate(CLODS)})
    push = merge(sleep, {"Pelvis": (0, 0, -4, 0, BACK - 2.2, -2.9), "Torso": (-2, 0, -4), "Neck": (6, 0, 6), "Head": (-6, 0, 10)})
    c.pose(0.55, sleep).pose(1.35, push, "heavy")
    c.light(1.05, "eye", 0).light(1.25, "eye", 1.3).light(1.9, "eye", 1.0).light(3.2, "core", 0).light(4.4, "core", 1)
    for n, t, a, far in (("Clod1", 1.35, 14, 0.5), ("Clod2", 1.35, 14, 0.5), ("Clod3", 1.6, 3, 0.0), ("Clod4", 1.6, 3, 0.0)):
        q = math.radians(CLODS[n][0])
        out = arr((math.cos(q), math.sin(q), 0))
        end = 2.72 if n in ("Clod1", "Clod2") else 3.0
        c.key(0.5, n, r=(0, 0, 0), p=(0, 0, 0)).key(t, n, r=tilt(CLODS[n][0], a), p=out * far, ease="heavy").key(end - 0.6, n, r=tilt(CLODS[n][0], a + 2), p=out * far).key(end - 0.25, n, r=tilt(CLODS[n][0], 30), p=out * 2.0 + (0, 0, 0.5), ease="out").key(end, n, r=tilt(CLODS[n][0], 40), p=out * 2.6 - (0, 0, 3.4), ease="in")
    c.add(lambda t: {"Head": (3.5 * math.sin(t * 15) * shake(t, 1.4, 2.15), 0, 0), "Jaw": (3 * shake(t, 1.4, 2.1), 0, 0)})  # it smells
    c.key(1.35, "Head", r=push["Head"][:3]).key(1.75, "Head", r=(-2, 6, 30), ease="io").key(2.1, "Head", r=(2, -6, -8), ease="io")
    c.key(2.1, "Pelvis", r=push["Pelvis"][:3], p=push["Pelvis"][3:]).key(2.55, "Pelvis", r=(-10, 0, 0), p=(0, BACK - 4.4, 0.3), ease="heavy").key(3.1, "Pelvis", r=(6, 0, 3), p=(0, 3.4, 0.1), ease="io").key(3.6, "Pelvis", r=(-3, 0, -2), p=(0, 0.9, -0.7), ease="land").key(4.3, "Pelvis", r=READY["Pelvis"][:3], p=READY["Pelvis"][3:], ease="heavy")
    c.key(2.1, "Torso", r=push["Torso"]).key(2.6, "Torso", r=(-12, 0, 0), ease="heavy").key(3.2, "Torso", r=(8, 0, 0)).key(4.0, "Torso", r=READY["Torso"])
    c.key(2.1, "Neck", r=push["Neck"]).key(2.6, "Neck", r=(-16, 0, 0), ease="heavy").key(3.3, "Neck", r=(8, 0, 0)).key(3.85, "Neck", r=(24, 0, -6), ease="io").key(4.25, "Neck", r=(22, 0, 8), ease="io").key(4.75, "Neck", r=READY["Neck"], ease="io")
    c.key(2.6, "Head", r=(-10, 0, 0)).key(3.85, "Head", r=(22, 0, -10), ease="io").key(4.25, "Head", r=(20, 0, 12), ease="io").key(4.75, "Head", r=READY["Head"], ease="io")
    c.key(1.35, "Ear_L", r=(-20, 0, 0)).key(1.6, "Ear_L", r=(6, 0, 0), ease="over").key(1.45, "Ear_R", r=(-20, 0, 0)).key(1.7, "Ear_R", r=(6, 0, 0), ease="over").key(2.6, "Ear_L", r=(0, 0, 0)).key(2.6, "Ear_R", r=(0, 0, 0))
    for leg, t0, t1, y, lift in (("F_L", 1.9, 2.4, 5.2, 1.8), ("F_R", 2.2, 2.65, 2.9, 1.6), ("H_R", 2.35, 2.85, 6.2, 1.6), ("H_L", 2.55, 3.05, 3.4, 1.6), ("F_L", 2.7, 3.1, 0.8, 1.1), ("F_R", 3.0, 3.4, 0.4, 0.9), ("H_R", 3.1, 3.5, 0.6, 1.0), ("F_L", 3.35, 3.7, -0.4, 0.6), ("H_L", 3.4, 3.8, 0.4, 0.8), ("H_R", 3.8, 4.1, -0.4, 0.4)):
        s = 1 if leg.endswith("L") else -1
        c.step(t0, t1, leg, (s * 0.2, y, 0), lift, (0, 0, s * 6), 14)
    c.lag(["Mane1", "Mane2", "Tail1", "Tail2"], 60, 7, 0.9)
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (1.25, "EYE_REVEAL"), (2.1, "PART_RELEASE"), (2.75, "CLODS_FALL"), (3.6, "ASSEMBLED"), (4.7, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    fronds = lambda w: (lambda t: {"Mane1": (1.8 * math.sin(w * t), 0, 1.5 * math.sin(w * t + 1)), "Mane2": (2.0 * math.sin(w * t - 0.9), 0, 1.5 * math.sin(w * t)), "Ear_L": (4 * max(0, math.sin(w * t * 2)) ** 8, 0, 10 * max(0, math.sin(w * t)) ** 12), "Ear_R": (0, 0, -12 * max(0, math.sin(w * t + 2)) ** 12)})
    b.idle(6, 1.0, 1.0, extra=fronds(2 * math.pi / 6))
    b.look(5, (4, 10, 20, 24))
    global STEP
    STEP = b.walk({"H_L": 0.0, "F_R": 0.04, "H_R": 0.5, "F_L": 0.54}, 3.4, 0.82, 1.0, 0.52, 20, bob=1.3, twist=0.8, drop=0.1, extra=lambda t: {"Mane1": (3.5 * math.sin(4 * math.pi * t / 0.82), 0, 0), "Mane2": (4 * math.sin(4 * math.pi * t / 0.82 - 0.9), 0, 0), "Ear_L": (8 * math.sin(4 * math.pi * t / 0.82), 0, 0), "Ear_R": (8 * math.sin(4 * math.pi * t / 0.82), 0, 0)})
    # the charge: it scrapes the ground, lowers the tusks, and throws itself forward and up
    x, y, z = b.strike({"Pelvis": (-5, 0, 0, 0, 1.9, -0.5), "Torso": (8, 0, 0), "Neck": (26, 0, 0), "Head": (20, 0, 0), "Mane1": (22, 0, 0), "Mane2": (16, 0, 0), "Ear_L": (-30, 0, 0), "Ear_R": (-30, 0, 0)},
                       {"Pelvis": (2, 0, 0, 0, -6.4, 0.1), "Torso": (-10, 0, 0), "Neck": (-16, 0, 8), "Head": (-26, 0, 6), "Jaw": (16, 0, 0), "Mane1": (-16, 0, 0), "Mane2": (-12, 0, 0)},
                       feet={"F_R": ((-0.2, 1.3, 0), (0, 0, -6))}, feet2={"F_L": ((0.3, -7.0, 0), (0, 0, 6)), "F_R": ((-0.3, -5.6, 0), (0, 0, -6)), "H_L": ((0.3, -4.6, 0), (0, 0, 6)), "H_R": ((-0.3, -6.0, 0), (0, 0, -6))}, t=(1.15, 0.42, 1.7), hold=0.45, hop=1.3)
    b.stagger({"Pelvis": (-5, 6, 10, 0.6, 1.0, -0.7), "Torso": (-8, 6, 8), "Neck": (-14, 0, 12), "Head": (-18, 10, 12), "Jaw": (18, 0, 0), "Mane1": (14, 0, 0)})
    return b.out


STEP = dict(stride=3.4 / 0.52, seconds=0.82)
RESET_SECONDS = 3.4
LOOK = {"Torso": (0.2, 10, 3), "Neck": (0.5, 24, 12), "Head": (1.0, 32, 18)}
MAPPING = {"MOUND_CLODS": list(CLODS), "MOUND_RING": ["Root"], "HIDDEN_BODY": ["Pelvis", "Torso", "Neck", "Head", "Jaw"], "FERN_ON_TOP": ["Mane1", "Mane2"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#FFC061", range=9, power=1.0), dict(socket="Head", channel="eye", color="#FFC061", range=6, power=0.7)]
FX = {"Reveal": [dict(t=0.4, kind="dust", socket="MoundTop", size=1.8, seconds=1.8, wide=12, rate=0.6), dict(t=2.1, kind="dust", socket="MoundFront", size=2.6, seconds=0.9, wide=14, rate=1.6), dict(t=2.5, kind="leaf", socket="MoundTop", size=1.4, seconds=1.0, wide=12, rate=1.0), dict(t=3.5, kind="dust", socket="FootFL", size=1.6, seconds=0.3, rate=2)],
      "ActionPreview": [dict(t=0.1, kind="dust", socket="FootHL", size=1.8, seconds=0.4, rate=3), dict(t=0.1, kind="dust", socket="FootHR", size=1.8, seconds=0.4, rate=3)]}
