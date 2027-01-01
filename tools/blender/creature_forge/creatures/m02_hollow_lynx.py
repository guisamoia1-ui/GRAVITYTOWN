"""GT_M02_HOLLOW_LYNX: a cat of living bark. Two eyes in a hollow tree and a vine that hangs; then the bark leaps down."""
import math

import numpy as np

from ..beast import Beast, gem, paw
from ..flora import DARK, PALE, bigleaf, bundle, claw, fern, foliage, frames, pad, wood
from ..forge import Look, arr, basis, curve, euler, lerp, noise, resample, rgb, smoothstep, unit
from ..motion import Clip, both, merge

SEED = 222
BACK = 13.0
NEST = 5.0  # height of the floor of the hollow
REACH = 1.5
LEGS = {
    "F_L": dict(hip="FUpper_L", knee="FLower_L", ankle="FFoot_L", pole=(0.2, 1, 0)), "F_R": dict(hip="FUpper_R", knee="FLower_R", ankle="FFoot_R", pole=(-0.2, 1, 0)),
    "H_L": dict(hip="HUpper_L", knee="HLower_L", ankle="HFoot_L", pole=(0.2, -1, 0)), "H_R": dict(hip="HUpper_R", knee="HLower_R", ankle="HFoot_R", pole=(-0.2, -1, 0)),
}
OCHRE, FRESH, DEEP = (2.0, 1.15, 0.45), (1.25, 1.2, 0.75), (0.85, 0.95, 0.8)
TAIL = [(0, 3.8, 4.7), (0, 5.6, 3.75), (0, 7.4, 3.5), (0, 8.9, 4.4), (0, 9.7, 5.9)]


def looks():
    return wood(0.35, 4.0, bark="#7A583B") + [Look("Eye", "#B9E04A", "#B9E04A", "#B9E04A", None, ao=0, edge=0, vary=0, glow=2.2)]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 2.5, 4.7))
    c.joint("Torso", "Pelvis", (0, 1.0, 4.75))
    c.joint("Chest", "Torso", (0, -0.8, 4.8))
    c.joint("Neck", "Chest", (0, -2.4, 5.1))
    c.joint("Head", "Neck", (0, -3.6, 6.0))
    c.joint("Jaw", "Head", (0, -4.0, 5.65))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.joint("Twig" + x, "Head", (s * 0.5, -3.5, 6.75))
        c.joint("FUpper" + x, "Chest", (s * 0.95, -1.9, 4.6))
        c.joint("FLower" + x, "FUpper" + x, (s * 1.12, -1.1, 2.7))
        c.joint("FFoot" + x, "FLower" + x, (s * 1.2, -1.8, 0.75))
        c.joint("HUpper" + x, "Pelvis", (s * 0.85, 2.9, 4.6))
        c.joint("HLower" + x, "HUpper" + x, (s * 1.15, 1.9, 2.95))
        c.joint("HFoot" + x, "HLower" + x, (s * 1.15, 3.6, 1.5))
    for i in range(4):
        c.joint(f"Tail{i + 1}", "Pelvis" if i == 0 else f"Tail{i}", TAIL[i])

    def strands(joint, path, radii, n, thick, twist, steps, out=0.7, core=0.82, slim=1.0, **kw):
        made, inner = bundle(k, path, radii, n, thick, twist, 5, steps, 0.1, core, out, **kw)
        for m in made + [inner]:
            if slim != 1:
                m.v[:, 0] *= slim
        c.add(joint, "Bark", *made)
        c.add(joint, "Bark", inner, col=DARK)

    # ---- a lean body: deep chest, narrow waist
    strands("Chest", [(0, 0.6, 4.75), (0, -0.9, 4.6), (0, -2.2, 4.75), (0, -2.9, 5.1)], [0.95, 1.4, 1.35, 0.8], 10, 0.34, 34, 6, 0.76, 0.84, 0.84)
    strands("Torso", [(0, 2.0, 4.8), (0, 0.9, 4.8), (0, -0.2, 4.7)], [0.95, 0.88, 1.05], 8, 0.38, -40, 4, 0.72, 0.84, 0.86)
    strands("Pelvis", [(0, 1.4, 4.8), (0, 2.6, 4.75), (0, 3.9, 4.65)], [0.9, 1.15, 0.55], 8, 0.38, 36, 5, 0.72, 0.84, 0.9)
    strands("Neck", [(0, -2.1, 4.95), (0, -3.0, 5.45), (0, -3.6, 5.95)], [0.95, 0.72, 0.62], 7, 0.42, 60, 5, 0.68, 0.84)
    for s in (1, -1):  # openings of the chest: three flames of sap behind the bark
        for i, (y, z, h, w) in enumerate(((-2.75, 4.35, 0.85, 0.24), (-2.2, 4.0, 0.95, 0.24), (-1.45, 3.85, 0.7, 0.19))):
            x = s * (0.42 + 0.3 * i)
            n = unit((s * (0.45 + 0.3 * i), -1 + 0.38 * i, -0.15))
            f = k.stone([(0, 0, -h * 0.55), (w, 0, -h * 0.1), (-w, 0, -h * 0.1), (0.02, 0, h * 0.6), (0, 0.16, 0), (0, -0.3, 0)], 0)
            c.add("Chest", "Glow", f.turn(basis(n * -1, (0.25 * s, 0.1, 1))).move(arr((x, y, z)) + n * 0.14), part="core", until=2 if i < 2 else 1)
            for q in (1, -1):
                rim = [arr((x, y, z)) + n * 0.2 + arr((-n[1], n[0], 0)) * q * w * 1.05 * math.sin(math.pi * t) + arr((0.12 * s * t, 0, h * 1.25 * (t - 0.5))) for t in np.linspace(0, 1, 5)]
                c.add("Chest", "Bark", k.tube(rim, [0.05, 0.13, 0.15, 0.12, 0.04], 5), until=1)
    for s, x in ((1, "_L"), (-1, "_R")):
        a, b, w = (c.at(n + x) for n in ("FUpper", "FLower", "FFoot"))
        strands("FUpper" + x, [a + (-s * 0.1, 0.1, 0.75), a + (s * 0.08, 0.05, -0.3), b + (0, 0, 0)], [0.6, 0.68, 0.36], 6, 0.44, 50 * s, 5, 0.62)
        strands("FLower" + x, [b + (0, 0.02, 0.25), lerp(b, w, 0.45), w + (0, 0, -0.05)], [0.4, 0.33, 0.3], 5, 0.5, -60 * s, 4, 0.56)
        c.add("FUpper" + x, "Bark", claw(k, [b + (0, -0.2, 0.5), b + (0, 0.32, 0.05), b + (s * 0.05, 0.75, 0.35)], [0.22, 0.2, 0.03], 5), until=1)
        body, toes, claws = paw(k, (w[0], w[1] - 0.25, 0), 0.72, 4, 30, 0.6)
        c.add("FFoot" + x, "Bark", body, *toes)
        c.add("FFoot" + x, "Bark", *claws, col=PALE, until=1)
        a, b, w = (c.at(n + x) for n in ("HUpper", "HLower", "HFoot"))
        strands("HUpper" + x, [a + (-s * 0.1, 0.25, 0.7), a + (s * 0.1, -0.05, -0.35), b + (0, 0, 0)], [0.66, 0.8, 0.38], 6, 0.44, 46 * s, 5, 0.62)
        strands("HLower" + x, [b + (0, 0, 0.2), lerp(b, w, 0.45), w + (0, 0.05, 0)], [0.42, 0.34, 0.24], 5, 0.5, -46 * s, 4, 0.56)
        g = arr((w[0], w[1] - 0.95, 0))
        strands("HFoot" + x, [w + (0, 0.15, 0.1), lerp(w, g + (0, 0, 0.5), 0.5), g + (0, 0.1, 0.45)], [0.28, 0.26, 0.34], 4, 0.55, 20, 3, 0.5)
        body, toes, claws = paw(k, g, 0.68, 4, 28, 0.55)
        c.add("HFoot" + x, "Bark", body, *toes)
        c.add("HFoot" + x, "Bark", *claws, col=PALE, until=1)
        for j, p, d, u, l, t in (("FUpper", (1.5, -1.9, 4.5), (0.15, 0.35, -0.9), (1, -0.1, 0.2), 1.15, OCHRE), ("FUpper", (1.35, -2.3, 5.2), (0.3, 0.6, -0.6), (1, -0.2, 0.5), 1.25, FRESH), ("FLower", (1.25, -1.0, 2.3), (0.2, 0.5, -0.8), (1, 0.3, 0.2), 0.85, OCHRE), ("HUpper", (1.55, 2.6, 4.6), (0.1, 0.5, -0.8), (1, 0, 0.2), 1.2, FRESH), ("HUpper", (1.35, 3.1, 5.2), (0.2, 0.8, -0.35), (0.8, 0.1, 0.7), 1.2, OCHRE)):
            c.add(j + x, "Leaf", bigleaf(k, (s * p[0], p[1], p[2]), (s * d[0], d[1], d[2]), (s * u[0], u[1], u[2]), l, 0.27, 24, tint=t), until=1)
        c.proxy("FLeg" + x, "FLower" + x, (s * 1.15, -1.5, 2.0), (0.9, 1.4, 4.0))
        c.proxy("HLeg" + x, "HLower" + x, (s * 1.1, 2.6, 2.1), (0.9, 2.2, 4.2))
    # ---- leaves along the back: a collar, then a ridge that lies down
    for i, (j, y, z, l, n) in enumerate((("Neck", -3.25, 6.35, 1.3, 5), ("Neck", -2.75, 6.0, 1.5, 5), ("Chest", -2.1, 5.95, 1.6, 4), ("Chest", -1.2, 5.85, 1.5, 3), ("Chest", -0.35, 5.65, 1.4, 3), ("Torso", 0.5, 5.5, 1.35, 3), ("Torso", 1.3, 5.5, 1.35, 3), ("Pelvis", 2.1, 5.65, 1.3, 3), ("Pelvis", 2.9, 5.6, 1.2, 2), ("Pelvis", 3.6, 5.2, 1.1, 1))):
        for q in range(n):
            v = q - (n - 1) / 2
            side = v * (0.42 if n > 3 else 0.4)
            c.add(j, "Leaf", bigleaf(k, (side, y, z - 0.16 * abs(v) ** 1.6), (v * (0.34 if n < 5 else 0.5), 1, 0.34 - 0.20 * abs(v)), (v * 0.45, -0.3, 1), l * k.u(0.9, 1.1), 0.34, 26, tint=(FRESH, DEEP, OCHRE)[(i + q) % 3 if k.u(0, 1) < 0.8 else 2]), until=2 if abs(v) < 0.6 else 1)
    # ---- head
    o = c.at("Head")
    c.add("Head", "Bark", k.stone([o + q for q in ((-0.55, 0.35, 0.05), (0.55, 0.35, 0.05), (-0.72, -0.3, 0.2), (0.72, -0.3, 0.2), (-0.48, 0.1, 0.72), (0.48, 0.1, 0.72), (-0.3, -0.62, 0.66), (0.3, -0.62, 0.66), (-0.33, -1.15, 0.12), (0.33, -1.15, 0.12), (-0.2, -1.4, -0.02), (0.2, -1.4, -0.02), (-0.28, -1.25, -0.32), (0.28, -1.25, -0.32), (-0.45, 0.2, -0.45), (0.45, 0.2, -0.45))], 0.07), col=rgb("#9A7146"))
    c.add("Head", "Bark", k.stone([o + q for q in ((-0.14, -1.42, 0.08), (0.14, -1.42, 0.08), (0, -1.52, -0.1), (-0.1, -1.3, 0.16), (0.1, -1.3, 0.16))], 0.02), col=DARK, until=1)
    c.add("Jaw", "Bark", k.stone([o + q for q in ((-0.32, -0.3, -0.32), (0.32, -0.3, -0.32), (-0.18, -1.25, -0.36), (0.18, -1.25, -0.36), (0, -1.15, -0.56), (-0.22, -0.3, -0.58), (0.22, -0.3, -0.58))], 0.04), col=rgb("#9A7146"))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.add("Head", "Eye", k.stone([o + (s * a, b, z) for a, b, z in ((0.2, -1.0, 0.2), (0.42, -0.84, 0.42), (0.72, -0.48, 0.48), (0.66, -0.62, 0.27), (0.42, -0.9, 0.16), (0.4, -0.5, 0.3))], 0), part="eye")
        for p, d, u, l, h, t in (((0.16, -1.15, 0.28), (0.5, 0.75, 0.5), (0.2, -0.7, 0.8), 1.15, 0.2, OCHRE), ((0.3, -1.15, -0.02), (0.55, 0.85, -0.02), (0.8, -0.5, 0.2), 1.35, 0.26, (1.5, 1.05, 0.5)), ((0.3, -1.05, -0.26), (0.5, 0.75, -0.35), (0.8, -0.4, -0.2), 1.2, 0.22, FRESH), ((0.35, -0.1, 0.62), (0.6, 0.7, 0.25), (0.3, -0.2, 0.9), 1.3, 0.28, FRESH), ((0.55, 0.05, 0.1), (0.7, 0.6, -0.2), (0.6, -0.4, 0.5), 1.25, 0.28, DEEP)):
            c.add("Head", "Leaf", bigleaf(k, o + (s * p[0], p[1], p[2]), (s * d[0], d[1], d[2]), (s * u[0], u[1], u[2]), l, h, 20, tint=t), until=2 if l > 1.25 else 1)
        e = k.plate(0.95, lambda t: 0.26 * (1 - t ** 1.7) + 0.02, 0.07, 0.09, bend=-10, rows=4, edge=0.03)
        c.add("Head", "Bark", e.turn(basis((s * 0.5, 0.35, 0.85), (s * 0.2, -1, 0.3))).move(o + (s * 0.45, 0.0, 0.55)), col=rgb("#9A7146"))
        t0 = c.at("Twig" + x)
        main = curve([t0, t0 + (s * 0.35, 0.25, 0.55), t0 + (s * 0.55, 0.35, 1.05), t0 + (s * 0.95, 0.3, 1.5)], 3)
        c.add("Twig" + x, "Bark", k.tube(main, np.linspace(0.13, 0.03, len(main)), 5, smooth=False, knobs=0.15))
        for p, d in (((0.42, 0.28, 0.72), (0.5, -0.45, 0.35)), ((0.55, 0.35, 1.05), (-0.25, 0.3, 0.45))):
            c.add("Twig" + x, "Bark", k.tube([t0 + (s * p[0], p[1], p[2]), t0 + (s * (p[0] + d[0]), p[1] + d[1], p[2] + d[2])], [0.07, 0.02], 4), until=1)
        for i, (p, d) in enumerate((((0.95, 0.3, 1.5), (0.5, 0.1, 0.5)), ((0.8, 0.32, 1.35), (0.7, -0.4, 0.1)), ((0.92, -0.17, 1.07), (0.6, -0.5, 0.3)), ((0.3, 0.65, 1.5), (-0.2, 0.3, 0.6)), ((0.45, 0.3, 0.8), (-0.4, -0.2, 0.5)))):
            c.add("Twig" + x, "Leaf", bigleaf(k, t0 + (s * p[0], p[1], p[2]), (s * d[0], d[1], d[2]), (0.1, -0.8, 0.5), 0.55, 0.14, 25, tint=OCHRE if i % 2 else FRESH), until=2 if i < 2 else 1)
    # ---- tail: vines twisted together, leaves at the end
    path = curve(TAIL + [(0, 9.1, 7.0), (0, 8.1, 7.1)], 4)
    cut = [int(np.argmin(np.linalg.norm(path - arr(p), axis=1))) for p in TAIL[:4]] + [len(path) - 1]
    for i in range(4):
        seg = path[max(0, cut[i] - 1): cut[i + 1] + 1]
        r0 = 0.40 - 0.07 * i
        made, _ = bundle(k, seg, [r0, r0 - 0.05 if i < 3 else 0.06], 3, 0.62, 150, 5, 5 if i < 3 else 8, 0.1, None, 0.5, phase=40 * i, ends=0.8)
        c.add(f"Tail{i + 1}", "Bark", *made)
        for q in range((2, 3, 4, 7)[i]):
            t = (q + 0.5) / (2, 3, 4, 7)[i]
            p = seg[int(t * (len(seg) - 1))]
            d = unit(seg[min(len(seg) - 1, int(t * (len(seg) - 1)) + 1)] - p + 1e-6)
            sd = 1 if q % 2 else -1
            c.add(f"Tail{i + 1}", "Leaf", bigleaf(k, p, d * 0.8 + arr((sd * 0.7, 0, 0.1)), (0, 0, 1) if i < 3 else (0, 1, 0.3), (0.7, 0.75, 0.85, 1.05)[i], 0.2 if i < 3 else 0.26, 30, tint=(FRESH, OCHRE, DEEP)[q % 3]), until=2 if i == 3 and q > 3 else 1)
    # ---- asleep: a hollow tree. It stays.
    B = arr((0, BACK, 0))
    n = 15
    for i in range(n):
        a0 = 360 * i / n + 12
        off = (a0 + 90 + 180) % 360 - 180  # from the front
        pts, rad = [], []
        for z in np.linspace(-0.6, 19, k.n(11, 6)):
            h = math.exp(-((z - 8.0) / 3.1) ** 2)
            a = a0 + (math.copysign(1, off) * 46 * h * math.exp(-(off / 40.0) ** 2)) + 1.2 * z
            r = 5.6 + 2.6 * math.exp(-max(0, z) / 2.0) - 0.05 * z + 0.5 * h * math.exp(-(off / 55.0) ** 2)
            pts.append(B + (math.cos(math.radians(a)) * r, math.sin(math.radians(a)) * r, z))
            rad.append(1.35 + 0.25 * math.sin(z * 0.7 + i) - 0.015 * z)
        c.add("Root", "Bark", k.tube(pts, rad, 7, knobs=0.16, seed=i), dormant=True, part="tree")
    shell = k.lathe([(5.4, 2.2), (5.5, 8), (5.1, 14), (0.2, 16)], 16, arc=(-52, 232), angle=60)
    shell.f = [tuple(reversed(f)) for f in shell.f]
    shell.uv = None
    c.add("Root", "Bark", shell.move(B), col=DARK * 0.55, dormant=True, part="tree")
    c.add("Root", "Bark", k.rock((9.6, 9.6, 2.2), 0.3, 22, B + (0, 0, NEST - 1.1)), col=DARK, dormant=True, part="tree")
    lip = curve([B + (-4.6, -4.2, 6.2), B + (-2.4, -6.2, 5.0), B + (1.0, -6.6, 4.7), B + (4.2, -4.6, 6.0)], 4)
    c.add("Root", "Bark", k.tube(lip, np.linspace(1.0, 0.9, len(lip)), 7, smooth=False, knobs=0.2), dormant=True, part="tree")
    for i, (pts, r) in enumerate((([(1.5, -5.2, 4.2), (2.4, -8.0, 2.6), (1.6, -10.4, 1.5), (0.6, -12.4, 0.0)], 1.15), ([(-4.5, -4.5, 3.0), (-7.2, -7.0, 1.3), (-9.4, -8.0, 0.2), (-11, -10, -0.5)], 1.0), ([(5.5, -3.0, 3.0), (8.5, -4.0, 1.2), (11.0, -6.4, -0.3)], 1.0), ([(5, 4, 2.6), (8.4, 6, 0.8), (11, 7, -0.4)], 1.0), ([(-5, 4, 2.6), (-8.4, 6, 0.8), (-11, 8, -0.4)], 1.0))):
        c.add("Root", "Bark", claw(k, [B + p for p in pts], [r, r * 0.9, r * 0.7, r * 0.25][: len(pts)], 7, seed=i), dormant=True, part="tree")
    for p, r, m in (((-3, -3, 19.5), (7, 6.5, 4), 150), ((4.5, 1, 21), (6.5, 6.5, 3.8), 130), ((-1, 5, 22), (6, 6, 3.6), 90)):
        lv, heart = foliage(k, B + p, r, m, 1.9)
        c.add("Root", "Leaf", lv, dormant=True, part="tree")
        c.add("Root", "Moss", heart, dormant=True, part="tree", col=rgb("#3E5F30"))
    for i, (p, nn, z) in enumerate((((-2.6, -6.8, 5.6), (0, -0.4, 1), 1.0), ((2.6, -6.9, 5.3), (0.2, -0.4, 1), 1.1), ((4.9, -5.0, 8.5), (0.8, -0.6, 0.3), 1.2), ((-4.9, -5.0, 9.5), (-0.8, -0.6, 0.3), 1.2), ((2.2, -8.6, 3.3), (0.1, -0.3, 1), 0.9))):
        c.add("Root", "Moss", pad(k, B + p, nn, z, 0.34, i, 9), dormant=True, part="tree", until=1)
    for i in range(7):
        a = math.radians(-90 + (i - 3) * 38)
        c.add("Root", "Leaf", *fern(k, B + (math.cos(a) * 8.0, math.sin(a) * 8.0, 0.2), (math.cos(a), math.sin(a), 0.9), (0, 0, 1), 3.0, 1.0, 7, 0.7), dormant=True, part="tree", until=1)
    c.socket("Head", "Head", o + (0, -1.2, 0.2))
    c.socket("CoreExpose", "Chest", (0, -2.9, 4.3))
    c.socket("Hollow", "Root", B + (0, -5.5, 8))
    c.socket("LandRoot", "Root", B + (1.8, -9.5, 2.5))
    c.socket("TailTip", "Tail4", (0, 8.1, 7.1))
    for s, x in ((1, "L"), (-1, "R")):
        c.socket("FootF" + x, "FFoot_" + x, (s * 1.2, -2.2, 0))
        c.socket("FootH" + x, "HFoot_" + x, (s * 1.15, 2.6, 0))
    c.proxy("Body", "Chest", (0, -1.2, 4.8), (2.4, 3.8, 2.6))
    c.proxy("Hips", "Pelvis", (0, 2.3, 4.8), (2.4, 3.4, 2.2))
    c.proxy("Head", "Head", o + (0, -0.5, 0.3), (1.6, 2.0, 1.5))


VIEWS = {"close": ((7.5, -13, 5.5), (0, -0.6, 4.4), 42, None), "sleep": ((6, -19, 6), (0, 7, 7.5), 36, None), "leap": ((17, -17, 7), (0, 5, 5.5), 36, None)}
AVATAR = (-6, -3, 0)
READY = {"Pelvis": (0, 0, 0, 0, 0, -0.35), "Torso": (2, 0, 0), "Chest": (2, 0, 0), "Neck": (4, 0, 0), "Head": (-4, 0, 0)}
STANCE = {"F_L": ((0.05, -0.45, 0), (0, 0, 4)), "F_R": ((-0.05, 0.3, 0), (0, 0, -4)), "H_L": ((0.1, 0.35, 0), (0, 0, 4)), "H_R": ((-0.1, -0.5, 0), (0, 0, -4))}
SPINE = ("Pelvis", "Chest", "Neck", "Head")


def clips(rig):
    # curled in the hollow, sideways, with the tail over the edge
    sleep = {"Pelvis": (4, 0, 74, -1.4, BACK - 5.5, NEST - 3.2), "Torso": (-6, 0, -26), "Chest": (-4, 0, -30), "Neck": (20, 0, -20), "Head": (-4, 0, 6), "Tail1": (28, 0, 104), "Tail2": (-38, 0, 0), "Tail3": (-96, 0, 0), "Tail4": (-40, 0, 0), "Twig_L": (0, 0, 0)}
    lay = lambda leg, x, y: (tuple(arr((x, y + BACK, NEST + rig.rest(leg)[2] - 0.05)) - rig.rest(leg)), (0, 0, 60))
    den = {"F_L": lay("F_L", 2.0, -4.4), "F_R": lay("F_R", 2.6, -2.6), "H_L": lay("H_L", -0.6, -4.2), "H_R": lay("H_R", -1.0, -2.2)}
    b = Beast(rig, 6.0, READY, STANCE, sleep, den, spine=SPINE, tail=["Tail1", "Tail2", "Tail3", "Tail4"], jaw="Jaw", channels=("eye", "core"))
    d = b.dormant(6, 0.5)
    d.add(lambda t: {"Tail3": (0, 0, 5 * math.sin(2 * math.pi / 6 * t)), "Tail4": (4 * math.sin(2 * math.pi / 3 * t), 0, 6 * math.sin(2 * math.pi / 6 * t - 0.8))})

    # 4.6 s: two eyes, the tail stops, a leap to the root, a landing like a cat, and it looks back
    c = b.asleep("Reveal", 4.6)
    c.light(0.35, "eye", 0).light(0.55, "eye", 1.3).light(1.0, "eye", 1.2).light(1.08, "eye", 0).light(1.2, "eye", 1.2)
    c.key(0.6, "Head", r=sleep["Head"]).key(1.1, "Head", r=(-8, 10, 2), ease="heavy").key(0.9, "Neck", r=sleep["Neck"]).key(1.4, "Neck", r=(4, 0, -22), ease="heavy")
    crouch = {"Pelvis": (-8, 0, 16, 0.6, BACK - 2.0, NEST - 2.0), "Torso": (10, 0, -6), "Chest": (16, 0, -6), "Neck": (-16, 0, -4), "Head": (-10, 0, 0), "Tail1": (6, 0, 0), "Tail2": (10, 0, 10), "Tail3": (10, 0, 14), "Tail4": (0, 0, 0)}
    c.pose(1.25, dict(sleep, Head=(-8, 10, 2), Neck=(4, 0, -22))).pose(1.95, crouch, "heavy")
    for leg, t0, x, y in (("F_L", 1.25, 2.2, -4.9), ("F_R", 1.4, 0.0, -4.9), ("H_L", 1.5, 2.0, -0.2), ("H_R", 1.62, -0.4, -0.2)):
        s = 1 if leg.endswith("L") else -1
        p = tuple(arr((x, y + BACK, NEST + rig.rest(leg)[2])) - rig.rest(leg))
        c.step(t0, t0 + 0.35, leg, p, 0.5, (0, 0, 8), 10)
    fly = {"Pelvis": (22, 0, 8, 1.2, 6.2, 4.6), "Torso": (-10, 0, 0), "Chest": (-12, 0, 0), "Neck": (-14, 0, 0), "Head": (-16, 0, 0), "Tail1": (-14, 0, 0), "Tail2": (-10, 0, 0), "Tail3": (4, 0, 0), "Tail4": (10, 0, 0)}
    on = {"Pelvis": (12, 0, 2, 1.8, 3.1, 0.4), "Torso": (8, 0, 0), "Chest": (8, 0, 0), "Neck": (-14, 0, 0), "Head": (-14, 0, 0), "Tail1": (20, 0, 0), "Tail2": (16, 0, 0), "Tail3": (10, 0, 0), "Tail4": (0, 0, 0)}
    c.pose(2.05, crouch).pose(2.35, fly, "out").pose(2.75, on, "in")
    land = {"F_L": (2.4, -11.3, 1.6), "F_R": (0.9, -11.5, 1.4), "H_L": (2.9, -7.9, 3.3), "H_R": (1.3, -7.8, 3.3)}  # on the big root
    for leg, (x, y, z) in land.items():
        front = leg[0] == "F"
        p = arr((x, y + BACK, z + rig.rest(leg)[2])) - rig.rest(leg)
        air = arr((1.9 if leg.endswith("L") else 0.5, (-9.2 if front else -2.0) + BACK, (8.2 if front else 6.4))) - rig.rest(leg)
        c.foot(2.05 if front else 2.18, leg, p=tuple(c.feet[leg]["p"][-1][1]), r=(0, 0, 8)).foot(2.42, leg, p=tuple(air), r=(40 if front else 60, 0, 0), ease="out").foot(2.68 if front else 2.84, leg, p=tuple(p), r=(18, 0, 0), ease="in")
    c.pose(3.1, {"Pelvis": (2, 0, 0, 1.8, 3.1, 1.5), "Torso": (2, 0, 0), "Chest": (0, 0, 0), "Neck": (0, 0, -16), "Head": (-6, 0, -22), "Tail1": (16, 0, 0), "Tail2": (18, 0, 0), "Tail3": (14, 0, 0), "Tail4": (0, 0, 0)}, "over")
    c.key(3.35, "Neck", r=(0, 0, -16)).key(3.35, "Head", r=(-6, 0, -22)).key(3.35, "Pelvis", r=(2, 0, 0), p=(1.8, 3.1, 1.5))
    for leg, t0, t1, lift in (("F_R", 3.35, 3.7, 0.7), ("F_L", 3.5, 3.85, 0.7), ("H_L", 3.65, 4.05, 1.0), ("H_R", 3.8, 4.2, 1.0)):
        c.step(t0, t1, leg, STANCE[leg][0], lift, STANCE[leg][1], 16)
    c.key(3.75, "Pelvis", r=(10, 0, 0), p=(0.8, 1.2, 0.3), ease="io")
    c.pose(4.35, READY, "heavy").key(4.35, "Tail1", r=(0, 0, 0)).key(4.4, "Tail2", r=(0, 0, 0)).key(4.45, "Tail3", r=(0, 0, 0))
    c.light(2.0, "core", 0).light(3.0, "core", 1.3).light(4.6, "core", 1.0)
    c.lag(b.tail, 55, 8, 0.8)
    for t, m in ((0.0, "DISCOVERED"), (0.25, "OMEN_START"), (0.5, "EYE_REVEAL"), (2.1, "PART_RELEASE"), (2.75, "FOOT_ROOT"), (3.9, "ASSEMBLED"), (4.5, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    w6 = 2 * math.pi / 6
    b.idle(6, 1.0, 1.0, extra=lambda t: {"Tail3": (4 * math.sin(w6 * t - 1), 0, 8 * math.sin(w6 * t - 1.3)), "Tail4": (6 * math.sin(w6 * t - 1.6), 0, 10 * math.sin(w6 * t - 1.9)), "Torso": (0.8 * math.sin(2 * w6 * t), 0, 0), "Twig_L": (1.5 * math.sin(w6 * t), 0, 1.5 * math.sin(w6 * 2 * t)), "Twig_R": (1.5 * math.sin(w6 * t + 1), 0, -1.5 * math.sin(w6 * 2 * t))})
    b.look(5, (4, 12, 22, 26))
    global STEP
    STEP = b.walk({"H_L": 0.0, "F_L": 0.22, "H_R": 0.5, "F_R": 0.72}, 2.5, 1.0, 0.75, 0.58, 24, bob=0.6, twist=1.3, roll=0.8, drop=0.2, extra=lambda t: {"Torso": (0, 0, 3 * math.cos(2 * math.pi * t - 0.4))})
    # the bound: it gathers itself over the hind legs and strikes with both fore paws
    b.strike({"Pelvis": (-10, 0, 0, 0, 1.2, -1.5), "Torso": (8, 0, 0), "Chest": (14, 0, 0), "Neck": (-16, 0, 0), "Head": (-12, 0, 0), "Jaw": (8, 0, 0), "Tail1": (14, 0, 0), "Tail2": (10, 0, 16), "Tail3": (6, 0, 16)},
             {"Pelvis": (16, 0, 0, 0, -6.2, -0.5), "Torso": (-8, 0, 0), "Chest": (-4, 0, 0), "Neck": (-10, 0, 0), "Head": (-14, 0, 0), "Jaw": (24, 0, 0), "Tail1": (-14, 0, 0), "Tail2": (-10, 0, 0)},
             feet={"H_L": ((0.3, 0.4, 0), (0, 0, 6)), "H_R": ((-0.3, 0.2, 0), (0, 0, -6))}, feet2={"F_L": ((0.35, -7.6, 0), (0, 0, 8)), "F_R": ((-0.35, -7.2, 0), (0, 0, -8)), "H_L": ((0.3, -5.2, 0), (0, 0, 6)), "H_R": ((-0.3, -5.6, 0), (0, 0, -6))}, t=(0.95, 0.45, 1.6), hold=0.4, hop=2.6)
    b.stagger({"Pelvis": (-6, 6, 10, 0.5, 0.9, -0.8), "Torso": (-6, 4, 8), "Chest": (-8, 4, 8), "Neck": (-14, 0, 16), "Head": (-10, 12, 14), "Jaw": (22, 0, 0)})
    return b.out


STEP = dict(stride=2.5 / 0.58, seconds=1.0)
RESET_SECONDS = 3.2
LOOK = {"Chest": (0.2, 12, 4), "Neck": (0.5, 28, 14), "Head": (1.0, 36, 22)}
MAPPING = {"BARK_CUT_OUT": ["Pelvis", "Torso", "Chest", "Neck", "Head", "Jaw"], "HANGING_VINE": ["Tail1", "Tail2", "Tail3", "Tail4"], "HOLLOW_TREE": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#FFB347", range=8, power=1.0), dict(socket="Head", channel="eye", color="#B9E04A", range=6, power=0.7)]
FX = {"Reveal": [dict(t=2.05, kind="leaf", socket="Hollow", size=1.3, seconds=1.0, wide=8, rate=1.4), dict(t=2.72, kind="dust", socket="LandRoot", size=1.3, seconds=0.25, rate=2)],
      "ActionPreview": [dict(t=0.42, kind="dust", socket="FootFL", size=1.4, seconds=0.25, rate=2), dict(t=0.42, kind="dust", socket="FootFR", size=1.4, seconds=0.25, rate=2)]}
