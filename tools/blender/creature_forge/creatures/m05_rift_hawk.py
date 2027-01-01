"""GT_M05_RIFT_HAWK: a winged stone on a spire. One wing opens, the wind passes, the other opens; it rides once around its
rock and comes back to it."""
import math

import numpy as np

from ..beast import gem
from ..forge import arr, basis, curve, euler, lerp, smoothstep, unit
from ..motion import both, merge, put
from ..storm import Sail, bolt, column, heading, looks as storm_looks, slate, spike, turned
from ..wings import Flyer

SEED = 515
REACH = 2.4
LEGS = {"L": dict(hip="Leg1_L", knee="Leg2_L", ankle="Foot_L", pole=(0.1, 1, 0.1)), "R": dict(hip="Leg1_R", knee="Leg2_R", ankle="Foot_R", pole=(-0.1, 1, 0.1))}
TOP = 9.0  # of the spire
ARM = [arr((1.0, -0.5, 4.75)), arr((3.9, -0.7, 6.15)), arr((6.7, -1.0, 6.75))]
FINGERS = [[(9.4, -0.7, 7.25), (11.4, 0.1, 6.95), (12.7, 1.3, 5.9)], [(9.0, 0.5, 5.7), (10.6, 1.9, 4.2)], [(7.7, 0.9, 5.0), (8.3, 2.6, 2.9)]]
NAMES = ["Hand", "Fan1", "Fan2"]
FRONT = arr((0, -0.93, -0.36))
TAIL = ("Tail1", "Tail2")


def looks():
    return storm_looks(3.4, 0.17, 1.7, "#54407F")


def feather(k, a, b, face, w, thick=0.22):
    """A feather of stone: a long lozenge with a ridge."""
    a, b = arr(a), arr(b)
    m = basis(b - a, face)
    l = float(np.linalg.norm(b - a))
    pts = [(-0.28 * w, 0, 0), (0.28 * w, 0, 0), (-0.5 * w, 0.42 * l, 0), (0.5 * w, 0.5 * l, 0), (-0.36 * w, 0.84 * l, 0), (0.05 * w, l, 0), (0.02 * w, 0.06 * l, thick), (0, 0.62 * l, thick * 0.9)]
    if k.lod < 2:
        pts += [(0, 0.1 * l, -thick * 0.7), (0, 0.6 * l, -thick * 0.7)]
    return k.stone([a + m @ arr(p) for p in pts], 0)


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 0.9, 3.6))
    J("Chest", "Pelvis", (0, -0.1, 4.1))
    J("Neck", "Chest", (0, -1.3, 5.1))
    J("Head", "Neck", (0, -1.9, 6.0))
    J("Jaw", "Head", (0, -2.2, 5.8))
    J("Tail1", "Pelvis", (0, 2.1, 3.3))
    J("Tail2", "Tail1", (0, 4.0, 3.0))
    for s, x in ((1, "_L"), (-1, "_R")):
        m = arr((s, 1, 1))
        J("Fork" + x, "Tail2", m * (0.35, 5.6, 2.85))
        J("Arm" + x, "Chest", m * ARM[0])
        J("Fore" + x, "Arm" + x, m * ARM[1])
        J("Wrist" + x, "Fore" + x, m * ARM[2])
        for n in NAMES:
            J(n + x, "Wrist" + x, m * ARM[2])
        J("Leg1" + x, "Pelvis", m * (0.8, 0.35, 3.2))
        J("Leg2" + x, "Leg1" + x, m * (0.95, 1.05, 1.85))
        J("Foot" + x, "Leg2" + x, m * (0.9, 0.25, 0.42))

    # ---- body: a dark keel under rows of stone feathers
    c.add("Pelvis", "Joint", gem(k, [((0, 2.6, 3.25), 0.55, 0.5), ((0, 1.4, 3.5), 1.1, 1.05), ((0, 0.2, 3.95), 1.3, 1.3)], 9, 0.08))
    c.add("Chest", "Joint", gem(k, [((0, 0.6, 3.9), 1.25, 1.25), ((0, -0.6, 4.35), 1.4, 1.45), ((0, -1.5, 5.0), 0.95, 1.0)], 9, 0.08))
    c.add("Neck", "Joint", gem(k, [((0, -1.0, 4.95), 0.85, 0.9), ((0, -1.6, 5.55), 0.72, 0.75), ((0, -2.0, 6.1), 0.62, 0.62)], 8, 0.06))
    for i, (j, y, z, r) in enumerate((("Neck", -1.72, 5.75, 0.72), ("Neck", -1.50, 5.25, 0.92), ("Chest", -1.25, 4.75, 1.18), ("Chest", -0.80, 4.2, 1.36), ("Chest", -0.2, 3.7, 1.40), ("Pelvis", 0.55, 3.25, 1.26), ("Pelvis", 1.3, 3.0, 1.02))):  # the breast
        n = 5 if i < 5 else 4
        for a in np.linspace(-62, 62, n):
            q = math.radians(a + (7 if i % 2 else 0))
            d = arr((math.sin(q), -math.cos(q) * 1.0, -0.30 - 0.05 * i))
            p = arr((0, y + 0.55, z)) + d * arr((r, r, r * 0.5)) * 1.04
            f = unit(arr((d[0] * 0.25, 0.42 + 0.09 * i, -1)))
            c.add(j, "Pale" if abs(a) < 45 else "Slate", feather(k, p - f * 0.1, p + f * (1.35 if i < 5 else 1.1), d, 1.0 if i < 5 else 0.85, 0.2), until=2 if (i % 2 == 0) else 1)
    for i, (j, y, z, r) in enumerate((("Neck", -1.55, 6.3, 0.62), ("Neck", -1.05, 5.95, 0.80), ("Chest", -0.45, 5.55, 1.02), ("Chest", 0.3, 5.15, 1.18), ("Pelvis", 1.05, 4.65, 1.12), ("Pelvis", 1.8, 4.1, 0.86))):  # the back
        for a in np.linspace(-66, 66, 5):
            q = math.radians(a + (8 if i % 2 else 0))
            n_ = arr((math.sin(q), 0.25, math.cos(q)))
            p = arr((0, y, z - r)) + n_ * r * 1.02
            f = unit(arr((math.sin(q) * 0.16, 1, -0.55)))
            c.add(j, "Slate" if (i + int(a > 0)) % 2 else "Basalt", feather(k, p - f * 0.2, p + f * 1.55, n_, 1.05, 0.22), until=2 if i % 2 else 1)
    c.add("Chest", "Glow", k.stone([(x, y, z) for x, y, z in ((0, -2.42, 4.95), (0.28, -2.30, 4.5), (-0.28, -2.30, 4.5), (0, -2.15, 3.9), (0, -1.5, 4.5))], 0), part="core")
    head(c, k)

    for s, x in ((1, "_L"), (-1, "_R")):
        wing(c, k, s, x)
        m = arr((s, 1, 1))
        # legs: a skirt of feathers, then pale stone
        A, B, D = c.at("Leg1" + x), c.at("Leg2" + x), c.at("Foot" + x)
        c.add("Leg1" + x, "Joint", gem(k, [(A + (0, 0, 0.35), 0.62, 0.66), (lerp(A, B, 0.45), 0.66, 0.72), (B, 0.34, 0.36)], 7, 0.05))
        for g in (-150, -95, -40, 20, 80, 140):
            q = math.radians(g)
            d = arr((math.cos(q) * s, math.sin(q), 0))
            p = lerp(A, B, 0.12) + d * 0.55
            c.add("Leg1" + x, "Slate", feather(k, p + (0, 0, 0.45), p + d * 0.05 + (0, 0.35, -1.5), d + (0, 0, 0.3), 0.85, 0.16), until=2 if g in (-95, 20, 140) else 1)
        c.add("Leg2" + x, "Pale", gem(k, [(B, 0.27, 0.27), (lerp(B, D, 0.5), 0.24, 0.26), (D, 0.28, 0.28)], 6, 0.04))
        c.add("Foot" + x, "Pale", gem(k, [(D + (0, 0.25, 0.02), 0.28, 0.26), (D + (0, -0.2, -0.06), 0.38, 0.28)], 6, 0.04))
        for g, l in ((-122, 1.0), (-90, 1.15), (-58, 1.0), (92, 0.75)):
            q = math.radians(g)
            d = arr((math.cos(q), math.sin(q), 0))
            e = D + d * l + (0, 0, -0.18)
            c.add("Foot" + x, "Pale", gem(k, [(D + d * 0.1 + (0, 0, -0.08), 0.2, 0.19), (D + d * l * 0.55 + (0, 0, -0.06), 0.2, 0.18), (e, 0.15, 0.14)], 6, 0.03))
            c.add("Foot" + x, "Joint", k.blade([e + (0, 0, 0.03), e + d * 0.30 + (0, 0, 0.02), arr((*(e + d * 0.52)[:2], 0.02))], [0.13, 0.09, 0.01], 0.9, 4))
        # the forked tail: two long blades of stone with a sail at their border
        T = c.at("Fork" + x)
        tip = arr((s * 2.3, 11.1, 2.3))
        c.add("Fork" + x, "Slate", feather(k, T - (s * 0.1, 0.4, 0), lerp(T, tip, 0.72) + (s * 0.15, 0, 0.1), (0, 0.1, 1), 0.95, 0.2))
        c.add("Fork" + x, "Basalt", feather(k, T + (s * 0.15, 0, 0.16), lerp(T, tip, 0.45) + (s * 0.5, 0, 0.2), (0, 0.1, 1), 0.75, 0.18))
        web = Sail([([T, lerp(T, tip, 0.5) + (s * 0.3, 0, 0), tip], [("Fork" + x, 0)]), ([T, lerp(T, tip, 0.45) + (-s * 0.65, 0, -0.05), lerp(T, tip, 0.97) + (-s * 0.35, 0, 0)], [("Fork" + x, 0)])], (0, 0, 1), 0.1, 0.02, 1.0)
        c.add("Fork" + x, "Sail", web.sheet(k, 0.10, 3, 7), part="sail")
        for i, (j, y, l, w) in enumerate((("Tail1", 2.2, 2.9, 0.95), ("Tail2", 3.9, 2.6, 0.85))):
            z = 3.45 - 0.2 * i
            c.add(j, ("Slate", "Basalt")[i], feather(k, (s * 0.42, y, z), (s * (0.95 + 0.25 * i), y + l, z - 0.35), (s * 0.35, 0.1, 1), w, 0.2))
    c.add("Tail1", "Joint", gem(k, [((0, 1.9, 3.3), 0.55, 0.48), ((0, 4.1, 3.0), 0.36, 0.3)], 7, 0.05))
    c.add("Tail2", "Joint", gem(k, [((0, 3.9, 3.0), 0.38, 0.32), ((0, 5.9, 2.82), 0.3, 0.2)], 7, 0.05))
    for j, y, l in (("Tail1", 2.0, 2.8), ("Tail2", 3.7, 2.7)):
        c.add(j, "Slate", feather(k, (0, y, 3.72 - 0.12 * y), (0, y + l, 3.25 - 0.12 * y), (0, 0.1, 1), 0.95, 0.24))

    # ---- the spire, and broken columns around it
    for i, (x, y, r, h) in enumerate(((0, 0.3, 1.9, TOP), (-2.6, 1.2, 1.7, 7.1), (2.5, 1.5, 1.6, 6.2), (0.4, 3.1, 1.8, 7.6), (-1.3, -2.3, 1.5, 5.2), (1.9, -1.9, 1.4, 3.9), (-4.2, -1.0, 1.5, 3.6), (4.2, -0.6, 1.3, 2.7), (-3.4, 4.0, 1.6, 4.4), (3.5, 4.4, 1.5, 3.4), (-3.2, -3.9, 1.2, 1.7), (0.6, -4.2, 1.3, 2.2), (5.4, 2.4, 1.2, 1.5), (-5.9, 1.9, 1.3, 2.0))):
        c.add("Root", "Basalt", column(k, x, y, r, h, turn=i * 17, flat=i == 0, tilt=0.16, width=0.10), dormant=True, part="spire", until=2 if i < 9 else 1)
    f = lambda u, v: arr((u, -1.20 - 0.25 * (TOP - v) * 0.12 - abs(u) * 0.02, v))
    c.add("Root", "Glow", bolt(k, f, [(0.3, 8.7), (-0.4, 7.2), (0.2, 5.8), (-0.2, 4.7)], 0.07, 0.25, 3), dormant=True, part="seam", until=1)

    c.socket("Head", "Head", (0, -2.9, 6.2))
    c.socket("CoreExpose", "Chest", (0, -2.5, 4.6))
    c.socket("SpawnDust", "Root", (0, 0, TOP))
    c.socket("Wind", "Root", (0, -2, TOP + 4))
    c.socket("TailEnd", "Tail2", (0, 10.5, 2.4), (0, 1, 0))
    c.socket("Recovery", "Root", (0, -6, 0))
    for s, x in ((1, "_L"), (-1, "_R")):
        m = arr((s, 1, 1))
        c.socket("WingTip" + x, "Hand" + x, m * arr(FINGERS[0][-1]), (s, 0, 0))
        c.socket("Foot" + x, "Foot" + x, c.at("Foot" + x) * arr((1, 1, 0)))
        c.proxy("Arm" + x, "Arm" + x, m * (ARM[0] + ARM[1]) / 2, (1.4, 3.4, 1.0), basis(m * (ARM[1] - ARM[0]), FRONT))
        c.proxy("Hand" + x, "Hand" + x, m * arr((9.6, 0.3, 5.6)), (6.2, 3.4, 3.6))
    c.proxy("Body", "Chest", (0, 0, 4.2), (2.8, 4.2, 2.8))
    c.proxy("Head", "Head", (0, -2.5, 6.3), (1.6, 2.6, 1.7))
    c.proxy("Tail", "Tail2", (0, 6.8, 2.8), (3.0, 7.5, 1.0))


def head(c, k):
    o = arr((0, -2.0, 6.25))
    st = lambda pts, w=0.05: k.stone([o + arr(p) for p in pts], w)
    c.add("Head", "Slate", st([(-0.5, 0.6, -0.1), (0.5, 0.6, -0.1), (-0.62, -0.1, -0.15), (0.62, -0.1, -0.15), (-0.5, 0.3, 0.55), (0.5, 0.3, 0.55), (-0.34, -0.75, 0.3), (0.34, -0.75, 0.3), (-0.3, -0.9, -0.2), (0.3, -0.9, -0.2), (0, -0.1, 0.72)]))
    c.add("Head", "Joint", st([(-0.3, -0.72, 0.28), (0.3, -0.72, 0.28), (-0.27, -0.8, -0.16), (0.27, -0.8, -0.16), (0, -1.35, 0.26), (0, -1.72, -0.02), (0, -1.86, -0.42), (-0.1, -1.5, -0.14), (0.1, -1.5, -0.14)], 0.03))
    c.add("Jaw", "Joint", st([(-0.24, -0.55, -0.2), (0.24, -0.55, -0.2), (-0.2, -0.6, -0.42), (0.2, -0.6, -0.42), (0, -1.45, -0.26), (0, -1.3, -0.38)], 0.02))
    for s in (1, -1):
        m = arr((s, 1, 1))
        sd = lambda pts, w=0.03: st([arr(p) * m for p in pts], w)
        c.add("Head", "Basalt", sd([(0.18, -0.95, 0.42), (0.42, -0.85, 0.22), (0.72, 0.0, 0.34), (0.66, 0.3, 0.62), (0.3, -0.2, 0.66), (0.86, 0.75, 0.66)]))
        c.add("Head", "Glow", sd([(0.36, -0.78, 0.16), (0.60, -0.28, 0.30), (0.66, -0.18, 0.10), (0.44, -0.66, -0.02), (0.5, -0.45, 0.2)], 0), part="eye")
        for p, d, l, w in (((0.56, 0.2, 0.05), (0.42, 1, 0.0), 1.15, 0.5), ((0.5, 0.15, -0.3), (0.36, 1, -0.45), 1.1, 0.5), ((0.3, 0.3, 0.55), (0.22, 1, 0.42), 1.25, 0.5)):
            c.add("Head", "Slate", feather(k, o + arr(p) * m, o + (arr(p) + unit(d) * l) * m, (s, 0, 0.5), w, 0.12))
        for p, d, l, w in (((0.16, -0.5, 0.62), (0.12, 0.9, 0.85), 1.25, 0.36), ((0.26, 0.0, 0.62), (0.24, 1, 0.7), 1.3, 0.34)):  # the crest, pale as lightning
            c.add("Head", "Sail", feather(k, o + arr(p) * m, o + (arr(p) + unit(d) * l) * m, (s, 0, 0.2), w, 0.10).paint("#6FDDE4"))
    c.add("Head", "Sail", feather(k, o + (0, -0.75, 0.5), o + (0, 0.35, 1.45), (1, 0, 0), 0.4, 0.14).paint("#8AF0F0"), feather(k, o + (0, -0.2, 0.68), o + (0, 1.15, 1.5), (1, 0, 0), 0.38, 0.12).paint("#6FDDE4"))


def wing(c, k, s, x):
    m = arr((s, 1, 1))
    a, b, d = (p * m for p in ARM)
    face = FRONT * m
    for j, p0, p1, r0, r1 in (("Arm", a, b, 0.62, 0.48), ("Fore", b, d, 0.48, 0.36)):
        c.add(j + x, "Joint", gem(k, [(p0, r0, r0), (lerp(p0, p1, 0.5), r0 * 0.92, r0 * 0.92), (p1, r1, r1)], 7, 0.05))
        u = unit(p1 - p0)
        c.add(j + x, "Slate", slate(k, p0 + face * 0.28 + u * 0.1, p1 + face * 0.24, face, r0 * 3.0, r1 * 3.0, 0.5, 0, 0.25, 0.06))
    # the wrist: a block of basalt with a rune of light
    u = unit(d - b)
    c.add("Wrist" + x, "Pale", slate(k, d - u * 1.0 + face * 0.30, d + u * 0.95 + face * 0.30, face, 1.7, 1.15, 0.85, 0, 0.55, 0.08))
    n = basis(u, face)
    e = [d + face * 0.86 + n @ arr(p) for p in ((-0.36, -0.1, 0), (0, 0.55, 0), (0.34, 0.12, 0), (0, -0.55, 0))]
    c.add("Wrist" + x, "Glow", k.stone([p + face * q for p in e for q in (-0.35, 0.06)], 0), part="seam")
    c.add("Wrist" + x, "Basalt", spike(k, d - n[:, 0] * s * 0.3 + face * 0.1, unit(-n[:, 0] * s + u * 0.5), 1.3, 0.34, face, 0.03))
    # feathers: long ones from the hand, shorter ones along the arm, covers over their roots. They end before the sail does
    lines = [curve([ARM[2]] + [arr(p) for p in f], 6) * m for f in FINGERS]
    ends = [l[-1] for l in lines]
    fans = [("Hand", 0.0), ("Hand", 0.33), ("Hand", 0.66), ("Fan1", 1.0), ("Fan1", 1.36), ("Fan1", 1.7), ("Fan2", 2.0), ("Fan2", 2.3)]
    for i, (j, q) in enumerate(fans):
        f = min(int(q), 1)
        end = lerp(ends[f], ends[f + 1], q - f)
        mid = lerp(lines[f][len(lines[f]) // 2], lines[f + 1][len(lines[f + 1]) // 2], q - f)
        root = d + unit(mid - d) * 0.35 + face * (0.10 + 0.03 * i)
        if i == 0:  # the first finger is a row of stones
            p = lines[0]
            for g in range(3):
                i0, i1 = (len(p) - 1) * g // 3, (len(p) - 1) * (g + 1) // 3
                c.add("Hand" + x, "Basalt" if g % 2 else "Slate", slate(k, p[i0], p[i1], face, 0.92 - 0.2 * g, 0.72 - 0.2 * g, 0.36 - 0.07 * g, 0, 0.5, 0.03))
            continue
        far = lerp(d, lerp(mid, end, 0.18), 0.92)
        c.add(j + x, "Slate" if i % 2 else "Basalt", feather(k, root, far, face, 1.25, 0.2))
        c.add(j + x, "Slate", feather(k, root + face * 0.16, lerp(root, far, 0.56) + face * 0.14, face, 1.15, 0.2), until=1)
    drop = unit(arr((s * 0.10, 0.72, -0.70)))
    for i in range(8):
        t = (i + 0.3) / 8
        j, p = ("Fore", lerp(d, b, t * 2)) if t < 0.5 else ("Arm", lerp(b, a, t * 2 - 1))
        l = lerp(3.3, 2.5, t)
        c.add(j + x, "Basalt" if i % 2 else "Slate", feather(k, p + face * 0.05, p + drop * l + (s * 0.3 * (1 - t), 0, 0), face, 1.15, 0.2), until=2 if i % 2 == 0 else 1)
        c.add(j + x, "Slate" if i % 2 else "Basalt", feather(k, p + face * 0.28, p + drop * l * 0.58 + face * 0.2, face, 1.1, 0.2), until=1)
        if i < 7:
            c.add(j + x, "Slate", feather(k, p + face * 0.44 - drop * 0.3, p + drop * l * 0.28 + face * 0.36, face, 1.0, 0.18), until=0)
    bones = [[(n_ + x, 0)] for n_ in NAMES]
    web = Sail([([ARM[2] * m] + [arr(p) * m for p in f], j) for f, j in zip(FINGERS, bones)] + [([d, b, a], [("Fore" + x, 0), ("Arm" + x, float(np.linalg.norm(d - b)))])], arr((0, -0.72, -0.69)), 0.2, 0.05, 1.0)
    c.add("Wrist" + x, "Sail", web.sheet(k, 0.10, 6, 9), part="sail")
    for path, r in (([(0.5, 0.45), (0.45, 0.72), (0.6, 0.96)], 0.07), ([(1.45, 0.45), (1.55, 0.75), (1.45, 0.96)], 0.06), ([(2.35, 0.5), (2.5, 0.78), (2.4, 0.95)], 0.055)):
        c.add("Wrist" + x, "Glow", web.bolt(k, path, r, 0.03, 3), part="vein", until=1)


VIEWS = {"hero": ((-11, -21, 5), (0, 0, 4.6), 40, None), "site": ((3, -30, 5), (0, 0, 9.5), 24, None), "close": ((-7, -14, TOP + 3.5), (0, -0.8, TOP + 4.4), 36, None), "turn": ((-16, -18, TOP + 3), (0, 0, TOP + 4), 34, None)}
AVATAR = (6.5, -9, 0)
STANCE = {"L": ((0.02, 0.05, TOP), (0, 0, 0)), "R": ((-0.02, 0.05, TOP), (0, 0, 0))}
READY = merge({"Pelvis": (-20, 0, 0, 0, 0.1, TOP - 0.05), "Chest": (-8, 0, 0), "Neck": (8, 0, 0), "Head": (26, 0, 0), "Tail1": (34, 0, 0), "Tail2": (22, 0, 0)}, both("Arm", (12, -6, -4)), both("Fore", (0, -4, -4)), both("Wrist", (0, -4, -14)), both("Fork", (6, 0, 5)))
FINS = [("Arm", 1.0, 0.0), ("Fore", 0.5, 0.06), ("Wrist", 0.7, 0.13), ("Hand", 0.5, 0.2), ("Fan1", 0.3, 0.2)]


def folded(rig):
    """It sits upright, the wings shut along its flanks."""
    base = {"Pelvis": (-34, 0, 0, 0, 0.1, TOP - 0.25), "Chest": (-8, 0, 0), "Neck": (18, 0, 0), "Head": (30, 0, 14), "Tail1": (44, 0, 0), "Tail2": (20, 0, 0), **both("Fork", (0, 0, -9))}
    world = {}
    for s, x in ((1, "_L"), (-1, "_R")):
        m = arr((s, 1, 1))
        a, b, d = (p * m for p in ARM)
        rest, out = FRONT * m, arr((1.0, -0.20, 0.12)) * m
        world["Arm" + x] = turned(b - a, rest, arr((0.12, 0.62, -0.78)) * m, out)
        world["Fore" + x] = turned(d - b, rest, arr((0.10, -0.42, 0.90)) * m, out)
        world["Wrist" + x] = turned(d - b, rest, arr((0.06, -0.15, 0.98)) * m, out)
        for n, f, tilt in zip(NAMES, FINGERS, (0.30, 0.37, 0.44)):
            world[n + x] = turned(arr(f[-1]) * m - d, rest, arr((-0.06, tilt, -0.92)) * m, out)
    return heading(rig, base, world)


def clips(rig):
    sleep = folded(rig)
    f = Flyer(rig, 7, READY, sleep, FINS, beat=20, stance=STANCE, den=STANCE, spine=("Pelvis", "Chest", "Neck", "Head"), tail=TAIL, jaw="Jaw", dim=0.06, lag=(44, 8, 0.8), channels=("eye", "core", "seam", "vein"))
    f.level.update(vein=0.85)
    f.night.update(vein=0.0)
    f.dormant(6, 0.3, 0.10)
    wing_ = ["Arm", "Fore", "Wrist", "Hand", "Fan1", "Fan2"]

    T = 5.0
    c = f.asleep("Reveal", T)
    wide = merge(both("Arm", (4, -18, 6)), both("Fore", (0, -10, 2)), both("Wrist", (0, -8, -12)), both("Hand", (0, 0, 0)), both("Fan1", (0, 0, 0)), both("Fan2", (0, 0, 0)))
    for x, t0 in (("_L", 0.55), ("_R", 1.45)):
        for i, n in enumerate(wing_):
            s = t0 + (0.0, 0.10, 0.20, 0.24, 0.30, 0.36)[i]
            c.key(s, n + x, r=sleep.get(n + x, (0, 0, 0))[:3]).key(s + 0.62, n + x, r=wide[n + x][:3], ease="over")
            c.key(2.25, n + x, r=wide[n + x][:3]).key(4.62, n + x, r=wide[n + x][:3]).key(4.95, n + x, r=READY.get(n + x, (0, 0, 0))[:3], ease="sine")
    # the other half of the body answers each wing
    k = lambda t, n, v, e="io": c.key(t, n, r=v[:3], p=v[3:6] if len(v) > 3 else None, ease=e)
    k(0.5, "Pelvis", sleep["Pelvis"])
    k(1.1, "Pelvis", (-30, 8, -6, 0, 0.1, TOP - 0.15), "out")
    k(1.45, "Pelvis", (-30, 6, -5, 0, 0.1, TOP - 0.15))
    k(2.0, "Pelvis", (-24, 0, 0, 0, 0.1, TOP - 0.1), "out")
    k(2.28, "Pelvis", (-6, 0, 0, 0, -0.1, TOP - 0.95), "io")
    k(2.55, "Pelvis", (4, 0, 0, 0, 0, TOP + 1.2), "out")
    k(4.05, "Pelvis", (-4, 0, 0, 0, 0, TOP + 1.6), "sine")
    k(4.45, "Pelvis", (-34, 0, 0, 0, 0.1, TOP + 0.5), "sine")
    k(4.95, "Pelvis", READY["Pelvis"], "sine")
    k(0.4, "Head", sleep["Head"])
    k(0.75, "Head", (26, 0, 22), "out")
    k(1.45, "Head", (22, 0, 18))
    k(1.95, "Head", (26, 0, -14), "io")
    k(2.3, "Head", (14, 0, 0))
    k(4.3, "Head", (10, 0, 8))
    k(4.95, "Head", READY["Head"], "io")
    for n in ("Chest", "Neck", "Tail1", "Tail2"):
        air = {"Chest": (0, 0, 0), "Neck": (4, 0, 0), "Tail1": (6, 0, 0), "Tail2": (2, 0, 0)}[n]
        k(2.0, n, sleep[n])
        k(2.55, n, air)
        k(4.1, n, air)
        k(4.9, n, READY[n])
    for x, m in (("_L", 1), ("_R", -1)):
        k(2.0, "Fork" + x, sleep["Fork" + x])
        k(2.7, "Fork" + x, (0, 0, m * 14))
        k(4.9, "Fork" + x, READY["Fork" + x])
        for n, v in (("Leg1", (62, 0, 0)), ("Leg2", (-70, 0, 0)), ("Foot", (40, 0, 0))):
            k(2.4, n + x, (0, 0, 0))
            k(2.8, n + x, v)
            k(4.0, n + x, v)
            k(4.35, n + x, (0, 0, 0))
        c.foot(2.35, x[1], w=1).foot(2.5, x[1], w=0).foot(4.2, x[1], w=0).foot(4.42, x[1], w=1, ease="in")

    def ride(t):  # once around the rock: out to who watches, away, and home from behind
        u = smoothstep(0, 1, min(1.0, max(0.0, (t - 2.3) / 2.1)))
        u = lerp((t - 2.3) / 2.1, u, 0.45) if 2.3 < t < 4.4 else float(t >= 4.4)
        a = 2 * math.pi * u
        b = math.sin(math.pi * u)
        beat = math.sin(2 * math.pi * (t - 2.25) / 0.62) * float(smoothstep(2.25, 2.4, t) * smoothstep(3.2, 2.9, t))
        o = {"Pelvis": (0, -36 * b ** 0.7, math.degrees(a), 7.5 * (1 - math.cos(a)), -8.5 * math.sin(a), 1.6 * b), "Tail1": (0, 0, -10 * b)}
        return merge(o, both("Arm", (0, -20 * beat, 0)), both("Wrist", (0, -12 * beat, 0)), both("Hand", (0, -8 * beat, 0)))

    c.add(ride)
    for ch, keys in {"eye": ((0.55, 0), (0.75, 1.5), (T, 1)), "seam": ((0.5, 0.06), (1.2, 0.8), (1.45, 0.4), (2.1, 1.3), (T, 0.85)), "vein": ((0.9, 0), (1.5, 0.6), (2.3, 1.2), (T, 0.85)), "core": ((1.6, 0), (2.4, 1.3), (T, 1.0))}.items():
        for t, v in keys:
            c.light(t, ch, v)
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (0.75, "EYE_REVEAL"), (0.6, "PART_RELEASE"), (2.4, "TAKE_OFF"), (4.42, "ASSEMBLED"), (4.9, "AWAKE_READY")):
        c.mark(t, m)
    f.out.append(c)

    fan = lambda u, a: merge(both("Hand", (1.2 * a * math.sin(u), a * math.sin(u), 0)), both("Fan1", (a * math.sin(u - 0.5), 0, 0)), both("Fan2", (0.8 * a * math.sin(u - 0.9), 0, 0)))
    f.hover(6, 1, 0.0, 0.6, 0.008, extra=lambda t: merge(f.flap(t / 6, 0.14), fan(2 * math.pi * t / 2, 1.8), {"Neck": (1.5 * math.sin(2 * math.pi * t / 3), 0, 2 * math.sin(2 * math.pi * t / 6)), "Head": (-1.5 * math.sin(2 * math.pi * t / 3), 3 * math.sin(2 * math.pi * t / 6 + 1), 4 * math.sin(2 * math.pi * t / 6))}))
    f.look(5, (0, 6, 18, 30))
    global STEP
    tuck = merge(both("Leg1", (62, 0, 0)), both("Leg2", (-70, 0, 0)), both("Foot", (40, 0, 0)))
    level = merge({"Pelvis": (2, 0, 0, 0, 0, TOP + 2), "Chest": (0, 0, 0), "Neck": (2, 0, 0), "Head": (6, 0, 0), "Tail1": (4, 0, 0), "Tail2": (0, 0, 0)}, tuck, both("Arm", (-20, 0, 0)))
    STEP = f.glide(2.8, 62, 2, 0.0, 3, 0.08, lean=level)
    w = 2 * math.pi / 2.8
    f.out[-1].extra[:] = [lambda t: merge({j: v for j, v in f.flap(2 * t / 2.8, 1.25).items()}, fan(2 * w * t, 3), {"Pelvis": (3 * math.sin(2 * w * t - 0.9), -16 * math.sin(w * t), 6 * math.sin(w * t - 0.5), 1.2 * math.sin(w * t), 0, 0.5 * math.sin(2 * w * t - 1.3)), "Tail1": (4 * math.sin(2 * w * t - 1.6), 8 * math.sin(w * t - 0.8), 0), "Tail2": (5 * math.sin(2 * w * t - 2.2), 0, 0)})]
    # the blow: wings high and back, then both beat the air at who stands below
    f.strike({"Pelvis": (-44, 0, 0, 0, 0.5, TOP + 0.35), "Neck": (16, 0, 0), "Head": (36, 0, 0), "Jaw": (14, 0, 0), **both("Arm", (6, -36, 26)), **both("Fore", (0, -12, 8)), **both("Wrist", (0, -16, 6))},
             {"Pelvis": (6, 0, 0, 0, -0.9, TOP - 0.55), "Neck": (-10, 0, 0), "Head": (6, 0, 0), "Jaw": (26, 0, 0), **both("Arm", (22, 22, -42)), **both("Fore", (0, 12, -14)), **both("Wrist", (0, 14, -20)), "Tail1": (14, 0, 0)}, t=(0.8, 0.28, 1.0), hold=0.4)
    f.stagger({"Pelvis": (-36, 16, 10, 0.3, 0.5, TOP - 0.2), "Head": (4, 10, 22), "Arm_L": (10, -34, 20), "Arm_R": (16, 18, 16)}, 1.3)
    f.core({"Pelvis": (-46, 0, 0, 0, 0.35, TOP + 0.1), "Chest": (-14, 0, 0), "Head": (34, 0, 0), **both("Arm", (8, -20, 22))}, 0.9)
    return f.out


STEP = dict(stride=62, seconds=2.8)
RESET_SECONDS = 3.6
LOOK = {"Chest": (0.15, 8, 4), "Neck": (0.5, 30, 12), "Head": (1.0, 50, 26)}
MAPPING = {"WINGED_STONE": ["Pelvis", "Chest", "Neck", "Head", "Jaw"], "STONE_WINGS": [n + x for n in ("Arm", "Fore", "Wrist", "Hand", "Fan1", "Fan2") for x in ("_L", "_R")], "SPLINTERS_BEHIND": ["Tail1", "Tail2", "Fork_L", "Fork_R"], "HOOKS_ON_THE_SPIRE": ["Leg1_L", "Leg2_L", "Foot_L", "Leg1_R", "Leg2_R", "Foot_R"], "SPIRE": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#69DCE1", range=12, power=1.4)]
NOTES = {"pose": "Measured with open wings, its claws on level ground. The spire is a prop of 9 studs.", "clips": "Perch = Dormant and ReadyIdle, unfold, glide, bank and land = Reveal, glide with banks = Locomotion, return = Reset."}
FX = {"Reveal": [dict(t=0.55, kind="dust", socket="SpawnDust", size=0.9, seconds=0.5, wide=4, rate=1.2, color="#8F8CB0"), dict(t=1.1, kind="mist", socket="Wind", size=1.6, seconds=0.9, wide=16, rate=3, color="#B7B4DA"), dict(t=2.3, kind="dust", socket="SpawnDust", size=1.1, seconds=0.3, wide=5, rate=2.4, color="#A7A4CC"), dict(t=2.4, kind="spark", socket="TailEnd", size=0.9, seconds=1.8, wide=1.5, rate=0.8, color="#7BE6E6"), dict(t=4.35, kind="dust", socket="SpawnDust", size=1.0, seconds=0.3, wide=5, rate=2, color="#8F8CB0")],
      "ActionPreview": [dict(t=0.2, kind="mist", socket="Wind", size=1.8, seconds=0.35, wide=14, rate=6, color="#B7B4DA")]}
