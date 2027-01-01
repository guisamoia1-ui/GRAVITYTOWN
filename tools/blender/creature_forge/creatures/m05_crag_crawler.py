"""GT_M05_CRAG_CRAWLER: a ridge of lilac basalt with something under it. The stones of the ridge move one after the other,
a head and hooked paws come out of the gap, and the whole back gets up and crawls into the wind."""
import math

import numpy as np

from ..beast import Beast, gem, march, paw, taper
from ..forge import arr, basis, curve, euler, lerp, smoothstep, unit
from ..motion import both, merge, put, track
from ..storm import column, crack, looks as storm_looks, slate, spike

SEED = 551
REACH = 2.2
LEG = {"F": ((2.0, -2.2, 3.7), (3.35, -1.5, 2.75), (3.05, -3.5, 1.05)), "B": ((1.9, 3.1, 3.5), (3.3, 2.2, 2.7), (2.95, 4.2, 1.0))}


def bend(n, s):
    h, k, a = (arr(p) * (s, 1, 1) for p in LEG[n])
    d = unit(a - h)
    return tuple(unit((k - h) - d * np.dot(k - h, d)))


LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=bend(n, s)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}
PELVIS = arr((0, 2.6, 3.7))
DEN = (3.2, 5.6, -90)  # of the sleeping body: where, and which way it looks
SHELL = {  # outline of each slab, its peaks, its thickness, its joint's place, its parent
    "Shell1": ([(-2.3, -3.2, 4.7), (0.2, -4.2, 4.9), (2.5, -3.1, 4.5), (3.2, -1.0, 4.9), (1.9, 0.6, 6.3), (-0.3, 0.4, 7.0), (-2.7, -0.7, 5.7)], [(0.7, -1.7, 6.4), (-0.7, -0.6, 6.95)], 1.1, (0.2, 0.3, 6.0), "Torso"),
    "Shell2": ([(-2.5, -1.5, 5.6), (-0.5, 0.0, 6.9), (-0.6, 2.7, 6.7), (-2.6, 3.5, 5.1), (-3.8, 1.7, 3.9), (-3.7, -1.1, 4.1)], [(-2.1, 0.8, 6.4)], 1.0, (-0.7, 1.0, 6.3), "Torso"),
    "Shell3": ([(2.4, -1.2, 5.6), (0.9, 0.3, 6.8), (0.8, 3.3, 6.3), (2.7, 4.5, 4.9), (4.0, 2.7, 3.7), (4.0, -0.4, 4.0)], [(2.5, 1.3, 6.1)], 1.0, (1.0, 1.4, 6.2), "Torso"),
    "Shell4": ([(-2.1, 2.5, 6.0), (0.2, 1.8, 6.9), (2.1, 3.0, 6.0), (2.8, 5.3, 4.3), (0.5, 7.7, 3.1), (-2.5, 5.9, 3.9)], [(0.1, 4.0, 6.2)], 1.0, (0.0, 2.6, 6.0), "Pelvis"),
}


def looks():
    return storm_looks(4.0, 0.15, 1.7, "#5E3D80")


def slab(k, outline, peaks, thick, width=0.09):
    """A slab broken from a ridge: its rim, its peaks, and the same rim again below."""
    o = arr(outline)
    c = o.mean(0)
    n = unit(sum((np.cross(o[i] - c, o[(i + 1) % len(o)] - c) for i in range(len(o))), np.zeros(3)))
    n = n if n[2] > 0 else -n
    return k.stone([*o, *arr(peaks), *(lerp(o, c, 0.14) - n * thick)], width)


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", PELVIS)
    J("Torso", "Pelvis", (0, 0.4, 4.1))
    J("Neck", "Torso", (0, -2.7, 3.8))
    J("Head", "Neck", (0, -4.3, 3.55))
    J("Jaw", "Head", (0, -4.8, 3.0))
    J("Tail1", "Pelvis", (0, 5.0, 3.2))
    for n, (_, _, _, p, parent) in SHELL.items():
        J(n, parent, p)
    J("Vent", "Torso", (-0.1, 1.55, 6.3))
    J("Gate", "Root", (DEN[0] - 4.2, DEN[1] + PELVIS[1] - 4.9, 0.1))
    J("Gate2", "Root", (DEN[0] - 0.2, DEN[1] + PELVIS[1] - 5.3, 0.1))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, p in LEG.items():
            last = "Torso" if n == "F" else "Pelvis"
            for i in range(3):
                J(f"{n}{i + 1}{x}", last, arr(p[i]) * (s, 1, 1))
                last = f"{n}{i + 1}{x}"

    # ---- body: dark flesh of stone under pale plates
    c.add("Torso", "Joint", gem(k, [((0, -2.9, 3.9), 1.5, 1.2), ((0, -1.2, 4.1), 2.4, 1.7), ((0, 0.9, 4.2), 2.6, 1.8)], 10, 0.10))
    c.add("Pelvis", "Joint", gem(k, [((0, 0.6, 4.1), 2.55, 1.75), ((0, 2.8, 3.9), 2.45, 1.6), ((0, 5.0, 3.4), 1.3, 0.95)], 10, 0.10))
    c.add("Neck", "Joint", gem(k, [((0, -2.3, 3.9), 1.45, 1.15), ((0, -4.0, 3.6), 1.05, 0.95)], 8, 0.08))
    c.add("Tail1", "Slate", slate(k, (0, 4.7, 3.5), (0, 6.9, 2.5), (0, 0.4, 1), 2.1, 1.3, 0.7, 0.05, 0.7, 0.08))
    for i, (j, y, z, w, h) in enumerate((("Neck", -3.75, 3.35, 0.95, 1.0), ("Neck", -3.0, 3.05, 1.25, 1.15), ("Torso", -2.1, 2.75, 1.6, 1.15), ("Torso", -0.9, 2.55, 1.75, 1.0), ("Torso", 0.4, 2.5, 1.7, 0.9))):  # throat and breast, pale
        for s in (1, -1):
            a = s * (0.5 * w)
            c.add(j, "Pale", k.stone([(a - s * 0.5 * w, y - 0.55, z - 0.1), (a + s * 0.45 * w, y - 0.5, z + 0.25 * h), (a + s * 0.62 * w, y + 0.1, z + 0.75 * h), (a + s * 0.45 * w, y + 0.75, z + 0.35 * h), (a - s * 0.5 * w, y + 0.7, z - 0.05), (a, y + 0.1, z - 0.32), (a, y, z + h)], 0.07), until=2 if i in (1, 3) else 1)
    for s in (1, -1):  # cheeks of the neck
        c.add("Neck", "Pale", k.stone([(s * x, y, z) for x, y, z in ((0.7, -4.3, 3.9), (1.25, -3.9, 3.3), (1.75, -2.6, 3.4), (1.7, -2.4, 4.3), (1.0, -3.2, 4.6), (1.5, -3.3, 3.9), (0.5, -3.2, 3.6))], 0.07))
        # a skirt of stones between the legs
        for i, (j, y, l) in enumerate((("Torso", -0.5, 1.9), ("Pelvis", 0.9, 1.7))):
            c.add(j, "Basalt" if i else "Slate", slate(k, (s * 2.2, y, 4.6), (s * 3.0, y + 0.3, 4.6 - l), (s, 0, 0.35), 1.7, 1.2, 0.6, 0.1 * s, 0.3, 0.07), until=1)
    shell(c, k)
    head(c, k)
    vent(c, k)
    for s, x in ((1, "_L"), (-1, "_R")):
        for n in "FB":
            leg(c, k, n, s, x)
    ridge(c, k)

    c.socket("Head", "Head", (0, -5.6, 4.1))
    c.socket("CoreExpose", "Vent", (-0.1, 1.55, 7.2))
    c.socket("Vent", "Vent", (-0.1, 1.55, 7.9), (0, 0, 1))
    c.socket("SpawnDust", "Root", (0, 0, 0.3))
    c.socket("RidgeDust", "Root", (DEN[0] - 1, DEN[1] + PELVIS[1] - 2, 3.0))
    c.socket("GateDust", "Root", (DEN[0] - 3, DEN[1] + PELVIS[1] - 7, 0.3))
    c.socket("Recovery", "Root", (0, -8, 0))
    for n in SHELL:
        o = arr(SHELL[n][0])
        c.socket("Gap_" + n[-1], n, o.mean(0))
        b = o.max(0) - o.min(0)
        c.proxy(n, n, o.mean(0), (float(b[0]), float(b[1]), 1.6))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n in "FB":
            a = c.at(f"{n}3{x}")
            c.socket(f"Foot_{n}{x[1]}", f"{n}3{x}", a * arr((1, 1, 0)))
            c.proxy(f"{n}Leg{x}", f"{n}2{x}", a + (0, 0.5, 0.9), (1.9, 2.6, 3.2))
    c.proxy("Body", "Torso", (0, 0.6, 3.9), (4.6, 7.0, 3.0))
    c.proxy("Head", "Head", (0, -5.5, 3.7), (2.4, 3.0, 2.0))


def shell(c, k):
    made = {}
    for i, (n, (o, p, t, _, _)) in enumerate(SHELL.items()):
        made[n] = slab(k, o, p, t)
        c.add(n, "Slate", made[n])
    # broken edges that lie on the slabs
    for j, look, o, p, t in (
            ("Shell1", "Basalt", [(-1.9, -2.9, 5.2), (-0.2, -3.5, 5.5), (0.5, -1.6, 6.7), (-0.4, -0.3, 7.25), (-1.9, -0.9, 6.5)], [(-0.7, -1.7, 6.85)], 0.6),
            ("Shell1", "Slate", [(1.0, -3.3, 5.2), (2.6, -2.5, 5.0), (2.9, -0.9, 5.5), (1.7, 0.0, 6.5), (0.9, -1.4, 6.55)], [(1.8, -1.6, 6.15)], 0.5),
            ("Shell2", "Basalt", [(-3.3, -0.6, 4.9), (-2.1, -0.3, 6.3), (-1.9, 1.7, 6.5), (-3.2, 2.0, 5.2), (-3.9, 0.9, 4.4)], [(-2.9, 0.7, 5.85)], 0.55),
            ("Shell2", "Slate", [(-2.0, 2.0, 6.3), (-0.9, 2.0, 6.95), (-0.9, 3.6, 6.3), (-2.3, 4.2, 5.1), (-3.0, 3.0, 4.9)], [(-1.8, 2.9, 6.3)], 0.5),
            ("Shell3", "Basalt", [(2.6, -0.8, 5.7), (1.6, 0.4, 6.65), (2.0, 2.2, 6.2), (3.5, 1.9, 5.0), (3.9, 0.3, 4.6)], [(2.8, 0.7, 6.15)], 0.55),
            ("Shell3", "Slate", [(1.2, 2.2, 6.6), (2.7, 2.6, 5.9), (3.7, 3.4, 4.5), (2.7, 5.0, 4.8), (1.1, 3.9, 6.1)], [(2.2, 3.6, 5.95)], 0.5),
            ("Shell4", "Basalt", [(-1.4, 3.2, 6.1), (0.4, 2.8, 6.7), (1.4, 4.2, 6.0), (0.5, 6.0, 4.9), (-1.3, 5.2, 5.1)], [(0.0, 4.4, 6.35)], 0.5)):
        made[j + look] = slab(k, o, p, t, 0.07)
        c.add(j, look, made[j + look], until=1)
    for j, at, d, l, r in (("Shell1", (-1.3, -0.9, 6.9), (-0.35, 0.75, 0.75), 1.3, 0.55), ("Shell2", (-2.5, 1.9, 6.1), (-0.5, 0.8, 0.55), 1.3, 0.5), ("Shell3", (2.3, 1.6, 6.2), (0.45, 0.8, 0.5), 1.3, 0.5), ("Shell3", (3.5, 2.6, 4.7), (0.8, 0.6, 0.1), 1.1, 0.45), ("Shell4", (1.0, 4.6, 5.9), (0.2, 0.9, 0.45), 1.3, 0.5), ("Shell4", (-1.4, 5.2, 5.1), (-0.35, 0.9, 0.3), 1.2, 0.45), ("Shell2", (-3.6, 0.9, 4.5), (-0.9, 0.5, 0.1), 1.0, 0.42)):
        c.add(j, "Basalt", spike(k, arr(at) - unit(d) * 0.35, d, l, r * 1.25, width=0.05), until=1)
    light = lambda j, stone, n, path, r=0.085: c.add(j, "Glow", crack(k, made[stone], n, path, r, 0.13), part="seam", until=1)
    light("Shell3", "Shell3Basalt", (0.75, 0, 0.66), [(1.9, 1.9, 6.3), (2.6, 1.3, 6.1), (2.9, 0.5, 5.7), (3.7, 0.5, 4.8)], 0.11)
    light("Shell3", "Shell3Slate", (0.6, 0.2, 0.75), [(2.7, 2.9, 5.9), (3.1, 3.8, 5.2), (2.6, 4.6, 5.0)], 0.10)
    light("Shell2", "Shell2Basalt", (-0.75, 0, 0.66), [(-2.2, 0.2, 6.3), (-2.9, 0.9, 5.8), (-3.0, 1.6, 5.4), (-3.7, 1.0, 4.7)], 0.11)
    light("Shell2", "Shell2Slate", (-0.5, 0.2, 0.85), [(-1.5, 2.4, 6.5), (-1.7, 3.3, 6.1), (-2.4, 3.8, 5.2)], 0.09)
    light("Shell1", "Shell1Basalt", (-0.1, -0.5, 0.85), [(-0.4, -0.7, 7.1), (-0.9, -1.6, 6.8), (-0.6, -2.4, 6.2), (-1.0, -3.0, 5.5)], 0.10)
    light("Shell1", "Shell1Slate", (0.3, -0.5, 0.8), [(1.3, -0.9, 6.5), (1.9, -1.7, 6.1), (1.6, -2.7, 5.4)], 0.085)
    light("Shell4", "Shell4Basalt", (0, 0.5, 0.85), [(0.3, 3.2, 6.6), (-0.3, 4.3, 6.3), (0.3, 5.5, 5.3)], 0.10)
    c.add("Torso", "Glow", k.stone([(-1.0, 0.9, 5.3), (0.9, 0.9, 5.3), (-0.9, 2.4, 5.3), (0.8, 2.4, 5.3), (-0.5, 1.2, 6.25), (0.4, 1.2, 6.25), (0, 2.2, 6.25)], 0), part="core", until=1)


def head(c, k):
    o = arr((0, -4.9, 3.55))
    st = lambda pts, w=0.06: k.stone([o + arr(p) for p in pts], w)
    c.add("Head", "Joint", st([(-0.95, 0.9, 0.45), (0.95, 0.9, 0.45), (-1.0, 0.8, -0.45), (1.0, 0.8, -0.45), (-0.65, -0.8, 0.3), (0.65, -0.8, 0.3), (-0.6, -0.8, -0.4), (0.6, -0.8, -0.4)]))
    # the beak: one wedge that hooks over the jaw
    c.add("Head", "Slate", st([(-0.72, -0.45, 0.62), (0.72, -0.45, 0.62), (-0.85, -0.35, -0.1), (0.85, -0.35, -0.1), (-0.34, -1.75, 0.22), (0.34, -1.75, 0.22), (-0.30, -1.9, -0.28), (0.30, -1.9, -0.28), (0, -2.15, -0.15), (0, -2.12, -0.72), (0, -1.0, 0.66)]))
    c.add("Head", "Basalt", st([(-0.45, -1.2, 0.56), (0.45, -1.2, 0.56), (0, -1.95, 0.24), (0, -1.5, 0.64), (-0.3, 0.3, 1.1), (0.3, 0.3, 1.1), (0, 0.9, 1.42), (0, -0.4, 1.02)]))
    c.add("Jaw", "Pale", st([(-0.62, 0.1, -0.35), (0.62, 0.1, -0.35), (-0.5, 0.0, -0.85), (0.5, 0.0, -0.85), (-0.28, -1.5, -0.45), (0.28, -1.5, -0.45), (0, -1.75, -0.5), (0, -1.3, -0.85)], 0.05))
    for s in (1, -1):
        sd = lambda pts, w=0.05: k.stone([o + arr(p) * (s, 1, 1) for p in pts], w)
        # brow that runs back into a blade; a second one below it
        c.add("Head", "Slate", sd([(0.25, -1.35, 0.62), (0.75, -1.0, 0.42), (1.12, 0.0, 0.62), (1.15, 0.5, 1.0), (0.45, 0.1, 1.12), (1.05, 1.75, 1.62), (0.4, -0.6, 0.95)]))
        c.add("Head", "Slate", sd([(0.85, -0.3, 0.25), (1.2, 0.2, 0.35), (1.2, 0.3, -0.35), (0.9, 0.0, -0.5), (1.55, 1.7, 0.35), (1.0, 0.7, 0.4), (1.45, 0.8, 0.05)]))
        c.add("Head", "Pale", sd([(0.7, 0.1, -0.35), (1.1, 0.4, -0.3), (1.15, 1.2, -0.5), (0.7, 1.0, -0.95), (0.55, 0.2, -0.85), (1.2, 0.8, -0.75)]), until=1)
        c.add("Head", "Glow", sd([(0.60, -1.12, 0.32), (0.95, -0.42, 0.44), (1.04, -0.28, 0.20), (0.74, -0.95, 0.10), (0.70, -0.6, 0.3)], 0), part="eye")
        line = [o + arr(p) * (s, 1, 1) for p in ((0.22, -1.1, 0.80), (0.48, -0.5, 0.98), (0.62, 0.1, 1.13), (0.98, 1.3, 1.52))]
        c.add("Head", "Glow", k.tube(line, [0.05, 0.085, 0.085, 0.02], 4, smooth=False), part="seam", until=1)
    c.add("Head", "Glow", st([(0, -1.5, 0.68), (0.12, -1.0, 0.86), (-0.12, -1.0, 0.86), (0, -0.55, 1.08), (0, -1.0, 0.7)], 0), part="seam", until=1)


def vent(c, k):
    o = arr((-0.1, 1.55, 6.2))
    c.add("Vent", "Joint", k.lathe([(1.15, 0.0), (1.02, 0.55), (0.62, 0.62), (0.5, 0.2)], 9, angle=30).move(o))
    for i in range(7):
        a = 2 * math.pi * (i + 0.2) / 7
        d = arr((math.cos(a), math.sin(a), 0))
        h = 1.55 if i % 2 else 1.3
        c.add("Vent", "Basalt", slate(k, o + d * 1.0 + (0, 0, 0.1), o + d * 0.60 + (0, 0, h), d, 0.62, 0.34, 0.32, 0, 0.15, 0.04), until=2 if i % 2 else 1)
    c.add("Vent", "Glow", k.stone([o + arr((math.cos(t) * r, math.sin(t) * r, z)) for z, r in ((0.35, 0.72), (1.0, 0.5), (1.4, 0.16)) for t in np.linspace(0, 2 * math.pi, 7)[:-1]], 0), part="core")


def leg(c, k, n, s, x):
    h, q, a = (c.at(f"{n}{i}{x}") for i in (1, 2, 3))
    f = n == "F"
    c.add(f"{n}1{x}", "Joint", gem(k, taper(h, q, 1.25, 0.85), 7, 0.07))
    c.add(f"{n}2{x}", "Joint", gem(k, taper(q, a, 0.85, 0.62), 7, 0.07))
    u, v = unit(q - h), unit(a - q)
    out = arr((s, -0.15 if f else 0.15, 0.25))
    c.add(f"{n}1{x}", "Slate", slate(k, h - u * 0.5 + out * 0.45, q + u * 0.15 + out * 0.42, out, 2.3, 1.7, 1.0, 0.08 * s, 0.3, 0.09))
    c.add(f"{n}1{x}", "Basalt", slate(k, h - u * 0.2 + (s * 0.3, -0.75, 0.3), q + (s * 0.1, -0.65, 0.1), (s * 0.5, -1, 0.3), 1.4, 1.0, 0.7, 0, 0.2, 0.07), until=1)
    c.add(f"{n}2{x}", "Slate", slate(k, q - v * 0.35 + out * 0.34, a - v * 0.1 + out * 0.28, out, 1.75, 1.3, 0.85, -0.08 * s, 0.0, 0.08))
    c.add(f"{n}2{x}", "Slate", slate(k, q - v * 0.1 + (0, -0.55, 0.05), a + (0, -0.42, 0.15), (s * 0.2, -1, 0.2), 1.35, 1.1, 0.6, 0, 0.0, 0.07), until=1)
    c.add(f"{n}2{x}", "Basalt", spike(k, q + (s * 0.35, 0.35, 0.1), (s * 0.5, 0.8 if f else 0.9, 0.55), 1.25, 0.42, width=0.05), until=1)
    # the knee: an arc of light between two stones
    m = basis(v, out)
    arc = [q + v * 0.10 + m[:, 0] * math.cos(t) * 0.98 + m[:, 2] * math.sin(t) * 1.02 for t in np.linspace(math.radians(-15), math.radians(195), 8)]
    c.add(f"{n}2{x}", "Glow", k.tube(arc, [0.05, 0.10, 0.11, 0.11, 0.11, 0.11, 0.10, 0.05], 4, smooth=False), part="seam", until=1)
    size = 1.62 if f else 1.42
    body, toes, _ = paw(k, (a[0], a[1] - 0.25, 0), size, 4, 36, 0)
    c.add(f"{n}3{x}", "Slate", body, *toes)
    c.add(f"{n}3{x}", "Basalt", slate(k, a + (0, 0.45, 0.25), a + (0, -1.0, -0.05), (0, -0.25, 1), 1.5, 1.35, 0.5, 0, 0.1, 0.06), until=1)
    for i in range(4):  # claws of pale stone: thick, blunt, hooked
        t = (i + 0.5) / 4 * 2 - 1
        g = math.radians(-90 + t * 36)
        d = arr((math.cos(g), math.sin(g), 0))
        b = arr((a[0] + t * size * 0.52, a[1] - 0.25 - size * 0.3, 0)) + d * size * (0.70 - 0.16 * abs(t))
        w = size * 0.235
        c.add(f"{n}3{x}", "Pale", k.stone([b + arr((-d[1], d[0], 0)) * (w * e) + d * y + (0, 0, z) for e, y, z in ((-1, 0, 0.16), (1, 0, 0.16), (-0.85, 0.05, 0.62), (0.85, 0.05, 0.62), (-0.7, 0.42, 0.55), (0.7, 0.42, 0.55), (-0.6, 0.40, 0.06), (0.6, 0.40, 0.06), (-0.28, 0.80, 0.02), (0.28, 0.80, 0.02), (0, 0.72, 0.30))], 0.04))


def ridge(c, k):
    """What stays of the ridge: low stones in front of the sleeper, taller ones behind, a broken step to the right."""
    x0, y0 = DEN[0], DEN[1] + PELVIS[1]
    add = lambda look, o, p, t, until=2, j="Root": c.add(j, look, slab(k, [arr(q) + (x0, y0, 0) for q in o], [arr(q) + (x0, y0, 0) for q in p], t, 0.10), dormant=True, part="ridge", until=until)
    add("Basalt", [(-1.9, -5.3, 0.3), (1.6, -5.5, 0.3), (2.3, -3.6, 2.9), (0.4, -3.2, 3.6), (-2.1, -3.5, 2.8)], [(0.2, -4.3, 2.3)], 0.9, 2, "Gate2")
    add("Slate", [(-7.0, -4.5, 0.2), (-4.4, -5.1, 0.25), (-2.0, -5.0, 0.3), (-1.8, -3.5, 3.1), (-3.5, -3.2, 3.9), (-6.3, -3.2, 2.7)], [(-4.2, -4.3, 2.4)], 0.9, 2, "Gate")
    add("Slate", [(1.2, -5.6, 0.7), (5.4, -5.0, 0.8), (5.9, -2.6, 3.3), (2.0, -2.9, 3.0)], [(3.8, -3.9, 2.6)], 1.8)
    add("Basalt", [(4.9, -4.4, 1.0), (8.2, -2.4, 0.9), (8.0, 2.8, 1.3), (5.6, 3.4, 3.7), (5.2, -1.8, 3.4)], [(6.6, 0.4, 3.0)], 2.0)
    add("Slate", [(-4.6, 3.3, 1.5), (0.4, 2.9, 3.6), (4.9, 3.0, 4.5), (5.6, 5.6, 2.2), (-3.9, 5.8, 0.6)], [(1.6, 4.0, 4.0)], 2.2)
    add("Basalt", [(-7.6, 2.6, 0.5), (-3.9, 2.4, 1.7), (-3.2, 4.9, 1.2), (-6.9, 5.1, 0.4)], [(-5.2, 3.6, 1.5)], 1.2)
    for x, y, r, h in ((8.9, 4.0, 1.5, 3.4), (7.2, 5.9, 1.6, 4.6), (9.8, 1.0, 1.2, 1.9), (4.4, 7.0, 1.5, 3.3), (10.6, 5.6, 1.3, 2.3), (1.5, 7.3, 1.2, 2.0)):
        c.add("Root", "Basalt", column(k, x0 + x, y0 + y, r, h, turn=x * 31, tilt=0.16, width=0.08), dormant=True, part="ridge", until=1)
    for x, y, z in ((-8.3, -2.8, 0.7), (-1.2, -6.9, 0.6), (4.0, -7.0, 0.8), (9.9, -3.0, 0.7), (-6.4, 6.6, 0.6)):
        c.add("Root", "Basalt", k.rock((z * 2, z * 1.6, z), 0.05, 10).move((x0 + x, y0 + y, z * 0.3)), dormant=True, part="ridge", until=1)


VIEWS = {"hero": ((-11.5, -16.5, 5.2), (0, -0.6, 3.5), 42, None), "site": ((2, -25, 5), (1.0, 4, 3.4), 42, None), "close": ((-6, -14, 4.6), (0, -4.2, 3.6), 36, None), "lair": ((-4, -12, 5), (0.5, 6.5, 2.2), 46, None), "turn": ((-15, -14, 7), (0.5, 2, 3.2), 42, None)}
AVATAR = (8.5, -4, 0)
READY = {"Pelvis": (-2, 0, 0), "Neck": (4, 0, 0), "Head": (4, 0, 0), "Tail1": (-4, 0, 0)}
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
# the stones lie closed: one slope, high at its rear
CLOSED = {"Shell1": (13, 0, 0, 0, -0.5, -0.75), "Shell2": (4, -9, 0, 0.15, 0, -0.25), "Shell3": (4, 10, 0, -0.15, 0, -0.3), "Shell4": (-11, 0, 0, 0, 0.1, 0.35), "Vent": (0, 0, 0, 0, 0, -1.15)}
SLEEP = {"Pelvis": (9, 0, DEN[2], DEN[0], DEN[1], -1.35), "Torso": (2, 0, 0), "Neck": (24, 0, 0, 0, 1.0, -0.5), "Head": (-12, 0, 0, 0, 0.9, 0), "Tail1": (-26, 0, 0), **CLOSED}


def den(rig):
    """Paws drawn in under the stones."""
    out, m, q = {}, euler(0, 0, DEN[2]), PELVIS * (1, 1, 0)
    for n in LEGS:
        p = rig.rest(n) * (0.66, 1, 1) + (0, 2.3 if n[0] == "F" else -1.2, 0)
        out[n] = (tuple(m @ (p - q) + q + (DEN[0], DEN[1], 0) - rig.rest(n)), (0, 0, DEN[2]))
    return out


def clips(rig):
    b = Beast(rig, 8, READY, STANCE, SLEEP, den(rig), spine=("Pelvis", "Torso", "Neck", "Head"), tail=("Tail1",), jaw="Jaw", lag=(50, 8, 0.7))
    w6 = 2 * math.pi / 6
    d = b.dormant(6, 0.35, 0.18)
    d.light(0, "core", 0.10).light(2.6, "core", 0.35).light(6, "core", 0.10)

    # ---- 4.9 s
    T = 4.9
    c = b.asleep("Reveal", T)
    for t, v in ((0, 0.10), (0.5, 0.5), (1.6, 0.4), (3.7, 0.6), (4.1, 2.0), (T, 1.0)):
        c.light(t, "core", v)
    for t, v in ((0, 0.06), (0.35, 0.5), (0.9, 0.35), (1.7, 1.2), (T, 0.85)):
        c.light(t, "seam", v)
    c.light(1.55, "eye", 0).light(1.7, "eye", 1.5).light(T, "eye", 1.0)
    # one stone, then the next: each lifts its edge, shakes and settles into its place on the back
    for i, n in enumerate(("Shell4", "Shell2", "Shell3", "Shell1")):
        t0 = 0.35 + 0.30 * i
        up = {"Shell4": (-20, 0, 6, 0, 0.5, 0.8), "Shell2": (2, 26, -3, -0.6, 0, 0.75), "Shell3": (2, -26, 4, 0.6, 0, 0.75), "Shell1": (-24, 0, 0, 0, -0.2, 0.9)}[n]
        rest_ = (0, 0, 0, 0, 0, 0)
        k = lambda t, v, e="io": c.key(t, n, r=v[:3], p=v[3:], ease=e)
        k(t0, CLOSED[n])
        k(t0 + 0.26, up, "out")
        k(t0 + 0.55, up)
        k(t0 + 0.95, tuple(arr(up) * 0.35), "io")
        k(2.9, tuple(arr(up) * 0.2))
        k(3.9 + 0.06 * i, rest_, "io")
        c.add(lambda t, n=n, t0=t0: {n: (0.9 * math.sin(t * 52) * float(smoothstep(t0 + 0.05, t0 + 0.2, t) * smoothstep(t0 + 0.6, t0 + 0.35, t)), 0, 0)})
    for n, t0, a in (("Gate2", 1.15, 103), ("Gate", 1.35, 106)):  # two slabs of the slope fall flat and leave the gap
        c.key(t0, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0 + 0.12, n, r=(5, 0, 0), ease="out").key(t0 + 0.42, n, r=(a, 0, 2), p=(0, -0.2, 0), ease="in").key(t0 + 0.55, n, r=(a - 5, 0, 2), ease="out").key(t0 + 0.68, n, r=(a, 0, 2), p=(0, -0.2, -0.1), ease="in")
    c.key(3.3, "Vent", r=(0, 0, 0), p=CLOSED["Vent"][3:]).key(4.0, "Vent", r=(0, 0, 0), p=(0, 0, 0.25), ease="over").key(4.4, "Vent", p=(0, 0, 0))
    c.key(1.35, "Neck", r=SLEEP["Neck"][:3], p=SLEEP["Neck"][3:]).key(1.85, "Neck", r=(-4, 0, 6), p=(0, -0.3, 0.1), ease="out").key(2.9, "Neck", r=(6, 0, 16), p=(0, 0, 0)).key(4.0, "Neck", r=(2, 0, 6)).key(4.75, "Neck", r=READY["Neck"])
    c.key(1.4, "Head", r=SLEEP["Head"][:3], p=SLEEP["Head"][3:]).key(1.9, "Head", r=(-10, 0, 14), p=(0, 0, 0), ease="out").key(2.3, "Head", r=(0, -8, 30), ease="io").key(3.3, "Head", r=(-2, 6, 20)).key(4.2, "Head", r=(8, 0, 4)).key(4.45, "Head", r=(-6, 0, 0), ease="out").key(4.85, "Head", r=READY["Head"])
    c.key(1.8, "Jaw", r=(0, 0, 0)).key(2.05, "Jaw", r=(16, 0, 0), ease="out").key(2.6, "Jaw", r=(4, 0, 0)).key(4.1, "Jaw", r=(0, 0, 0)).key(4.4, "Jaw", r=(20, 0, 0), ease="out").key(4.8, "Jaw", r=(0, 0, 0))
    c.key(1.3, "Torso", r=SLEEP["Torso"]).key(2.6, "Torso", r=(-2, 0, 8)).key(3.5, "Torso", r=(0, 0, 7)).key(4.6, "Torso", r=(0, 0, 0))
    c.key(1.8, "Tail1", r=SLEEP["Tail1"]).key(3.0, "Tail1", r=(-6, 0, -8)).key(4.6, "Tail1", r=READY["Tail1"])
    # the way out: to the left of who watches, around the low stones, and back to the middle
    line = track([(1.85, (DEN[0], DEN[1], 0), euler(0, 0, -90)), (2.5, (DEN[0] - 2.6, DEN[1] - 0.1, 0), euler(0, 0, -84)), (3.1, (-1.4, DEN[1] - 2.0, 0), euler(0, 0, -50)), (3.75, (-0.7, 1.2, 0), euler(0, 0, -14)), (4.3, (0, 0, 0), np.eye(3))])

    def way(t):
        m, p = line(max(1.85, min(4.3, t)))
        return float(p[0]), float(p[1]), math.degrees(math.atan2(m[1][0], m[0][0]))

    for t in np.linspace(1.85, 4.3, 15):
        x, y, a = way(float(t))
        u = float(smoothstep(1.85, 2.6, t))
        c.key(float(t), "Pelvis", r=(lerp(SLEEP["Pelvis"][0], -1, u), 2.5 * math.sin(7 * t) * u, a), p=(x, y, lerp(SLEEP["Pelvis"][5], -0.35, u) + 0.16 * math.sin(14 * t) * u), ease="lin" if t > 1.9 else "io")
    c.key(4.5, "Pelvis", r=(-7, 0, 0), p=(0, 0.1, 0.25), ease="out").key(4.85, "Pelvis", r=READY["Pelvis"][:3], p=(0, 0, 0), ease="io")
    march(rig, c, PELVIS, way, {"F_L": [(1.72, 2.02, 2.25), (2.35, 2.62, 2.85), (2.92, 3.18, 3.45), (3.50, 3.76, 4.3)], "F_R": [(1.95, 2.28, 2.55), (2.64, 2.90, 3.15), (3.20, 3.47, 3.8), (3.82, 4.08, 4.3)],
                                "B_R": [(1.90, 2.20, 2.45), (2.48, 2.75, 3.0), (3.05, 3.32, 3.6), (3.62, 3.90, 4.3)], "B_L": [(2.18, 2.48, 2.7), (2.78, 3.04, 3.3), (3.34, 3.62, 3.95), (3.95, 4.22, 4.3)]}, 1.1, 14)
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (0.4, "PART_RELEASE"), (1.7, "EYE_REVEAL"), (1.9, "CRAWL_OUT"), (4.25, "ASSEMBLED"), (4.8, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    stones = lambda u, a: {"Shell1": (a * math.sin(u), 0, 0), "Shell2": (0, a * math.sin(u - 0.7), 0), "Shell3": (0, -a * math.sin(u - 0.9), 0), "Shell4": (-a * math.sin(u - 1.4), 0, 0), "Vent": (0, 0, 0, 0, 0, 0.05 * a * math.sin(u - 1.0))}
    b.idle(6, 1.0, 1.0, extra=lambda t: stones(2 * w6 * t, 1.3))
    b.look(5, (3, 8, 18, 24))
    global STEP
    wl = 2 * math.pi / 1.5
    STEP = b.walk({"F_L": 0.0, "B_R": 0.10, "F_R": 0.5, "B_L": 0.60}, 2.7, 1.5, 0.9, 0.62, 16, bob=0.8, twist=1.2, roll=1.4, pitch=1.0, drop=0.25, extra=lambda t: stones(2 * wl * t, 1.8))
    # it braces, the vent draws breath, and it leaps
    brace = {"Pelvis": (-5, 0, 0, 0, 1.2, -1.05), "Torso": (4, 0, 0), "Neck": (10, 0, 0), "Head": (-10, 0, 0), "Shell1": (-9, 0, 0), "Shell2": (0, 12, 0), "Shell3": (0, -12, 0), "Shell4": (10, 0, 0), "Vent": (0, 0, 0, 0, 0, 0.35)}
    slam = {"Pelvis": (4, 0, 0, 0, -3.3, -0.55), "Torso": (4, 0, 0), "Neck": (4, 0, 0), "Head": (6, 0, 0), "Jaw": (18, 0, 0), "Shell1": (5, 0, 0), "Shell4": (-5, 0, 0), "Tail1": (-14, 0, 0)}
    go = {n: ((0.35 if n[2] == "L" else -0.35, -3.3, 0), (0, 0, 0)) for n in LEGS}
    b.strike(brace, slam, feet2=go, t=(0.85, 0.38, 1.4), hold=0.45, hop=1.7)
    y = b.out[-2]
    y.add(lambda t: {"Pelvis": (-8 * math.sin(math.pi * min(1, t / 0.38)), 0, 0, 0, 0, 1.9 * math.sin(math.pi * min(1, t / 0.38)))})
    b.stagger({"Pelvis": (-6, 11, 9, 0.5, 0.8, -0.5), "Neck": (-8, 0, 8), "Head": (-12, 8, 14), "Jaw": (12, 0, 0), "Shell1": (-10, 0, 0), "Shell2": (0, 14, 0), "Shell3": (0, -18, 0), "Shell4": (8, 0, 0)}, 1.3)
    b.core({"Pelvis": (4, 0, 0, 0, 0, -0.6), "Head": (-10, 0, 0), "Shell1": (-16, 0, 0, 0, -0.25, 0.25), "Shell2": (0, 24, 0, -0.35, 0, 0.35), "Shell3": (0, -24, 0, 0.35, 0, 0.35), "Shell4": (18, 0, 0, 0, 0.3, 0.2), "Vent": (0, 0, 0, 0, 0, 0.45)}, 0.9)
    return b.out


STEP = dict(stride=2.7 / 0.62, seconds=1.5)
RESET_SECONDS = 4.0
LOOK = {"Torso": (0.15, 6, 3), "Neck": (0.5, 24, 10), "Head": (1.0, 34, 18)}
MAPPING = {"RIDGE_1": ["Shell4"], "RIDGE_2": ["Shell2"], "RIDGE_3": ["Shell3"], "RIDGE_4": ["Shell1"], "SLABS_THAT_FALL": ["Gate", "Gate2"], "VENT_IN_THE_RIDGE": ["Vent"], "GAP_UNDER_THE_RIDGE": ["Pelvis", "Torso", "Neck", "Head", "Jaw", "Tail1"], "PAWS_IN_THE_GAP": [f"{n}{i}{x}" for n in "FB" for i in (1, 2, 3) for x in ("_L", "_R")], "RIDGE_THAT_STAYS": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#69DCE1", range=14, power=1.8)]
NOTES = {"clips": "Crawl = Locomotion, brace = TelegraphPreview, leap to the next rock = ActionPreview, vent open = CoreOpen, tuck = Reset and Dormant."}
FX = {"Dormant": [dict(t=0, kind="steam", socket="Vent", size=0.7, seconds=6, wide=0.5, rate=0.4, color="#7BE6E6")],
      "Reveal": [dict(t=0.35 + 0.30 * i, kind="dust", socket=f"Gap_{n}", size=0.9, seconds=0.35, wide=4, rate=1.6, color="#8F8CB0") for i, n in enumerate((4, 2, 3, 1))]
      + [dict(t=1.55, kind="dust", socket="GateDust", size=1.2, seconds=0.4, wide=7, rate=2.4, color="#A7A4CC"), dict(t=1.9, kind="dust", socket="RidgeDust", size=1.2, seconds=0.9, wide=9, rate=1.2, color="#A7A4CC"), dict(t=3.9, kind="steam", socket="Vent", size=1.5, seconds=1.0, wide=1.0, rate=3.0, color="#7BE6E6")],
      "ReadyIdle": [dict(t=0, kind="steam", socket="Vent", size=1.2, seconds=6, wide=0.9, rate=0.9, color="#7BE6E6")],
      "TelegraphPreview": [dict(t=0.2, kind="steam", socket="Vent", size=1.4, seconds=1.0, wide=1.0, rate=3.5, color="#7BE6E6")],
      "ActionPreview": [dict(t=0.36, kind="dust", socket="Recovery", size=1.4, seconds=0.25, wide=8, rate=3, color="#A7A4CC")],
      "CoreOpen": [dict(t=0.3, kind="steam", socket="Vent", size=1.6, seconds=1.0, wide=1.2, rate=3.5, color="#7BE6E6")]}
