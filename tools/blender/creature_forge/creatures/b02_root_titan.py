"""GT_B02_ROOT_TITAN: roots that learned to stand. It hides behind a tree and looks at who comes; then the trees of the
clearing turn out to be its arm, its legs and its crown."""
import math

import numpy as np

from ..beast import Beast
from ..flora import beard, bundle, claw, fern, foliage, pad, scatter, shelf
from ..forge import Chunk, Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, aim, both, m_euler, merge

SEED = 202
REACH = 9.0
LEGS = {
    "A_L": dict(hip="UArm_L", knee="FArm_L", ankle="Hand_L", pole=(0.9, 0.6, 0.25)), "A_R": dict(hip="UArm_R", knee="FArm_R", ankle="Hand_R", pole=(-0.9, 0.6, 0.25)),
    "L_L": dict(hip="Thigh_L", knee="Shin_L", ankle="Foot_L", pole=(0.6, -1, 0)), "L_R": dict(hip="Thigh_R", knee="Shin_R", ankle="Foot_R", pole=(-0.6, -1, 0)),
}
TREE = arr((-40, -80, 0))  # the trunk it hides behind: a prop of the site, never part of the body


def looks():
    def bark(p, n, c, ao, joint):
        k = smoothstep(0.35, 0.95, n[:, 2]) * smoothstep(-0.25, 0.35, noise(p, 0.055, 5, 3))
        c = lerp(c, rgb("#6E8740"), (k * 0.85)[:, None])
        return lerp(c, rgb("#8A6A48"), (smoothstep(0.1, 0.6, noise(p * arr((1, 1, 0.3)), 0.12, 9, 2)) * 0.25)[:, None])

    return [
        Look("Bark", "#5F4D3A", "#211911", "#A38E69", "bark", tile=19, ao=1.0, edge=0.45, vary=0.12, rough=0.85, paint=bark),
        Look("Shade", "#2C251D", "#0E0B08", "#463B2E", "bark", tile=18, ao=0.8, edge=0.2, vary=0.1, rough=0.95),
        Look("Moss", "#617F38", "#22331A", "#A3BF5C", "moss", tile=11, ao=0.9, edge=0.35, vary=0.14, rough=0.95),
        Look("Leaf", "#54804A", "#1F3D22", "#A9C47C", None, ao=0.75, edge=0.0, vary=0.12, rough=0.8),
        Look("Fungus", "#C8743C", "#5A2C18", "#F2C48E", None, ao=0.8, edge=0.4, vary=0.15, rough=0.8),
        Look("Stone", "#85857E", "#33352F", "#BDBDB2", "deepstone", tile=24, ao=1.0, edge=0.5, vary=0.08, rough=0.85, paint=bark),
        Look("Glow", "#F0A93C", "#F0A93C", "#F0A93C", None, ao=0, edge=0, vary=0, glow=2.2),
    ]


def tree(c, k, at, path, radii, crown, roots=7, strands=9, part="grove", canopy=1.0):
    """A tree of the grove: twisted trunk, roots that run out, clouds of leaves. It stands there before and after."""
    at = arr(at)
    made, inner = bundle(k, [at + p for p in path], radii, strands, 0.44, 110, 8, 14, 0.14, 0.78, 0.66)
    c.add("Root", "Bark", *made, dormant=True, part=part)
    c.add("Root", "Shade", inner, dormant=True, part=part)
    r = radii[0]
    for i in range(roots):
        a = 2 * math.pi * (i + k.u(-0.2, 0.2)) / roots
        d = arr((math.cos(a), math.sin(a), 0))
        s = arr((-d[1], d[0], 0)) * k.u(-0.5, 0.5)
        c.add("Root", "Bark", claw(k, [at + d * r * 0.6 + (0, 0, r * 0.9), at + d * r * 1.1 + (0, 0, r * 0.38), at + (d + s * 0.5) * r * 1.65 + (0, 0, r * 0.12), at + (d + s) * r * 2.3 + (0, 0, -r * 0.1)], [r * 0.34, r * 0.3, r * 0.2, r * 0.06], 7, seed=i), dormant=True, part=part, until=1)
    for p, q, n in crown:
        leaves, heart = foliage(k, at + p, q, int(n * canopy), 8.5)
        c.add("Root", "Leaf", leaves, dormant=True, part=part)
        c.add("Root", "Moss", heart, dormant=True, part=part, col=rgb("#3E5F30"))


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 6, 80))
    c.joint("Torso", "Pelvis", (0, 4, 92))
    c.joint("Chest", "Torso", (0, 1, 108))
    c.joint("Head", "Chest", (0, -7, 117))
    c.joint("Crown", "Chest", (0, 2, 130))
    tips = {"Crown1": (-9, -1, 139), "Crown2": (9, 1, 139), "Crown3": (0, -4, 142), "Crown4": (1, 8, 139)}
    for n, p in tips.items():
        c.joint(n, "Crown", p)
    ends = {"F1": (-1.05, -0.9), "F2": (0.0, -1.35), "F3": (1.05, -0.9), "F4": (0.35, 1.2)}
    for s, x in ((1, "_L"), (-1, "_R")):
        c.joint("Shoulder" + x, "Chest", (s * 14, 2, 117))
        c.joint("UArm" + x, "Shoulder" + x, (s * 32, 1, 116))
        c.joint("FArm" + x, "UArm" + x, (s * 45, 4, 78))
        c.joint("Hand" + x, "FArm" + x, (s * 46, -9, 27))
        for f, (a, b) in ends.items():
            c.joint(f + x, "Hand" + x, (s * (46 + a * 5), -9 + b * 5, 23))
        c.joint("Thigh" + x, "Pelvis", (s * 12, 6, 78))
        c.joint("Shin" + x, "Thigh" + x, (s * 20, -3, 47))
        c.joint("Foot" + x, "Shin" + x, (s * 20, 7, 19))

    def strands(joint, *a, until=2, **kw):
        made, inner = bundle(k, *a, **kw)
        c.add(joint, "Bark", *made, until=until)
        c.add(joint, "Shade", inner, until=until)

    def moss(joint, *spots, size=6, until=1):
        for i, (p, n) in enumerate(spots):
            f = basis(unit(np.cross(arr(n), (0.3, 0.9, 0.2))), n)
            for q in range(3 if k.lod == 0 else 1):
                a, z = q * 2.1 + i, size * k.u(0.6, 1.0) * (1.25 if q == 0 else 0.7)
                at = arr(p) + (f[:, 0] * math.cos(a) + f[:, 1] * math.sin(a)) * (0 if q == 0 else size * 0.95) - unit(n) * (z * 0.16 + (0 if q == 0 else size * 0.24))
                c.add(joint, "Moss", pad(k, at, n, z, 0.3, i * 3 + q), until=until)

    # ---- torso: a cage of roots with air between them
    strands("Pelvis", [(0, 7, 70), (0, 6, 79), (0, 5, 90)], [8, 12, 10.5], strands=8, thick=0.40, twist=70, steps=6, out=0.74)
    for s in (1, -1):
        strands("Pelvis", [(s * 2, 6, 86), (s * 9, 7, 83), (s * 13, 6, 74)], [6, 8.5, 7], strands=5, thick=0.46, twist=80, steps=6, core=0.7)
    made, inner = bundle(k, [(0, 5, 84), (0, 4, 96), (0, 2, 108), (0, 2, 122), (0, 2, 131)], [9, 13, 16, 13, 8], strands=11, thick=0.30, twist=120, steps=12, out=0.88, core=0.42)
    c.add("Torso", "Bark", *made[:5])
    c.add("Chest", "Bark", *made[5:])
    c.add("Torso", "Shade", inner)
    for s, x in ((1, "_L"), (-1, "_R")):
        for i in range(5):  # roots that carry the shoulders: from the loins up and out
            j = i - 2
            a = [(s * k.u(1, 5), 3 + j * 3, 84 + k.u(-3, 3)), (s * 11, 2 + j * 4.2, 98 + k.u(-2, 3)), (s * 19, 1 + j * 4, 110 + k.u(-2, 4)), (s * 31, 1 + j * 2.4, 117 + k.u(-3, 4))]
            c.add("Chest", "Bark", k.tube(a, [3.4, 4.6, 4.8, 3.6], 8, knobs=0.16, seed=i + 20 * s))
        strands("Shoulder" + x, [(s * 6, 3, 120), (s * 18, 3, 121), (s * 31, 1, 117)], [8, 9.5, 9], strands=6, thick=0.46, twist=90 * s, steps=8)
    # ---- the head: a hood of bark like a bud, hollow, with eyes under the brow and seeds in the dark
    o = arr((0, -11, 117))
    hood = k.lathe([(0.5, -17), (6.5, -11), (9.8, -2), (9.4, 6), (6.8, 14), (3.2, 21), (0.4, 27)], 20, arc=(-48, 228), angle=60, squash=(1.05, 1.0)).roughen(0.9, 0.16, 3)
    inside = k.lathe([(0.4, -15), (5.6, -10), (8.6, -2), (8.2, 6), (5.8, 13), (2.2, 19), (0.2, 22)], 16, arc=(-48, 228), angle=60)
    inside.f = [tuple(reversed(f)) for f in inside.f]
    inside.uv = None
    c.add("Head", "Bark", hood.move(o))
    c.add("Head", "Shade", inside.move(o + (0, 0.4, 0)))
    for s in (1, -1):
        for i, (w, d, r) in enumerate(((1.0, 0, 2.3), (1.22, 2.6, 2.0), (1.1, 5.6, 1.9))):  # lips of the hood
            a = [o + (s * 0.5, -3.5 + d, -17 - i), o + (s * 6.6 * w, -7.4 + d, -9), o + (s * 7.4 * w, -7.6 + d, 1), o + (s * 4.9 * w, -7.2 + d, 11), o + (s * 1.5, -4.5 + d, 21), o + (s * -1.0, -3.0 + d, 29 - 2 * i)]
            c.add("Head", "Bark", k.tube(a, [r * 0.8, r, r, r * 0.9, r * 0.7, r * 0.15], 8, knobs=0.14, seed=i))
        brow = k.plate(12.5, lambda t: 2.5 * math.sin(math.pi * min(1, 0.2 + 0.8 * t)) + 0.1, 1.1, 1.2, bend=26 * 1, rows=8, edge=0.3)
        c.add("Head", "Bark", brow.turn(basis((s * 0.74, 0.1, 0.62), (0, -1, 0.25))).move(o + (s * 0.3, -9.0, 4.6)))
        cheek = k.plate(11, lambda t: 1.9 * math.sin(math.pi * min(1, 0.2 + 0.8 * t)) + 0.1, 0.9, 1.0, bend=14, rows=7, edge=0.25)
        c.add("Head", "Bark", cheek.turn(basis((s * 0.36, 0.25, -0.9), (s * 0.4, -1, -0.1))).move(o + (s * 2.6, -9.0, 0.4)))
        c.add("Head", "Glow", k.stone([o + (s * a, b, z) for a, b, z in ((1.0, -10.2, 1.0), (3.6, -9.9, 4.2), (6.2, -8.6, 6.4), (5.8, -8.8, 3.2), (3.2, -9.9, 0.8), (3.8, -6.5, 3))], 0), part="eye")
        horn = curve([o + (s * 4, 2, 15), o + (s * 9, 1, 24), o + (s * 16, -2, 29), o + (s * 20, -6, 36)], 4)
        c.add("Head", "Bark", k.tube(horn, np.linspace(1.9, 0.25, len(horn)), 7, smooth=False, knobs=0.14), until=1)
        c.add("Head", "Bark", k.tube([o + (s * 11, 0, 25.5), o + (s * 13, -4, 31), o + (s * 12, -7, 36)], [0.95, 0.7, 0.12], 6), until=1)
        moss("Head", (o + (s * 7.5, 1, 9), (s, 0, 0.8)), (o + (s * 5, 3, 16), (s * 0.7, 0.2, 1)), size=3.6)
        for i in range(4):
            c.add("Head", "Moss", beard(k, o + (s * (7.0 + i * 0.9), -4 + 2.4 * i, 1 - 2 * i), k.u(7, 13), 1.3), until=1)
    for i, (x, y, z, r) in enumerate(((0, -3.4, -8.5, 2.9), (-3.0, -2.0, -5.5, 2.3), (3.0, -2.0, -5.2, 2.3), (0, -1.4, -2.2, 2.4), (-1.6, -4.6, -11.5, 1.6), (1.8, -4.4, -11.2, 1.7))):
        c.add("Head", "Glow", k.lathe([(0, -1.5), (0.72, -0.9), (0.95, -0.1), (0.6, 0.9), (0, 1.9)], 9).scale(r).move(o + (x, y, z)), part="core", until=2 if i < 4 else 1)
    # ---- arms: thick roots that end in three claws and a thumb
    for s, x in ((1, "_L"), (-1, "_R")):
        S, E, H = (c.at(n + x) for n in ("UArm", "FArm", "Hand"))
        strands("UArm" + x, [S + (-s * 5, 0, 5), S + (s * 3, 0, -6), lerp(S, E, 0.6) + (s * 3, 1, 0), E + (0, 0, -3)], [9, 11, 9.5, 8.5], strands=8, thick=0.44, twist=130 * s, steps=11)
        strands("FArm" + x, [E + (0, 0, 6), lerp(E, H, 0.35) + (s * 1.5, 2, 0), lerp(E, H, 0.75), H + (0, 0, -2)], [8, 11.5, 12, 9.5], strands=9, thick=0.42, twist=-120 * s, steps=12)
        c.add("Hand" + x, "Bark", k.ball((9.5, 9.5, 7.5), 14, H + (0, 0, -3)).roughen(1.4, 0.12, 4))
        for f, (a, b) in ends.items():
            d = unit((s * a, b, 0))
            p = c.at(f + x)
            l = 1.0 if f != "F4" else 0.8
            path = [p - d * 3 + (0, 0, 1), p + d * 7 * l + (0, 0, 3.5), p + d * 13 * l + (0, 0, -2), p + d * 15.5 * l + (0, 0, -12), p + d * 14 * l + (0, 0, -23.5)]
            c.add(f + x, "Bark", claw(k, path, [5.0, 5.2, 4.4, 3.2, 0.9], 9, seed=ord(f[1])))
            w = k.tube([q + arr((-d[1], d[0], 0)) * 2.2 + (0, 0, 1.4) for q in path[:4]], [2.0, 2.3, 1.8, 0.5], 7, knobs=0.15)
            c.add(f + x, "Bark", w, until=1)
        # what grows on it
        c.add("UArm" + x, "Stone", k.rock((15, 13, 16), 0.7, 18, S + (s * 9, -4, 1)))
        moss("UArm" + x, (S + (s * 6, 1, 11), (s * 0.4, 0, 1)), (S + (s * 14, 2, 6), (s, 0.2, 0.6)), (S + (s * 2, 8, 8), (0, 0.7, 0.7)), (S + (-s * 4, -7, 9), (0, -0.5, 0.8)), size=8)
        for i, (dx, dy, dz, r, n) in enumerate(((6, 3, 14, 11, 120), (16, -1, 7, 8.5, 80), (1, -9, 7, 7.5, 60))):
            lv, heart = foliage(k, S + (s * dx, dy, dz), (r, r, r * 0.72), n, 6.2)
            c.add("UArm" + x, "Leaf", lv)
            c.add("UArm" + x, "Moss", heart, col=rgb("#3E5F30"))
        for i, (dx, dy, dz, r) in enumerate(((4, -12, 2, 5.4), (8, -12.5, -2.5, 4.2), (1, -12, -3, 3.4))):
            c.add("UArm" + x, "Fungus", shelf(k, S + (s * dx, dy, dz), (s * 0.2, -1, 0), r), until=1)
        for i in range(6):
            c.add("UArm" + x, "Moss", beard(k, S + (s * k.u(-6, 14), k.u(-9, 7), -5), k.u(10, 22), 1.7), until=1)
            c.add("Shoulder" + x, "Moss", beard(k, (s * k.u(12, 27), k.u(-6, 8), 112), k.u(9, 20), 1.6), until=1)
        vine = [lerp(E, H, t) + (math.cos(a) * 11.5, math.sin(a) * 11.5, 0) for t, a in zip(np.linspace(0.0, 0.95, 15), np.linspace(0.5, 0.5 + 11 * s, 15))]
        c.add("FArm" + x, "Moss", k.tube(vine, 1.1, 6, smooth=False, knobs=0.3), until=1)
        moss("FArm" + x, (E + (s * 9, 2, 3), (s, 0, 0.7)), (lerp(E, H, 0.5) + (s * 11, -4, 0), (s, -0.4, 0.3)), (lerp(E, H, 0.3) + (0, -10, 0), (0, -1, 0.5)), size=6)
        c.add("FArm" + x, "Stone", k.rock((11, 9, 15), 0.6, 16, lerp(E, H, 0.28) + (s * 9, -5, 0)), until=1)
        for i in range(3):
            lf = fern(k, E + (s * (3 + 3 * i), -2 + 3 * i, 7), (s * (0.6 + 0.2 * i), -0.7 + 0.7 * i, 0.8), (0, 0, 1), 12, 5, 9)
            c.add("FArm" + x, "Leaf", *lf, until=1)
        # ---- legs: two stumps on boulders
        T, K, F = (c.at(n + x) for n in ("Thigh", "Shin", "Foot"))
        strands("Thigh" + x, [T + (-s * 3, 0, 4), T + (s * 3, -2, -8), K + (0, 0, 8), K + (0, 0, -3)], [9, 11, 10, 8.5], strands=7, thick=0.46, twist=110 * s, steps=9)
        strands("Shin" + x, [K + (0, -1, 6), lerp(K, F, 0.45), F + (0, 0, -6)], [9, 10.5, 12.5], strands=8, thick=0.44, twist=-100 * s, steps=9)
        c.add("Thigh" + x, "Bark", k.plate(19, 7, 2.4, 2.2, bend=30, rows=7, edge=0.5).turn(basis((s * 0.15, 0.25, 1), (s * 0.3, -1, 0.2))).move(K + (s * 1, -10, -5)))
        moss("Thigh" + x, (K + (s * 2, -11, 8), (0, -1, 0.9)), (T + (s * 9, 0, -2), (s, 0, 0.6)), (K + (s * 9, 0, 3), (s, 0, 0.5)), size=6)
        for i in range(17 if k.lod == 0 else 12):
            low = i % 3 != 2
            a = i * 2.4 + s
            r, h, z = (k.u(11, 14.5), k.u(4, 7), k.u(11, 15)) if low else (k.u(9, 11.5), k.u(15, 24), k.u(8, 12))
            c.add("Foot" + x, "Stone", k.rock((z * k.u(0.9, 1.2), z * k.u(0.85, 1.1), z), z * 0.05, 15, (F[0] + math.cos(a) * r, F[1] + math.sin(a) * r - 1, h)))
        for i in range(5):
            a = i * 1.26 + 0.5
            d = arr((math.cos(a), math.sin(a), 0))
            c.add("Foot" + x, "Bark", claw(k, [F + d * 4 + (0, 0, 2), F + d * 12 + (0, 0, -6), F + d * 17 + (0, 0, -15), F + d * 21 + (0, 0, -19)], [3.2, 3.0, 2.2, 0.5], 7, seed=i), until=1)
        moss("Foot" + x, (F + (s * 4, -14, 2), (0, -0.7, 0.8)), (F + (s * 14, 0, 0), (s, 0, 0.8)), (F + (-s * 11, -8, -3), (-s * 0.6, -0.5, 0.7)), (F + (0, 13, 3), (0, 0.8, 0.7)), size=6.5)
    # ---- crown: four boughs, none like the other
    strands("Crown", [(0, 2, 120), (0, 2, 131), (0, 2, 140)], [8, 8.5, 7], strands=6, thick=0.46, twist=80, steps=6)
    boughs = {
        "Crown1": [[(-9, -1, 138), (-20, -3, 145), (-31, -5, 147), (-41, -4, 154)], [(-24, -4, 146), (-28, -13, 152), (-31, -19, 158)], [(-19, -3, 144), (-24, 6, 153), (-27, 11, 160)]],
        "Crown2": [[(9, 1, 138), (18, 0, 147), (25, -3, 157), (37, -6, 161)], [(20, -1, 150), (23, -11, 156), (26, -17, 163)], [(17, 0, 146), (27, 8, 149), (40, 10, 149)]],
        "Crown3": [[(0, -3, 140), (-3, -9, 150), (1, -12, 158), (-4, -14, 166)], [(-2, -8, 149), (7, -12, 156), (12, -13, 164)]],
        "Crown4": [[(1, 7, 138), (3, 15, 147), (-3, 21, 155), (3, 25, 163)], [(1, 13, 145), (13, 20, 151), (20, 24, 158)], [(0, 14, 146), (-13, 21, 152), (-20, 24, 156)]],
    }
    clouds = {
        "Crown1": [((-43, -5, 156), 12, 150), ((-31, -20, 160), 9.5, 100), ((-27, 12, 162), 9, 90), ((-35, 2, 152), 8, 60)],
        "Crown2": [((38, -6, 163), 12, 150), ((26, -18, 164), 9, 90), ((42, 11, 151), 10, 110)],
        "Crown3": [((-4, -14, 166), 10.5, 120), ((13, -13, 163), 8.5, 80)],
        "Crown4": [((3, 26, 163), 11, 120), ((21, 25, 159), 9, 90), ((-21, 25, 157), 9, 90)],
    }
    for n, list_ in boughs.items():
        for i, pts in enumerate(list_):
            r = (4.6, 2.8, 2.6)[i]
            c.add(n, "Bark", k.tube(pts, np.linspace(r, r * 0.35, len(pts)), 8, knobs=0.16, seed=i), until=2 if i == 0 else 1)
        for at, r, m in clouds[n]:
            lv, heart = foliage(k, at, (r, r, r * 0.62), int(m * 1.15), 6.0)
            c.add(n, "Leaf", lv)
            c.add(n, "Moss", heart, col=rgb("#3E5F30"))
    # ---- asleep: the tree that is observed, two that frame the way in, and bushes around the stumps
    tree(c, k, TREE, [(0, 0, -4), (1, 1, 22), (3, 3, 62), (-3, 5, 112)], [22, 18, 16, 15], [((-4, 3, 117), (36, 34, 20), 330), ((20, -10, 130), (24, 22, 15), 170), ((-22, 12, 133), (24, 22, 15), 170)], 8, 10)
    for s, at, h in ((1, (80, -138, 0), 74), (-1, (-104, -140, 0), 82)):
        tree(c, k, at, [(0, 0, -3), (-s * 3, 2, h * 0.3), (-s * 7, 3, h * 0.7), (-s * 14, 2, h)], [15, 12, 10, 7], [((-s * 14, 1, h + 4), (27, 24, 15), 210), ((s * 6, 8, h + 14), (20, 18, 12), 120)], 6, 7)
    for i, (x, y, r) in enumerate(((-70, -92, 9), (-32, -116, 6), (-58, -50, 10), (38, -46, 7), (-4, 34, 9), (52, 42, 10), (-62, 12, 8), (36, -112, 7), (-62, -112, 8))):
        lv, heart = foliage(k, (x, y, r * 0.35), (r, r, r * 0.6), 46, 4.6)
        c.add("Root", "Leaf", lv, dormant=True, part="grove", until=1)
        c.add("Root", "Moss", heart, dormant=True, part="grove", col=rgb("#3E5F30"), until=1)
    c.socket("Head", "Head", o + (0, -9, 4))
    c.socket("CoreExpose", "Head", o + (0, -6, -6))
    c.socket("SeedGlow", "Head", o + (0, -9, -5))
    c.socket("DirtBurst", "Root", (0, 0, 2))
    c.socket("LeavesFall", "Crown", (0, -4, 158))
    c.socket("TreeLeaves", "Root", TREE + (4, -4, 108))
    c.socket("CrownAnchor_1", "Crown1", (-38, -4, 152))
    c.socket("CrownAnchor_2", "Crown2", (34, -5, 159))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.socket("RootHand" + x, "Hand" + x, (s * 46, -12, 1))
        c.socket("RootFoot" + x, "Foot" + x, (s * 20, 4, 1))
        c.socket("ShoulderVine" + x, "UArm" + x, (s * 44, -6, 112))
        H, F = c.at("Hand" + x), c.at("Foot" + x)
        c.proxy("UArm" + x, "UArm" + x, (s * 40, 1, 98), (22, 20, 44))
        c.proxy("FArm" + x, "FArm" + x, (s * 46, -2, 54), (24, 24, 50))
        c.proxy("Hand_Foot" + x, "Hand" + x, (s * 46, -9, 11), (36, 38, 22))
        c.proxy("Foot" + x, "Foot" + x, (s * 20, 5, 11), (34, 34, 22))
        c.proxy("Leg" + x, "Shin" + x, (s * 19, 2, 42), (24, 24, 40))
    c.proxy("Body", "Chest", (0, 2, 106), (46, 26, 46))
    c.proxy("HeadHood", "Head", o + (0, 0, 2), (20, 18, 42))
    c.proxy("CrownTop", "Crown", (0, 2, 154), (74, 46, 26))


VIEWS = {
    "come": ((16, -196, 7), (-16, -60, 48), 30, None), "peek": ((14, -166, 7), (-24, -70, 50), 32, None), "clear": ((40, -150, 7), (2, 0, 88), 22, None),
    "face": ((26, -92, 84), (0, -6, 118), 40, None),
}
AVATAR = (10, -140, 0)
READY = {"Pelvis": (0, 0, 0, 0, 0, -6), "Torso": (4, 0, 0), "Chest": (5, 0, 0), "Head": (10, 0, 0), "UArm_L": (0, 0, 0), "UArm_R": (0, 0, 0), "Crown": (-4, 0, 0)}
STANCE = {"A_L": ((1, -9, 0), (0, 0, 0)), "A_R": ((-1, -5, 0), (0, 0, 0)), "L_L": ((1, 1, 0), (0, 0, 4)), "L_R": ((-1, 4, 0), (0, 0, -4))}
# where the pieces of the body stand while they are trees of the clearing: (turn, place of the joint)
SPOT = {"UArm_R": (euler(0, 17, 30), (62, 32, 92)), "Crown": (euler(0, 0, 60), (30, 62, 8)), "Thigh_L": (euler(0), (12, 6, 64)), "Thigh_R": (euler(0), (-12, 6, 66))}
FINGERS = ("F1", "F2", "F3", "F4")


FACE = (0, -20, 121)  # between the eyes, at rest


def crouch(rig, goal, turn, head):
    """Half a body behind the tree, with the face at a place of the clearing."""
    return aim(rig, {"Pelvis": (20, turn[0], turn[1]), "Torso": (12, 4, 0), "Chest": (14, 4, 0), "Head": head}, "Head", FACE, goal)


def clips(rig):
    hidden = crouch(rig, TREE + (6, 20, 60), (6, -14), (-26, 0, 20))
    peek = crouch(rig, TREE + (25, 1, 69), (14, 4), (-34, 10, 12))
    watch = merge(peek, {"Head": (0, -8, 0)})
    out = arr((0.92, -0.39, 0))
    hand = np.stack([arr((0, 0, -1)), arr((0.39, 0.92, 0)), out], axis=1) @ euler(0, 0, 6)
    grip = (TREE + out * 31 + (0, 0, 31) - rig.rest("A_L"), m_euler(hand))
    fist = {"F1_L": (-10, 0, 0), "F2_L": (-14, 0, 0), "F3_L": (-10, 0, 0), "F4_L": (20, 0, 0)}
    den = {"A_L": grip, "A_R": ((0, 0, 0), (0, 0, 0)), "L_L": ((0, 0, 0), (0, 0, 0)), "L_R": ((0, 0, 0), (0, 0, 0))}
    b = Beast(rig, 80, READY, STANCE, merge(hidden, fist), den, spine=("Pelvis", "Torso", "Chest", "Head"), dim=0.0, channels=("eye", "core"))

    def trees(clip, share=lambda n, t: 1.0, lift=lambda n, t: (0, 0, 0)):
        for n, (m, at) in SPOT.items():
            clip.pin(n, lambda t, n=n, m=m, at=at: (m, arr(at) + lift(n, t), share(n, t)))
        clip.feet.setdefault("A_R", {"p": [], "r": [], "w": []})["w"] = [(0.0, np.array([0.0]), "io")]
        return clip

    sway = lambda t, w, a: {"Crown1": (a * math.sin(w * t), a * 0.8 * math.sin(w * t + 1), 0), "Crown2": (a * math.sin(w * t + 2), a * 0.8 * math.sin(w * t + 0.4), 0), "Crown3": (a * math.sin(w * t + 1.2), 0, 0), "Crown4": (a * math.sin(w * t + 3), a * 0.6 * math.sin(w * t), 0)}
    d = trees(b.asleep("Dormant", 8, True))
    d.add(lambda t: merge(sway(t, math.pi / 4, 1.2), {"Chest": (0.6 * math.sin(math.pi / 4 * t), 0, 0)}))
    b.out.append(d)

    # ---- 16 s. Until HOLD it only looks. What comes after waits for the step into the clearing.
    c = b.asleep("Reveal", 16)
    HOLD = 6.0
    gone = {"Thigh_L": (8.0, 9.2), "Thigh_R": (8.3, 9.5), "UArm_R": (7.6, 9.8), "Crown": (9.0, 10.9)}

    def share(n, t):
        a, e = gone[n]
        return 1 - float(smoothstep(a, e, t))

    def lift(n, t):
        a, e = gone[n]
        k = (t - a + 0.8) / (e - a + 0.8)
        up = math.sin(math.pi * min(1, max(0, k))) * (34 if n == "Crown" else 26 if n == "UArm_R" else 0)
        rise = float(smoothstep(a - 1.6, a, t)) * (12 if n.startswith("Thigh") else 6)
        tremble = 0.5 * math.sin(t * 43 + len(n)) * float(smoothstep(HOLD, HOLD + 0.5, t) * smoothstep(a + 0.3, a, t))
        return arr((tremble, 0, up + rise))

    trees(c, share, lift)
    c.light(0.9, "eye", 0).light(1.3, "eye", 1.1).light(2.2, "eye", 1.1).light(2.32, "eye", 0.0).light(2.5, "eye", 1.1)
    c.pose(1.2, merge(hidden, fist)).pose(2.9, merge(peek, fist), "sine")
    c.key(1.2, "F2_L", r=fist["F2_L"]).key(1.6, "F2_L", r=(-34, 0, 0)).key(2.1, "F2_L", r=(-9, 0, 0), ease="land").key(1.5, "F1_L", r=fist["F1_L"]).key(1.9, "F1_L", r=(-30, 0, 0)).key(2.4, "F1_L", r=(-6, 0, 0), ease="land")
    c.key(3.1, "Head", r=peek["Head"]).key(4.3, "Head", r=(-30, -18, 18), ease="sine").key(5.6, "Head", r=watch["Head"][:3], ease="sine").key(HOLD + 0.3, "Head", r=watch["Head"][:3])
    c.key(HOLD, "Pelvis", r=peek["Pelvis"][:3], p=peek["Pelvis"][3:]).key(HOLD, "Torso", r=peek["Torso"]).key(HOLD, "Chest", r=peek["Chest"])
    # it lets go of the tree, rises and walks its chest to the middle of the clearing, over its legs
    c.key(7.2, "Pelvis", r=(10, 10, 2), p=tuple(arr(peek["Pelvis"][3:]) + (3, 10, 12)), ease="heavy").key(9.2, "Pelvis", r=(-4, 6, -12), p=(-5, 5, 1.5), ease="io").key(10.0, "Pelvis", r=(4, 0, -4), p=(0, 0, -11), ease="land")
    c.key(7.2, "Torso", r=(0, 0, 0)).key(9.2, "Torso", r=(-10, 0, 0)).key(7.0, "Chest", r=(2, 0, 0)).key(9.2, "Chest", r=(-12, 0, 0)).key(10.2, "Chest", r=(14, 0, 0), ease="land")
    c.key(7.6, "Head", r=(-20, 0, 10)).key(9.0, "Head", r=(12, 0, 8)).key(10.3, "Head", r=(22, 0, 0))
    c.key(11.3, "Pelvis", r=(-5, 0, 0), p=(0, 3, 5), ease="heavy").key(11.3, "Torso", r=(-6, 0, 0), ease="heavy").key(11.4, "Chest", r=(-10, 0, 0), ease="heavy").key(11.5, "Head", r=(-14, 0, 0), ease="heavy")
    c.key(12.6, "Pelvis", r=READY["Pelvis"][:3], p=(0, 0, -11), ease="land").key(12.7, "Torso", r=(8, 0, 0), ease="land").key(12.7, "Chest", r=(9, 0, 0), ease="land")
    c.key(14.6, "Pelvis", r=READY["Pelvis"][:3], p=READY["Pelvis"][3:], ease="heavy").key(14.6, "Torso", r=READY["Torso"]).key(14.8, "Chest", r=READY["Chest"])
    c.key(12.8, "Head", r=(-8, 0, 0)).key(14.9, "Head", r=(24, 0, 0), ease="heavy").key(16, "Head", r=READY["Head"])
    c.key(10.9, "Crown", r=(0, 0, 0)).key(11.4, "Crown", r=(-10, 0, 0), ease="out").key(12.5, "Crown", r=READY["Crown"])
    for i, (n, v) in enumerate((("Crown1", (0, 26, 0)), ("Crown2", (0, -26, 0)), ("Crown3", (-24, 0, 0)), ("Crown4", (24, 0, 0)))):  # the boughs open when it stands
        c.key(0, n, r=tuple(0.5 * a for a in v)).key(10.9, n, r=v).key(12.0 + 0.15 * i, n, r=tuple(-0.25 * a for a in v), ease="heavy").key(13.4, n, r=(0, 0, 0), ease="io")
    # left hand: opens, swings wide, lands; right arm is a tree until it flies to the shoulder, then lands too
    L = STANCE["A_L"][0]
    c.foot(HOLD + 0.2, "A_L", p=grip[0], r=grip[1]).foot(7.0, "A_L", p=grip[0] + arr((20, -6, 10)), r=grip[1], ease="io").foot(8.6, "A_L", p=(4, -26, 44), r=(40, 0, 6)).foot(10.05, "A_L", p=(L[0], L[1] - 6, 0), r=(0, 0, 0), ease="in")
    for n, v in fist.items():
        c.key(HOLD + 0.1, n, r=v).key(7.0, n, r=(-26 if n[1] != "4" else 26, 0, 0), ease="out").key(9.7, n, r=(-12 if n[1] != "4" else 12, 0, 0)).key(10.1, n, r=(0, 0, 0), ease="land")
    R = STANCE["A_R"][0]
    c.feet["A_R"] = {"p": [], "r": [], "w": []}
    c.foot(0, "A_R", p=(-4, -30, 46), r=(34, 0, 0), w=0).foot(9.0, "A_R", p=(-4, -30, 46), r=(34, 0, 0), w=0).foot(10.3, "A_R", w=1).foot(11.3, "A_R", p=(-6, -34, 52), r=(44, 0, 0), ease="heavy").foot(12.55, "A_R", p=R, r=(0, 0, 0), ease="in")
    c.foot(10.9, "A_L", p=(L[0], L[1] - 6, 0), r=(0, 0, 0)).foot(11.6, "A_L", p=(6, -32, 40), r=(38, 0, 0), ease="heavy").foot(12.7, "A_L", p=L, r=(0, 0, 0), ease="in")
    for leg, t in (("L_L", 13.3), ("L_R", 13.9)):
        c.step(t, t + 0.9, leg, STANCE[leg][0], 7, STANCE[leg][1], 4)
    c.light(6.1, "eye", 1.1).light(6.5, "eye", 1.6).light(8, "eye", 1.0).light(13.2, "core", 0).light(14.6, "core", 1.5).light(16, "core", 1.0).light(16, "eye", 1.0)
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (1.0, "EYE_REVEAL"), (HOLD, "HOLD"), (7.0, "PART_RELEASE"), (10.0, "FOOT_LAND"), (10.9, "CROWN_JOINS"), (12.6, "ASSEMBLED"), (14.2, "FOOT_L_L"), (14.8, "FOOT_L_R"), (15.6, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    # ---- while it is only watching
    v = trees(Clip(rig, "Watching", 6, True, merge(watch, fist)))
    for leg, (p, r) in den.items():
        v.foot(0, leg, p=p, r=r, w=0 if leg == "A_R" else 1)
    v.light(0, "core", 0)
    for t, q in ((0, 1.1), (3.6, 1.1), (3.72, 0), (3.9, 1.1), (6, 1.1)):
        v.light(t, "eye", q)
    w6 = 2 * math.pi / 6
    v.add(lambda t: merge(sway(t, w6, 1.2), {"Crown1": (0, 13, 0), "Crown2": (0, -13, 0), "Crown3": (-12, 0, 0), "Crown4": (12, 0, 0)}, {"Pelvis": (0, 0, 1.0 * math.sin(w6 * t), 0, 0, 0.5 * math.sin(w6 * t)), "Head": (1.0 * math.sin(w6 * t - 1), 2.5 * math.sin(w6 * t), 0), "F2_L": (3 * math.sin(w6 * 2 * t), 0, 0), "F1_L": (3 * math.sin(w6 * 2 * t - 0.6), 0, 0)}))
    b.out.append(v)

    # the crown in Dormant must match the first frame of Reveal
    for q in b.out:
        if q.name == "Dormant":
            q.add(lambda t: {"Crown1": (0, 13, 0), "Crown2": (0, -13, 0), "Crown3": (-12, 0, 0), "Crown4": (12, 0, 0)})

    b.idle(8, 1.0, 0.8, extra=lambda t: sway(t, math.pi / 4, 1.6))
    b.look(7, (4, 8, 12, 24))
    global STEP
    STEP = b.walk({"A_L": 0.0, "L_R": 0.14, "A_R": 0.5, "L_L": 0.64}, 22, 3.6, 13, 0.66, 8, bob=0.7, twist=0.7, roll=1.3, pitch=0.8, drop=4, extra=lambda t: sway(t, 2 * math.pi / 3.6, 2.4))
    b.strike({"Pelvis": (-4, 0, 16, 0, 8, -6), "Torso": (-4, 0, 12), "Chest": (-8, 0, 16), "Head": (8, 0, -30), "Crown": (6, 0, 0)},
             {"Pelvis": (6, 0, -12, 0, -8, -10), "Torso": (8, 0, -12), "Chest": (10, 0, -18), "Head": (6, 0, 22), "Crown": (-8, 0, 0)},
             feet={"A_R": ((-34, 4, 46), (30, 0, 40))}, feet2={"A_R": ((46, -52, 14), (20, 0, -50))}, t=(1.7, 0.7, 2.2), hold=0.6, hop=8)
    b.stagger({"Pelvis": (-10, 6, 8, 3, 9, -5), "Torso": (-8, 4, 6), "Chest": (-12, 4, 8), "Head": (-16, 8, 10), "Crown": (12, 0, 0)}, 2.2)
    b.core({"Chest": (-14, 0, 0), "Head": (-10, 0, 0, 0, -3, 2), "Torso": (-4, 0, 0)}, 1.6)
    return b.out


STEP = dict(stride=22 / 0.66, seconds=3.6)
RESET_SECONDS = 7.0
LOOK = {"Chest": (0.2, 12, 4), "Head": (1.0, 30, 22)}
MAPPING = {"DORMANT_TREE_A": ["UArm_R", "FArm_R", "Hand_R", "F1_R", "F2_R", "F3_R", "F4_R"], "DORMANT_TREE_B": ["Thigh_L", "Shin_L", "Foot_L", "Thigh_R", "Shin_R", "Foot_R"], "DORMANT_TREE_C": ["Crown", "Crown1", "Crown2", "Crown3", "Crown4"], "WATCHER": ["Pelvis", "Torso", "Chest", "Head", "Shoulder_L", "UArm_L", "FArm_L", "Hand_L"], "OBSERVED_TREE_PROP": ["Root"]}
LAMPS = [dict(socket="SeedGlow", channel="core", color="#FFC061", range=46, power=6), dict(socket="Head", channel="eye", color="#FFC061", range=24, power=3)]
NOTES = {"site": "The observed tree and the two that frame the way are props of the site; none is ever moved or broken. The free way passes to the right of the observed tree."}
FX = {"Reveal": [dict(t=0.2, kind="leaf", socket="TreeLeaves", size=7, seconds=3.5, wide=46, rate=0.5), dict(t=7.0, kind="leaf", socket="TreeLeaves", size=7, seconds=3, wide=50, rate=1.4), dict(t=6.6, kind="dust", socket="DirtBurst", size=13, seconds=3.2, wide=86, rate=0.8),
                 dict(t=9.9, kind="dust", socket="RootHand_L", size=12, seconds=0.5, wide=24, rate=2), dict(t=12.5, kind="dust", socket="RootHand_R", size=13, seconds=0.5, wide=24, rate=2), dict(t=12.6, kind="dust", socket="RootHand_L", size=13, seconds=0.5, wide=24, rate=2), dict(t=11.6, kind="leaf", socket="LeavesFall", size=7, seconds=3.5, wide=70, rate=1.6)],
      "ActionPreview": [dict(t=0.55, kind="dust", socket="RootHand_R", size=11, seconds=0.6, wide=20, rate=1.6)]}
