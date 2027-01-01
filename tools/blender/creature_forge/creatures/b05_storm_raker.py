"""GT_B05_STORM_RAKER: four fins of basalt in the eye of the wind. Each fin is the folded arm of a wing; they turn, let
their spars go and become sails, and then the body that lay behind them rises and turns under its own wings."""
import math

import numpy as np

from ..beast import gem
from ..forge import arr, basis, curve, euler, lerp, smoothstep, unit
from ..motion import both, m_euler, merge, track
from ..storm import Sail, Trunk, bolt, column, looks as storm_looks, slate, spike, turned
from ..wings import Flyer

SEED = 505
REACH = 9.0
LEGS = {
    "F_L": dict(hip="FLeg1_L", knee="FLeg2_L", ankle="FFoot_L", pole=(0.9, -0.35, 0.5)), "F_R": dict(hip="FLeg1_R", knee="FLeg2_R", ankle="FFoot_R", pole=(-0.9, -0.35, 0.5)),
    "B_L": dict(hip="BLeg1_L", knee="BLeg2_L", ankle="BFoot_L", pole=(0.9, -0.2, 0.5)), "B_R": dict(hip="BLeg1_R", knee="BLeg2_R", ankle="BFoot_R", pole=(-0.9, -0.2, 0.5)),
}
S = Trunk([(-62, 8.5, 8.5, 54.5), (-54, 10.5, 10.5, 54), (-46, 12.5, 12.5, 54), (-36, 17, 16.5, 53), (-24, 19.5, 19, 52), (-8, 19, 18, 51), (8, 16.5, 15.5, 50), (22, 14.5, 13.5, 49), (34, 12, 11, 48.5), (48, 9, 8.4, 48), (60, 6.6, 6.2, 48.4), (72, 4.6, 4.4, 49.6), (82, 2.8, 2.8, 51)])
SPINE = [("Neck2", -56), ("Neck1", -46), ("Chest", -35), ("Torso", -11), ("Pelvis", 7), ("Tail1", 29), ("Tail2", 42), ("Tail3", 54), ("Tail4", 66)]
TAIL = ("Tail1", "Tail2", "Tail3", "Tail4")
HEAD = arr((0, -58, 55))

# ---- the wings at rest, left side. An arm of two bones, a wrist, and spars that leave it
WINGS = {
    "F": dict(arm=[(16, -30, 60), (40, -35, 84), (68, -31, 97)], owner="Chest", wide=(28, 24, 15), thick=9.0, hook=14,
              spars=[[(84, -27, 104), (101, -18, 104), (116, -5, 95), (125, 7, 82)], [(84, -10, 85), (98, 10, 70), (107, 26, 57)], [(75, -5, 77), (81, 11, 59), (83, 24, 43)], [(62, -5, 75), (58, 11, 54), (56, 24, 37)]], bend=36, r=(4.2, 3.0, 2.8, 2.7)),
    "B": dict(arm=[(13, 17, 54), (33, 19, 69), (56, 25, 77)], owner="Pelvis", wide=(20, 17.5, 11), thick=6.8, hook=9,
              spars=[[(69, 29, 81), (83, 37, 80), (95, 48, 73), (104, 59, 62)], [(68, 41, 66), (76, 54, 52), (81, 65, 40)], [(58, 42, 61), (56, 54, 46), (54, 64, 33)]], bend=29, r=(3.2, 2.4, 2.3)),
}
LIGHT = {"F_R": "fin1", "F_L": "fin2", "B_R": "fin3", "B_L": "fin4"}  # the fins wake one after the other
FRONT = arr((0, -0.94, -0.34))  # where the broad side of an arm looks at rest: to who stands below


def spar_names(w, i):
    return [f"{w}Lead", f"{w}Tip"] if i == 0 else [f"{w}Spar{i + 1}"]


def looks():
    return storm_looks(17.0, 0.035)


def owner(y):
    return ([n for n, b in SPINE if y >= b] or ["Neck2"])[-1]


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 18, 49.4))
    J("Torso", "Pelvis", (0, 3, 50.3))
    J("Chest", "Torso", (0, -14, 51.3))
    J("Neck1", "Chest", (0, -35, 53))
    J("Neck2", "Neck1", (0, -46, 54))
    J("Head", "Neck2", HEAD)
    J("Jaw", "Head", HEAD + (0, -1, -5))
    last = "Pelvis"
    for n, y in SPINE[5:]:
        last = J(n, last, (0, y, S.at(y)[2])) is not None and n
    for s, x in ((1, "_L"), (-1, "_R")):
        m = arr((s, 1, 1))
        J("Fork" + x, "Tail4", m * (1.6, 75, 50))
        for w, q in WINGS.items():
            a, b, d = (m * arr(p) for p in q["arm"])
            J(w + "Arm" + x, q["owner"], a)
            J(w + "Fore" + x, w + "Arm" + x, b)
            J(w + "Hand" + x, w + "Fore" + x, d)
            for i, line in enumerate(q["spars"]):
                J(spar_names(w, i)[0] + x, w + "Hand" + x, d)
                if i == 0:
                    J(w + "Tip" + x, w + "Lead" + x, m * point_at(q, 0, q["bend"]))
        for a, hip, knee, ankle, parent in (("F", (14, -24, 42), (31, -30, 28), (26, -26, 9.5), "Chest"), ("B", (12, 15, 41), (28, 13, 28), (23, 20, 9.5), "Pelvis")):
            J(a + "Leg1" + x, parent, m * hip)
            J(a + "Leg2" + x, a + "Leg1" + x, m * knee)
            J(a + "Foot" + x, a + "Leg2" + x, m * ankle)
            J(a + "Grip" + x, a + "Foot" + x, m * ankle + (0, -5, 0))
            J(a + "Thumb" + x, a + "Foot" + x, m * ankle + (0, 5, 0))
        for i, y in enumerate((-31, -19)):
            J(f"Vent{i + 1}" + x, "Chest", S.point(y, -90 + s * 47, 1.0))

    body(c, k)
    head(c, k, HEAD)
    for w in WINGS:
        wing(c, k, w)
    for s, x in ((1, "_L"), (-1, "_R")):
        for a, z in (("F", 1.0), ("B", 0.92)):
            leg(c, k, a, x, s, z)
        fork(c, k, s, x)
    nest(c, k)

    # ---- places
    c.socket("Head", "Head", HEAD + (0, -16, 3))
    c.socket("CoreExpose", "Chest", S.point(-25, -90, 5), (0, -0.5, -0.9))
    c.socket("VentCore", "Chest", S.point(-25, -90, 1), (0, 0, -1))
    c.socket("FlowWake", "Tail4", (0, 88, 52), (0, 1, 0))
    c.socket("Nest", "Root", (0, 34, 10))
    c.socket("Mist", "Root", (0, 26, 6))
    c.socket("Spiral", "Root", (0, 20, 44))
    c.socket("FarSky", "Root", (-150, 200, 95))
    c.socket("WingFoldClearance", "Root", (0, 30, 130))
    c.socket("Recovery", "Root", (0, -120, 0))
    n = 0
    for w in WINGS:
        for s, x in ((1, "_L"), (-1, "_R")):
            m, n = arr((s, 1, 1)), n + 1
            q = WINGS[w]
            c.socket(f"WingTip_{w}{x[1]}", f"{w}Tip{x}", m * arr(q["spars"][0][-1]), (s, 0.4, 0))
            c.socket(f"AnchorPaw_{n}", f"{w}Foot{x}", c.at(f"{w}Foot{x}") - (0, 0, 3))
            c.socket(f"SparGlow_{w}{x[1]}", f"{w}Hand{x}", m * arr(q["arm"][2]))
            c.socket(f"FinTop_{w}{x[1]}", f"{w}Hand{x}", m * arr(q["arm"][2]) + (0, 0, 4))
            a, b, d = (m * arr(p) for p in q["arm"])
            for j, p0, p1, wide in ((f"{w}Arm{x}", a, b, q["wide"][0]), (f"{w}Fore{x}", b, d, q["wide"][1])):
                c.proxy(j, j, (p0 + p1) / 2, (wide, np.linalg.norm(p1 - p0), q["thick"] * 1.3), basis(p1 - p0, FRONT))
            c.proxy(f"{w}Leg{x}", f"{w}Leg2{x}", (c.at(f"{w}Leg2{x}") + c.at(f"{w}Foot{x}")) / 2, (17, 19, 24))
    c.proxy("Chest", "Chest", (0, -22, 52), (40, 30, 39))
    c.proxy("Body", "Torso", (0, 4, 50), (36, 24, 34))
    c.proxy("Hips", "Pelvis", (0, 24, 49), (27, 18, 26))
    c.proxy("Head", "Head", HEAD + (0, -12, 2), (26, 40, 22))
    c.proxy("Tail", "Tail2", (0, 52, 48), (18, 40, 17))


def point_at(q, i, d):
    """The place on a spar at a distance from the wrist."""
    p = curve([q["arm"][2]] + list(q["spars"][i]), 6)
    along = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    return arr([np.interp(d, along, p[:, a]) for a in range(3)])


# ------------------------------------------------------------------------------------------------- anatomy


def body(c, k):
    ends = [b for _, b in SPINE] + [82]
    for i, (j, y) in enumerate(SPINE):
        c.add(j, "Joint", S.core(k, max(-62, y - 4), ends[i + 1] + 3, 0.92))
    rows = [-56, -47.5, -38, -27, -15.5, -4, 7, 17, 26.5, 35.5, 43.5, 51, 58, 64.5, 70.5, 76, 81]
    for i in range(len(rows) - 1):
        y0, l = rows[i], rows[i + 1] - rows[i]
        j, (w, h, _) = owner(y0 + l * 0.45), S.at(y0)
        g = w / 19.5
        y1 = y0 + l * 1.30
        up = (0.5 * g + 0.2, 4.0 * g + 0.5)
        c.add(j, "Basalt", S.mail(k, y0, y1 + l * 0.1, 57, 123, up, 2.4 * g + 0.5, 3.6 * g + 1.0, 6.5 * g + 1.4, 0.72, 0.62))
        for s in (1, -1):
            q = lambda a: a if s > 0 else 180 - a
            c.add(j, "Slate" if i % 3 == 1 else "Basalt", S.mail(k, y0 + 0.5, y1, q(20), q(66), (0.4, 3.3 * g + 0.5), 2.0 * g + 0.5, 1.6 * g, 4.5 * g + 0.8, 0.85, 0.72))
            c.add(j, "Basalt" if i % 3 != 2 else "Slate", S.mail(k, y0, y1, q(-26), q(24), (0.3, 2.6 * g + 0.4), 1.9 * g + 0.4, 1.3 * g, 3.5 * g + 0.6, 0.9, 0.78))
            if not (1 < i < 5):  # the breast carries the vents instead
                c.add(j, "Glass" if i < 8 else "Joint", S.mail(k, y0, y1, q(-82), q(-24), (0.2, 1.9 * g + 0.3), 1.6 * g + 0.4, 1.0 * g, 2.2 * g + 0.5, 0.92, 0.84), until=2 if i < 10 else 1)
            else:
                c.add(j, "Glass", S.mail(k, y0, y1, q(-48), q(-22), (0.2, 2.0), 2.0, 1.0, 2.0, 0.95, 0.9))
        if i % 2 == 0 and i < 13:  # the sharp crest between the plates
            p = S.point(y0 + l * 0.7, 90, 3.2 * g)
            c.add(j, "Slate", spike(k, p, (0, 0.86, 0.62), 13 * g + 3, 2.4 * g + 0.7, (1, 0, 0)))
    # lightning in the cracks of the flanks, and along the tail
    for s in (1, -1):
        f = lambda y, a, s=s: S.point(y, a if s > 0 else 180 - a, 2.7 * S.at(y)[0] / 19.5 + 0.35)
        for path, r in (([(-34, 4), (-24, 22), (-14, 8), (-3, 24)], 0.75), ([(-8, -12), (4, 8), (14, -6), (25, 10)], 0.65), ([(24, 22), (36, 4), (47, 20), (58, 6)], 0.5), ([(50, -10), (62, 10), (74, 0)], 0.38), ([(-50, 20), (-42, 2), (-34, 16)], 0.5)):
            for (y0, a0), (y1, a1) in zip(path, path[1:]):
                c.add(owner((y0 + y1) / 2), "Glow", bolt(k, f, [(y0, a0), (y1, a1)], r, 3.5, 4), part="seam", until=1)
    # the breast: a heart of storm light behind four plates
    for y, r in ((-31, 5.2), (-19, 5.6)):
        c.add("Chest", "Glow", gem(k, [(S.point(y - 5, -90, -2.0), r * 0.5, 1.6), (S.point(y, -90, -0.9), r, 2.6), (S.point(y + 5, -90, -2.0), r * 0.5, 1.6)], 8, 0.2), part="core")
    c.add("Chest", "Joint", S.mail(k, -39, -36.5, -126, -54, (0.6, 1.6), 2.5, 0.6, 0.5, 0.9, 0.95), S.mail(k, -26.4, -23.8, -126, -54, (0.6, 1.6), 2.5, 0.6, 0.5, 0.95, 0.95), S.mail(k, -13.5, -11, -126, -54, (0.6, 1.6), 2.5, 0.6, 0.5, 0.95, 0.9))
    for i, y in enumerate((-31, -19)):
        for s, x in ((1, "_L"), (-1, "_R")):
            c.add(f"Vent{i + 1}" + x, "Slate", S.mail(k, y - 5.8, y + 5.6, -90 + s * 4.5, -90 + s * 49, (1.5, 2.8), 2.0, 1.2, 1.5, 0.86, 0.9))


def head(c, k, o):
    st = lambda pts, w=0.35: k.stone([o + arr(p) for p in pts], w)
    c.add("Head", "Joint", gem(k, [(o + (0, 6, -1), 9, 8), (o + (0, -6, 0), 10.5, 8.6), (o + (0, -17, -1), 8, 6.2), (o + (0, -27, -4), 4.4, 3.2)], 9, 0.3))
    # the wedge of the muzzle, with a blunt lip that hangs over the jaw
    c.add("Head", "Basalt", st([(-3.6, -12, 8.6), (3.6, -12, 8.6), (-7.5, -12, 4), (7.5, -12, 4), (-5.6, -22, 1.5), (5.6, -22, 1.5), (-2.6, -23, 5.2), (2.6, -23, 5.2), (-3.4, -31, -3.4), (3.4, -31, -3.4), (-1.4, -32, -0.4), (1.4, -32, -0.4), (-2.4, -32.5, -8), (2.4, -32.5, -8), (-6.6, -14, -1), (6.6, -14, -1)], 0.5))
    c.add("Head", "Slate", st([(-1.5, -10, 10.4), (1.5, -10, 10.4), (-3.4, -14, 8.6), (3.4, -14, 8.6), (-1.6, -29, 1.8), (1.6, -29, 1.8), (0, -18, 9.6), (0, -27, 4.0), (0, -12, 6)], 0.3))
    # three ranks of plates that sweep back over the neck
    for y, z, l, w, rise, look in ((-13, 8.6, 25, 7.2, 0.34, "Basalt"), (-4, 11.5, 27, 8.2, 0.42, "Slate"), (5, 13.0, 25, 7.4, 0.46, "Basalt")):
        c.add("Head", look, slate(k, o + (0, y, z), o + (0, y + l * 0.72, z + l * rise * 0.72), (0, -rise, 1), w * 1.8, w * 1.0, 5.0, 0, l * 0.30, 0.4))
    c.add("Jaw", "Joint", gem(k, [(o + (0, 2, -7), 7.5, 3.2), (o + (0, -12, -8.4), 6.6, 2.8), (o + (0, -25, -10.4), 3.6, 2.0)], 8, 0.25))
    c.add("Jaw", "Glass", st([(-3, -27.5, -9.6), (3, -27.5, -9.6), (-7, -8, -7.5), (7, -8, -7.5), (-5, -7, -12), (5, -7, -12), (-2, -26, -12.4), (2, -26, -12.4), (0, -15, -14.6)], 0.35))
    for s in (1, -1):
        m = arr((s, 1, 1))
        sd = lambda pts, w=0.35: st([arr(p) * m for p in pts], w)
        # the brow: a beam that hides the eye from above
        c.add("Head", "Basalt", sd([(2.6, -21, 5.6), (6.4, -21.5, 3.4), (8.6, -15, 5.0), (12.6, -5, 7.4), (11.0, -4, 11.8), (5.0, -8, 11.4), (16.0, 9, 13.0), (13.2, 9, 15.2), (18.5, 17, 18.5)]))
        c.add("Head", "Joint", sd([(5.4, -20, 2.2), (9.6, -6, 4.6), (10.4, -6, -1.6), (6.6, -19, -1.2), (6.0, -12, 1.0)], 0.2))
        # the eye lies deep, a slit of violet
        e = [(6.9, -19.6, 1.6), (9.6, -12.5, 3.1), (11.2, -5.8, 4.3), (10.8, -8.0, 2.0), (8.8, -14.5, 0.7)]
        c.add("Head", "Volt", k.stone([o + arr(p) * m + arr((s * q * 0.9, -q * 0.7, 0)) for p in e for q in (-1, 1)], 0.1), part="eye")
        # cheek, and the blades behind it
        c.add("Head", "Slate", sd([(6.4, -20, -2), (10.6, -8, 0.6), (13.4, 3, 2.0), (12.6, 3, -5.0), (9.0, -9, -6.6), (6.4, -19, -5.6), (16.4, 11, 0.5)]))
        for p, d, l, w, look in (((9.5, -1, 9.0), (0.42, 0.86, 0.34), 25, 9, "Slate"), ((11.5, 1, 3.5), (0.55, 0.84, 0.10), 23, 8, "Basalt"), ((10.5, 2, -3.0), (0.50, 0.84, -0.16), 18, 7, "Slate"), ((5.2, 3, 12.5), (0.20, 0.86, 0.50), 25, 8, "Basalt")):
            d = unit(d)
            c.add("Head", look, slate(k, o + arr(p) * m, o + (arr(p) + d * l * 0.7) * m, arr((d[0] * 0.4 + 0.7, -0.35, 0.55)) * m, w, w * 0.6, 3.2, 0, l * 0.34, 0.3))
        c.add("Jaw", "Basalt", sd([(3.0, -28, -8.6), (7.6, -9, -5.6), (9.4, 2, -5.0), (8.6, 2, -9.6), (6.2, -11, -11.2), (3.0, -27, -11.6), (11.6, 8, -8.0)]))
        for i in range(4 if k.lod < 2 else 0):  # blunt teeth of stone
            c.add("Head", "Glass", spike(k, o + arr((s * (3.2 + 1.1 * i), -28.5 + 3.6 * i, -4.6 + 0.5 * i)), (0, 0, -1), 3.6 - 0.35 * i, 0.9, (0, -1, 0), 0), until=1)
        f = lambda u, v, s=s: o + arr((s * u, v, 0)) + (0, 0, 0)
        path = [arr(p) * m + o for p in ((13.6, 4, 1.4), (11.8, -2, -1.4), (10.8, -8, -2.0), (8.2, -15, -3.2))]
        c.add("Head", "Glow", k.tube([p + (s * 0.5, 0, 0) for p in path], [0.2, 0.5, 0.45, 0.12], 4, smooth=False), part="seam", until=1)


def wing(c, k, w):
    """Builds the left wing and hangs its mirror image on the right."""
    q = WINGS[w]
    a, b, d = (arr(p) for p in q["arm"])
    w0, w1, w2 = q["wide"]
    th, z = q["thick"], q["wide"][0] / 28
    out, tag = [], "fin"
    put = lambda j, look, *chunks, **kw: out.extend((j, look, h, kw) for h in chunks)
    # the joints, with a ring of violet light
    for j, p, axis, r in (("Arm", a, b - a, 9.4), ("Fore", b, d - a, 7.2), ("Hand", d, d - b, 5.4)):
        put(w + j, "Joint", k.ball(r * z, 11, p))
    axis = basis(b - a, FRONT)
    put(w + "Arm", "Joint", k.ring(9.6 * z, [(-1.5, -2.4), (1.8, -1.7), (1.8, 1.7), (-1.5, 2.4)], sides=20).turn(axis).move(a + axis[:, 1] * 2.5 * z))
    put(w + "Arm", "Volt", k.ring(10.2 * z, [(-1.2, -0.8), (1.9, -0.8), (1.9, 0.8), (-1.2, 0.8)], sides=20).turn(axis).move(a + axis[:, 1] * 2.5 * z), part=tag)
    # the two blades that make a fin when the arm is straight
    for j, p0, p1, v0, v1, tip in (("Arm", a, b, w0, w1, 0), ("Fore", b, d, w1, w2, 0)):
        m = basis(p1 - p0, FRONT)
        l = float(np.linalg.norm(p1 - p0))
        loc = lambda x, y, z_=0.0, m=m, p0=p0: p0 + m @ arr((x, y, z_))
        put(w + j, "Joint", gem(k, [(loc(0, 0), 5.4 * z, 5.4 * z), (loc(0, l * 0.5), 5.0 * z, 5.0 * z), (loc(0, l), 4.2 * z, 4.2 * z)], 8, 0.3))
        put(w + j, "Basalt", slate(k, loc(0, l * (0.10 if j == "Arm" else -0.10), th * (0.35 if j == "Arm" else 0.50)), loc(0, l * (1.06 if j == "Arm" else 0.99), th * 0.35), m[:, 2], v0, v1, th, -0.12, 0, 0.6))
        # broken steps along its upper edge, and a second skin of slate
        for i, t in enumerate((0.18, 0.50, 0.80)):
            v = lerp(v0, v1, t)
            e = loc(-0.44 * v, l * t, th * 0.10)
            put(w + j, "Slate" if i == 1 else "Basalt", slate(k, e, e + m @ arr((-0.30 * v, l * 0.34, 0)), m[:, 2], v * 0.46, v * 0.28, th * 0.55, 0, l * 0.14, 0.35))
        put(w + j, "Slate", slate(k, loc(0.20 * v0, l * 0.16, th * 0.86), loc(0.12 * v1, l * 0.86, th * 0.72), m[:, 2], v0 * 0.44, v1 * 0.36, th * 0.42, 0, l * 0.06, 0.35))
        # the crack that shines
        y = [loc(k.u(-0.16, 0.02) * lerp(v0, v1, t), l * t, th * (1.12 - 0.14 * t)) for t in np.linspace(0.06, 0.96, 8)]
        put(w + j, "Glow", k.tube(y, [0.25 * z, 0.75 * z, 0.6 * z, 0.9 * z, 0.6 * z, 0.8 * z, 0.5 * z, 0.2 * z], 4, smooth=False), part=tag)
    # the wrist: a hooked peak
    m = basis(d - b, FRONT)
    up = unit(-m[:, 0] + m[:, 1] * 0.55)
    put(w + "Hand", "Basalt", slate(k, d - up * 3 * z, d + up * q["hook"] * 0.8, FRONT, 10.5 * z, 6.5 * z, th * 0.8, 0.1, q["hook"] * 0.5, 0.45))
    put(w + "Hand", "Slate", k.rock((11 * z, 9 * z, 11 * z), 0.5, 14, d + arr((1, -2.5, 0)) * z))
    put(w + "Hand", "Volt", k.ring(5.9 * z, [(-1, -0.6), (1.2, -0.6), (1.2, 0.6), (-1, 0.6)], sides=16).turn(basis(unit(arr(q["spars"][0][0]) - d), FRONT)).move(d + unit(arr(q["spars"][0][0]) - d) * 4 * z), part=tag)
    # spars
    lines = [curve([q["arm"][2]] + list(p), 5) for p in q["spars"]]
    for i, line in enumerate(lines):
        names, r = spar_names(w, i), q["r"][i]
        total = float(np.linalg.norm(np.diff(line, axis=0), axis=1).sum())
        if i == 0:  # the leading spar is a row of overlapping stones
            n = 6
            for s_ in range(n):
                p0, p1 = point_at(q, 0, total * s_ / n), point_at(q, 0, total * (s_ + 1) / n)
                j = names[0] if total * (s_ + 0.5) / n < q["bend"] else names[1]
                f = lerp(1.0, 0.42, s_ / (n - 1))
                face = unit(FRONT + arr((0.10 * s_, 0, 0)))
                put(j, "Joint", gem(k, [(p0, r * 0.8 * f, r * 0.8 * f), (p1, r * 0.66 * f, r * 0.66 * f)], 7, 0.2))
                put(j, "Basalt" if s_ % 2 == 0 else "Slate", slate(k, p0 - unit(p1 - p0) * 1.5 * z, p1, face, r * 3.5 * f, r * 2.6 * f, r * 1.7 * f, -0.05, r * (1.6 if s_ < n - 1 else 3.0) * f, 0.35))
        else:
            p = [point_at(q, i, total * t) for t in np.linspace(0, 1.0, 7)]
            put(names[0], "Glass", k.blade([p[0], p[1], p[3], p[5], p[6]], [r * 0.62, r * 0.74, r * 0.56, r * 0.36, 0.14], 0.8, 6, up=FRONT))
            put(names[0], "Basalt", slate(k, point_at(q, i, 1.0), point_at(q, i, total * 0.30), FRONT, r * 2.5, r * 1.7, r * 1.25, 0, r * 2.2, 0.3))
            put(names[0], "Basalt", spike(k, p[6] - unit(p[6] - p[5]) * r * 0.6, p[6] - p[5], r * 2.6, r * 0.62, FRONT))
    # the sail, from the leading spar to the arm
    bones = [[(spar_names(w, 0)[0], 0), (spar_names(w, 0)[1], q["bend"])]] + [[(spar_names(w, i)[0], 0)] for i in range(1, len(lines))]
    sail = Sail([([d] + list(p), j) for p, j in zip(q["spars"], bones)] + [([d, b, a], [(w + "Fore", 0), (w + "Arm", float(np.linalg.norm(d - b)))])], (0, -0.75, -0.66), 0.22, 0.045, 6.0)
    put(w + "Hand", "Sail", sail.sheet(k, 0.9, 5, 10), part="sail")
    n = len(lines)
    veins = [([(0.15, 0.10), (0.45, 0.40), (0.40, 0.66), (0.62, 0.95)], 0.62), ([(0.45, 0.40), (0.72, 0.55), (0.80, 0.86)], 0.42), ([(1.2, 0.12), (1.5, 0.42), (1.35, 0.68), (1.55, 0.96)], 0.56), ([(1.5, 0.42), (1.74, 0.62), (1.72, 0.84)], 0.36), ([(2.25, 0.14), (2.5, 0.46), (2.40, 0.72), (2.55, 0.94)], 0.5)]
    if n > 3:
        veins.append(([(3.15, 0.16), (3.45, 0.46), (3.40, 0.86)], 0.5))
    for path, r in veins:
        put(w + "Hand", "Glow", sail.bolt(k, path, r * (1 if w == "F" else 0.8) * 1.15, 0.035, 3), part=tag, until=1)
    for s, x in ((1, "_L"), (-1, "_R")):
        for j, look, h, kw in out:
            g = h.copy() if s > 0 else h.mirror()
            if h.w is not None:
                g.w = [[(n_ + x, v) for n_, v in row] for row in h.w]
            if s < 0 and h.tint is not None:
                g.tint = h.tint.copy()
            more = dict(kw, part=LIGHT[w + x]) if kw.get("part") == tag else kw
            c.add(j + x, look, g, **more)


def leg(c, k, a, x, s, z):
    """A leg like a crooked finger, with a paw that closes on a pillar."""
    A, B, D = c.at(a + "Leg1" + x), c.at(a + "Leg2" + x), c.at(a + "Foot" + x)
    out = unit((s, -0.1, 0.45))
    u, v = unit(B - A), unit(D - B)
    c.add(a + "Leg1" + x, "Joint", k.ball(8.6 * z, 12, A), k.ring(8.6 * z, [(-1.4, -2.2), (1.8, -1.6), (1.8, 1.6), (-1.4, 2.2)], sides=18).turn(basis(u, (0, 0, 1))).move(A + u * 3.4))
    c.add(a + "Leg1" + x, "Volt", k.ring(9.1 * z, [(-1.2, -0.7), (1.9, -0.7), (1.9, 0.7), (-1.2, 0.7)], sides=18).turn(basis(u, (0, 0, 1))).move(A + u * 3.4), part="seam")
    c.add(a + "Leg1" + x, "Basalt", gem(k, [(A + u * 5, 7.2 * z, 7.0 * z), (lerp(A, B, 0.55), 8.6 * z, 8.4 * z), (B - u * 1, 6.4 * z, 6.4 * z)], 8, 0.5))
    c.add(a + "Leg1" + x, "Slate", slate(k, A + u * 5 + out * 6.2 * z, B + out * 5.4 * z, out, 12 * z, 10 * z, 4.4 * z, 0, 5 * z, 0.4))
    c.add(a + "Leg2" + x, "Joint", k.ball(6.9 * z, 11, B))
    c.add(a + "Leg2" + x, "Basalt", gem(k, [(B + v * 2, 6.6 * z, 6.8 * z), (lerp(B, D, 0.5), 7.6 * z, 7.8 * z), (D - v * 3, 5.4 * z, 5.4 * z)], 8, 0.5))
    fore = unit((s * 0.7, -0.8, 0.15))
    c.add(a + "Leg2" + x, "Slate", slate(k, B + fore * 5.0 * z - v * 2, D + fore * 5.2 * z - v * 4, fore, 11 * z, 8.5 * z, 4.0 * z, 0, 3.5 * z, 0.35))
    c.add(a + "Leg2" + x, "Basalt", spike(k, B + arr((s * 3, 2.5, 3)) * z, (s * 0.55, 0.75, 0.6), 10 * z, 3.0 * z, (0, 0, 1)))
    # the paw
    c.add(a + "Foot" + x, "Joint", k.ball(5.6 * z, 10, D))
    c.add(a + "Foot" + x, "Basalt", gem(k, [(D + (0, 0, 4.2 * z), 5.4 * z, 5.6 * z), (D + (0, 0, 0.5), 8.4 * z, 9.0 * z), (D + (0, 0, -2.5), 7.4 * z, 8.0 * z)], 9, 0.45, up=(0, 1, 0)))
    for g, j in ((-90 - 44, "Grip"), (-90, "Grip"), (-90 + 44, "Grip"), (90, "Thumb")):
        q = math.radians(g)
        d = arr((math.cos(q), math.sin(q), 0))
        l = (1.0 if g == -90 else 0.92) * z
        p0, p1, p2 = D + d * 5.5 * z + (0, 0, -0.5), D + d * 12.5 * l + (0, 0, 1.2), D + d * 17.0 * l + (0, 0, -3.4)
        c.add(a + j + x, "Basalt", gem(k, [(p0, 3.5 * z, 3.2 * z), (lerp(p0, p1, 0.55), 3.9 * z, 3.5 * z), (p1, 3.3 * z, 3.0 * z)], 7, 0.3))
        c.add(a + j + x, "Slate", gem(k, [(p1 + (0, 0, 0.3), 3.4 * z, 3.3 * z), (lerp(p1, p2, 0.6), 3.0 * z, 2.9 * z), (p2, 2.2 * z, 2.2 * z)], 7, 0.3))
        tip = arr((*(D + d * 15.6 * l)[:2], 0.02))
        c.add(a + j + x, "Glass", k.blade([p2 + (0, 0, 0.8), lerp(p2, tip, 0.55) + d * 1.3, tip], [2.1 * z, 1.5 * z, 0.05], 0.85, 6, up=d))


def fork(c, k, s, x):
    """The keel of the tail: two blades with a small sail between them."""
    T = arr((s * 1.6, 75, 50))
    tip = T + arr((s * 15, 11.5, 11))
    c.add("Fork" + x, "Basalt", slate(k, T - (s * 1.0, 1, 0), lerp(T, tip, 0.72), (0, -0.7, 0.7), 5.2, 3.2, 2.6, 0, 7.0, 0.25))
    c.add("Fork" + x, "Slate", slate(k, T + arr((s * 3.5, 1, 1.4)), lerp(T, tip, 0.55) + (0, -1.2, 1.8), (0, -0.7, 0.7), 3.6, 2.2, 1.6, 0, 3.0, 0.2))
    low = arr((0.02 * s, 84, 51))
    sail = Sail([([T, lerp(T, tip, 0.5), tip], [("Fork" + x, 0)]), ([T - (s * 1.5, -2, 0), lerp(T, low, 0.6), low], [("Tail4", 0)])], (0, -0.7, 0.7), 0.18, 0.02, 3.0)
    c.add("Fork" + x, "Sail", sail.sheet(k, 0.5, 4, 5), part="sail")
    if s > 0:
        c.add("Tail4", "Basalt", spike(k, (0, 76, 52.5), (0, 0.75, 0.66), 11, 1.9, (1, 0, 0)), spike(k, (0, 75, 47.5), (0, 0.8, -0.6), 9, 1.7, (1, 0, 0)))


# ---------------------------------------------------------------------------------- where it sleeps, how it folds

PERCH = {"F_L": (27, -30, 21.0), "F_R": (-27, -30, 23.0), "B_L": (24, 21, 17.0), "B_R": (-24, 21, 15.5)}  # tops of the pillars
LAIR = arr((0, 54, 17.5))  # middle of the body, asleep, turned to the left of the visitor
# the four fins from left to right: wing, foot of the fin, height of its foot, lean
FINS = {"F_R": ((-54, 40), 31, 11), "F_L": ((-14, 20), 20, 15), "B_R": ((19, 42), 17, 12), "B_L": ((48, 24), 5, 17)}


def nest(c, k):
    """Columns of basalt: four pillars that carry the paws, and the ridge that hides the body."""
    for leg, (x, y, top) in PERCH.items():
        c.add("Root", "Slate", column(k, x, y, 10.5, top, turn=8 * x, flat=True, width=0.6), dormant=True, part="nest")
        for i in range(6):
            a = math.radians(60 * i + 30 + 8 * x)
            r = k.u(7.5, 9.5)
            h = top - k.u(4, 17)
            c.add("Root", "Basalt", column(k, x + math.cos(a) * 15.5, y + math.sin(a) * 15.5, r, max(4, h), turn=8 * x), dormant=True, part="nest", until=2 if i % 2 == 0 else 1)
    spots = []
    for i in range(13):  # in front of the body
        x = -98 + 16.4 * i
        spots.append((x, 8 + k.u(-3, 3) + (8 if abs(x) < 46 else 0), lerp(9, 11, k.r.random()), 13 + 5 * math.sin(i * 1.9) + (9 if x < -62 else 0)))
        spots.append((x + 8, 25 + k.u(-3, 3) if abs(x + 8) > 44 else 33, 9.0, 15 + 5 * math.sin(i * 2.7 + 1) + (12 if x + 8 < -62 else 0)))
    for i in range(11):  # behind it
        x = -92 + 18 * i
        spots.append((x, 84 + k.u(-4, 4), 10.5, 26 + 12 * math.sin(i * 1.3 + 0.6)))
        spots.append((x + 9, 99 + k.u(-4, 4), 9.5, 17 + 9 * math.sin(i * 2.1)))
    for x, y, r, h in spots:
        if min((x - p[0]) ** 2 + (y - p[1]) ** 2 for p in PERCH.values()) < 20 ** 2:
            continue
        c.add("Root", "Basalt", column(k, x, y, r, max(5, h), turn=x * 3), dormant=True, part="nest", until=2 if r > 9.4 else 1)
    for x, y, r, h in ((-88, 34, 10, 27), (-104, 38, 10, 24), (-118, 48, 9, 17), (-88, 74, 11, 36), (-106, 72, 10, 28), (-71, 32, 9, 24)):  # the rock under its chin
        c.add("Root", "Basalt", column(k, x, y, r, h, turn=x), dormant=True, part="nest")
    for i in range(26 if k.lod == 0 else 12):  # broken lids on the ground
        a = i * 2.39996
        d = 66 + 52 * ((i * 0.618) % 1)
        x, y = math.cos(a) * d * 1.25, 24 + math.sin(a) * d * 0.85
        if y < -46 and abs(x) < 30:
            continue
        c.add("Root", "Basalt", k.rock((k.u(6, 13), k.u(6, 12), k.u(3, 7)), 0.4, 12, (x, y, 1.2)), dormant=True, part="nest", until=1)


def fold(w, side):
    """World turns of a wing that stands as a fin: {joint: 3x3}. The arm is straight, the spars hang behind it."""
    q, m = WINGS[w], arr((side, 1, 1))
    a, b, d = (arr(p) * m for p in q["arm"])
    _, _, lean = FINS[f"{w}_{'L' if side > 0 else 'R'}"]
    x = "_L" if side > 0 else "_R"
    rest = FRONT * m
    up = lambda deg, back=0.0: arr((math.sin(math.radians(deg)), back, math.cos(math.radians(deg))))
    look = arr((0.10, -1, 0.02))
    o = {f"{w}Arm{x}": turned(b - a, rest, up(lean - 7), look), f"{w}Fore{x}": turned(d - b, rest, up(lean + 9), look), f"{w}Hand{x}": turned(d - b, rest, up(lean + 20), look)}
    for i, line in enumerate(q["spars"]):
        end = arr(line[-1]) * m
        names = spar_names(w, i)
        near = (point_at(q, 0, q["bend"]) * m) if i == 0 else end
        back = 0.10 + 0.055 * i
        o[names[0] + x] = turned(near - d, rest, -up(lean - 2 + 1.2 * i, 0) + (0, back, 0), look)
        if i == 0:
            o[names[1] + x] = turned(end - near, rest, -up(lean - 4, 0) + (0, back * 0.4, 0), look)
    return o


def hoist(w, side, arm=(14, 34), roll=40):
    """World turns of a wing that stands as an open sail in the row."""
    q, m = WINGS[w], arr((side, 1, 1))
    a, b, d = (arr(p) * m for p in q["arm"])
    x = "_L" if side > 0 else "_R"
    rest = FRONT * m
    up = lambda deg: arr((side * math.sin(math.radians(deg)), 0, math.cos(math.radians(deg))))
    o = {f"{w}Arm{x}": turned(b - a, rest, up(arm[0]), (0, -1, 0)), f"{w}Fore{x}": turned(d - b, rest, up(arm[1]), (0, -1, 0))}
    r = euler(8, -side * roll, 0)
    for n in ["Hand", "Lead", "Tip"] + [f"Spar{i + 1}" for i in range(1, len(q["spars"]))]:
        o[w + n + x] = r
    return o


VIEWS = {"visit": ((6, -160, 6), (0, 0, 78), 15.5, None), "low": ((-70, -150, 8), (0, 10, 70), 27, None), "face": ((40, -210, 60), (0, -40, 92), 50, None), "far": ((150, -300, 60), (0, 10, 74), 34, None), "row": ((0, -230, 22), (-4, 30, 56), 34, None), "glide": ((230, -230, 20), (0, 0, 70), 34, None), "chest": ((16, -130, 40), (0, -30, 72), 60, None)}
AVATAR = (10, -118, 0)
READY = merge({"Pelvis": (-19, 0, 0, 0, 2, 9), "Torso": (-3, 0, 0), "Chest": (-5, 0, 0), "Neck1": (-10, 0, 0), "Neck2": (8, 0, 0), "Head": (58, 0, 0), "Tail1": (14, 0, 0), "Tail2": (10, 0, 0), "Tail3": (3, 0, 0), "Tail4": (-6, 0, 0)},
              both("FArm", (14, 2, -4)), both("FFore", (0, 4, -6)), both("FHand", (0, -20, -24)), both("FLead", (0, -8, -4)), both("FTip", (0, -10, 0)), both("BArm", (12, 16, 0)), both("BFore", (0, 8, -6)), both("BHand", (0, -10, -18)), both("FGrip", (8, 0, 0)), both("BGrip", (8, 0, 0)), both("FThumb", (-8, 0, 0)), both("BThumb", (-8, 0, 0)))
# asleep it lies behind the ridge, turned to the left of the visitor, its chin on the rock
SLEEP = merge({"Pelvis": (0, 0, -90, LAIR[0] + 18, LAIR[1] - 18, LAIR[2] - 49.4), "Torso": (0, 0, 5), "Chest": (-4, 0, 6), "Neck1": (-9, 0, 0), "Neck2": (-8, 0, 0), "Head": (20, 0, -6), "Tail1": (2, 0, -9), "Tail2": (0, 0, -12), "Tail3": (0, 0, -14), "Tail4": (0, 0, -16)},
              both("FGrip", (30, 0, 0)), both("BGrip", (30, 0, 0)), both("FThumb", (-24, 0, 0)), both("BThumb", (-24, 0, 0)))
BEATS = [("FArm", 0.8, 0.0), ("FFore", 0.5, 0.05), ("FLead", 0.45, 0.14), ("FTip", 0.7, 0.24), ("FSpar2", 0.35, 0.18), ("FSpar3", 0.25, 0.20), ("FSpar4", 0.15, 0.22), ("BArm", 0.8, 0.13), ("BFore", 0.5, 0.18), ("BLead", 0.45, 0.27), ("BTip", 0.6, 0.37), ("BSpar2", 0.3, 0.31), ("BSpar3", 0.2, 0.33)]
ROW = ["F_R", "F_L", "B_R", "B_L"]  # from the left of the visitor; they open in this order
OPEN = {"F_R": 3.0, "F_L": 3.6, "B_R": 4.2, "B_L": 4.7}


def parts_of(w, x):
    return [w + n + x for n in ["Arm", "Fore", "Hand", "Lead", "Tip"] + [f"Spar{i + 1}" for i in range(1, len(WINGS[w]["spars"]))]]


def place_of(fin):
    """Where the hinge of a fin stands in the row."""
    (x, y), z, _ = FINS[fin]
    return arr((x, y, z))


def clips(rig):
    stance = {leg: (tuple(arr((x, y, top + 2.7)) - rig.rest(leg)), (0, 0, 0)) for leg, (x, y, top) in PERCH.items()}
    # asleep the paws lie beside the body
    den = {}
    for leg, (bx, by) in {"F_L": (21, -16), "F_R": (-21, -16), "B_L": (19, 20), "B_R": (-19, 20)}.items():
        den[leg] = (tuple(arr((by, -bx + LAIR[1], 9.5)) - rig.rest(leg)), (0, 0, -90))
    f = Flyer(rig, 110, READY, SLEEP, BEATS, beat=13, stance=stance, den=den, spine=("Pelvis", "Chest", "Neck2", "Head"), tail=TAIL, jaw="Jaw", dim=0.05, lag=(18, 5, 0.8), channels=("eye", "core", "seam", "fin1", "fin2", "fin3", "fin4"))
    f.level.update(fin1=0.9, fin2=0.9, fin3=0.9, fin4=0.9)
    f.night.update(fin1=0.05, fin2=0.05, fin3=0.05, fin4=0.05)
    folded = {fin: fold(fin[0], 1 if fin[2] == "L" else -1) for fin in ROW}

    d = f.dormant(8, 0.4, 0.05)
    for i, fin in enumerate(ROW):
        for n, m in folded[fin].items():
            at = place_of(fin) if "Arm" in n else None
            d.pin(n, lambda t, m=m, at=at: (m, at, 1.0))
        d.light(2.4 + 0.5 * i, LIGHT[fin], 0.05).light(3.3 + 0.5 * i, LIGHT[fin], 0.28).light(5.0 + 0.5 * i, LIGHT[fin], 0.05).light(8, LIGHT[fin], 0.05)

    # ---- 13 s
    T = 13.0
    c = f.asleep("Reveal", T)
    for i, fin in enumerate(ROW):
        w, side, t0 = fin[0], 1 if fin[2] == "L" else -1, OPEN[fin]
        sail = hoist(w, side, (16, 36) if w == "F" else (20, 42), 44 if w == "F" else 30)
        home, rise = place_of(fin), arr((side * 5, -2, 17 if w == "F" else 15))
        gone = lambda t, a=6.5 + 0.14 * i, b=9.1 + 0.14 * i: 1 - float(smoothstep(a, b, t))
        for n in parts_of(w, fin[1:]):
            a, b = folded[fin][n], sail[n]
            if "Arm" in n:  # it shakes the dust off, turns on its foot, then stands open
                twist = euler(0, 0, side * 26) @ a
                way = track([(0, home, a), (t0, home, a), (t0 + 0.55, home + rise * 0.35, twist), (t0 + 1.7, home + rise, b), (6.9, home + rise + (0, 0, 9), b), (T, home + rise + (0, 0, 40), b)])
                c.pin(n, lambda t, way=way, gone=gone: (*way(t), gone(t)))
                continue
            s0 = t0 + (0.10 if "Fore" in n else 0.25 if "Hand" in n else 0.42 if "Lead" in n else 0.62 if "Tip" in n else 0.50 + 0.12 * int(n[5]))
            long = 1.15 if ("Lead" in n or "Spar" in n) else 1.0
            twist = euler(0, 0, side * 26) @ a
            way = track([(0, (0, 0, 0), a), (t0, (0, 0, 0), a), (max(t0 + 0.5, s0), (0, 0, 0), twist if s0 > t0 + 0.3 else euler(0, 0, side * 18) @ a), (s0 + long, (0, 0, 0), euler(-7, side * 6, 0) @ b), (s0 + long + 0.6, (0, 0, 0), b), (T, (0, 0, 0), b)])
            sway = (0.6 if "Arm" in n else 1.5) * (1 + 0.5 * ("Tip" in n))
            c.pin(n, lambda t, way=way, gone=gone, sway=sway, i=i: (euler(sway * math.sin(2.1 * t + i), 0, sway * math.sin(1.7 * t + 2 * i)) @ way(t)[0] if t > 5.5 else way(t)[0], None, gone(t)))
        for t, v in ((t0 - 1.9 + 0.25 * i, 0.05), (t0 - 0.9, 0.5), (t0 - 0.1, 0.25), (t0 + 0.5, 1.5), (t0 + 1.7, 1.1), (9.6, 1.0), (10.2, 1.6), (T, 0.9)):
            c.light(t, LIGHT[fin], v)
        c.mark(t0 + 1.35, f"SAIL_OPEN_{i + 1}")
    # the head: a contour for one instant, then an eye
    for t, v in ((1.45, 0.0), (1.6, 1.0), (1.95, 0.15), (2.4, 0.0), (2.9, 0.9), (T, 1.0)):
        c.light(t, "eye", v)
    for t, v in ((2.6, 0.05), (5.6, 0.25), (7.0, 1.2), (9.8, 0.8), (10.4, 1.4), (T, 0.85)):
        c.light(t, "seam", v)
    for t, v in ((6.0, 0.0), (8.0, 0.6), (11.3, 0.5), (12.0, 1.7), (T, 1.0)):
        c.light(t, "core", v)
    # the body rises out of the ridge and turns against the wind, under sails that hold their heading
    P = lambda x, y, z: (x, y - 18, z - 49.4)
    k = lambda t, r, p, e="sine": c.key(t, "Pelvis", r=r, p=P(*p), ease=e)
    k(5.7, (0, 0, -90), (18, 54, 17.5))
    k(7.2, (-13, 5, -84), (12, 48, 47))
    k(8.5, (-20, 10, -44), (4, 32, 70))
    k(9.6, (-16, 4, -6), (1, 20, 69))
    k(10.6, (-9, 0, 4), (0, 17, 57))
    k(12.2, READY["Pelvis"][:3], arr(READY["Pelvis"][3:]) + (0, 18, 49.4))
    for n, keys in {"Torso": ((5.7, None), (7.4, (-4, 0, 12)), (9.0, (-2, 0, 12)), (10.6, (4, 0, -2)), (12.2, READY["Torso"])),
                    "Chest": ((5.6, None), (7.3, (-8, 0, 12)), (9.0, (-4, 0, 14)), (10.6, (5, 0, -3)), (12.2, READY["Chest"])),
                    "Neck1": ((5.2, None), (7.0, (-10, 0, 22)), (8.8, (-6, 0, 18)), (10.4, (-16, 0, -4)), (12.3, READY["Neck1"])),
                    "Neck2": ((5.2, None), (7.0, (-10, 0, 24)), (8.8, (-4, 0, 18)), (10.4, (-16, 0, -4)), (12.3, READY["Neck2"])),
                    "Head": ((2.6, None), (3.6, (26, 0, 26)), (5.4, (26, 0, 30)), (7.2, (30, 0, 26)), (8.8, (26, 0, 16)), (10.4, (18, 0, -2)), (11.2, (20, 0, 0)), (12.5, READY["Head"]))}.items():
        for t, v in keys:
            c.key(t, n, r=SLEEP[n] if v is None else v, ease="heavy" if n == "Head" else "sine")
    for i, n in enumerate(TAIL):
        c.key(5.8 + 0.1 * i, n, r=SLEEP[n]).key(7.6 + 0.15 * i, n, r=(10, 0, -16), ease="sine").key(9.3 + 0.15 * i, n, r=(6, 0, -14), ease="sine").key(10.7 + 0.15 * i, n, r=(10, 0, 9), ease="sine").key(12.6, n, r=READY[n], ease="sine")
    c.key(10.0, "Jaw", r=(0, 0, 0)).key(10.7, "Jaw", r=(17, 0, 0), ease="out").key(11.5, "Jaw", r=(13, 0, 0)).key(12.3, "Jaw", r=(0, 0, 0))
    # one great beat as it lands, then the full span
    for n in parts_of("F", "") + parts_of("B", ""):
        r = arr((tuple(READY.get(n + "_L", (0, 0, 0))) + (0,) * 6)[:3])
        share = {"Arm": 1.0, "Fore": 0.5, "Hand": 0.3, "Lead": 0.5, "Tip": 0.8}.get(n[1:], 0.3)
        late = 0.0 if "Arm" in n else 0.08 if "Fore" in n else 0.16
        for s, x in ((1, "_L"), (-1, "_R")):
            g = lambda v: (v[0], s * v[1], s * v[2])
            c.key(7.0, n + x, r=g(r + arr((0, -20, 6)) * share)).key(9.5 + late, n + x, r=g(r + arr((-4, -30, 14)) * share), ease="sine").key(10.35 + late, n + x, r=g(r + arr((6, 24, -18)) * share), ease="io").key(11.5 + late, n + x, r=g(r + arr((0, -7, 3)) * share), ease="sine").key(12.75, n + x, r=g(r), ease="sine")
    # the paws: let go of the ground, hang, then close on the pillars one after the other
    dangle = {"Leg1": (24, 0, 0), "Leg2": (-34, 0, 0), "Foot": (20, 0, 0), "Grip": (-34, 0, 0), "Thumb": (32, 0, 0)}
    for leg, at in (("F_L", 9.1), ("F_R", 9.5), ("B_R", 9.9), ("B_L", 10.3)):
        a, x = leg[0], leg[1:]
        p, r = stance[leg]
        for n, v in dangle.items():
            c.key(6.2, a + n + x, r=SLEEP.get(a + n + x, (0, 0, 0))[:3]).key(7.4, a + n + x, r=v, ease="sine").key(at - 0.05, a + n + x, r=v)
            c.key(at + 0.22, a + n + x, r=READY.get(a + n + x, (0, 0, 0))[:3], ease="in")
        c.foot(6.3, leg, p=den[leg][0], r=den[leg][1], w=1).foot(7.1, leg, w=0).foot(7.3, leg, p=arr(p) + (0, -4, 16), r=(-14, 0, 0))
        c.foot(at - 0.85, leg, w=0).foot(at - 0.5, leg, p=arr(p) + (0, -4, 14), r=(-14, 0, 0)).foot(at - 0.25, leg, w=1, ease="io").foot(at, leg, p=p, r=r, ease="in")
        c.mark(at, "FOOT_" + leg)
    for t, m in ((0.0, "DISCOVERED"), (0.5, "OMEN_START"), (1.5, "EYE_REVEAL"), (3.0, "PART_RELEASE"), (6.2, "BODY_RISES"), (10.3, "ASSEMBLED"), (12.6, "AWAKE_READY")):
        c.mark(t, m)
    f.out.append(c)

    ripple = lambda u, a=1.0: merge(*[both(n, (a * (1.0 + 0.5 * j) * math.sin(u - 0.5 * j), 0, 0.8 * a * math.sin(u - 0.5 * j - 0.4))) for n, j in (("FSpar4", 0), ("FSpar3", 1), ("FSpar2", 2), ("FLead", 2), ("FTip", 3), ("BSpar3", 1), ("BSpar2", 2), ("BLead", 2), ("BTip", 3))])
    w8 = 2 * math.pi / 8

    def rest(t):
        return merge(f.flap(t / 8, 0.30), {n: tuple(arr(v) + arr(ripple(2 * w8 * t, 1.1).get(n, (0,) * 6))) for n, v in f.flap(t / 8, 0.30).items()}, {"Jaw": (1.2 + 1.2 * math.sin(2 * w8 * t - 1.0), 0, 0), "Neck1": (0.9 * math.sin(2 * w8 * t - 0.6), 0, 1.2 * math.sin(w8 * t - 0.8)), "Neck2": (1.1 * math.sin(2 * w8 * t - 1.0), 0, 1.5 * math.sin(w8 * t - 1.1)), "Head": (-1.2 * math.sin(2 * w8 * t - 1.5), 1.0 * math.sin(w8 * t), 2.0 * math.sin(w8 * t - 1.4))})

    f.hover(8, 1, 0.0, 0.5, 0.010, extra=rest)
    f.look(8, (2, 7, 15, 24)).add(lambda t: f.flap(t / 8, 0.22))
    global STEP
    wl = 2 * math.pi / 3.6
    tuck = merge(both("FLeg1", (74, 0, 10)), both("FLeg2", (-104, 0, 0)), both("FFoot", (62, 0, 0)), both("BLeg1", (84, 0, 8)), both("BLeg2", (-92, 0, 0)), both("BFoot", (58, 0, 0)), both("FGrip", (34, 0, 0)), both("BGrip", (34, 0, 0)), both("FThumb", (-30, 0, 0)), both("BThumb", (-30, 0, 0)))
    level = merge({"Pelvis": (-3, 0, 0, 0, 0, 46), "Torso": (0, 0, 0), "Chest": (-2, 0, 0), "Neck1": (-4, 0, 0), "Neck2": (-2, 0, 0), "Head": (14, 0, 0), "Tail1": (3, 0, 0), "Tail2": (2, 0, 0), "Tail3": (0, 0, 0), "Tail4": (-3, 0, 0)}, tuck, both("FArm", (-16, 4, 0)), both("BArm", (-16, 2, 0)), both("BFore", (0, 0, 0)))
    STEP = f.glide(3.6, 120, 1, 2.1, 3.0, 0.05, lean=level, extra=lambda t: merge(ripple(2 * wl * t, 1.6), {"Torso": (1.5 * math.sin(wl * t - 1.0), 0, 0), "Neck1": (-2.0 * math.sin(wl * t - 1.2), 0, 0), "Head": (-1.5 * math.sin(wl * t - 1.6), 0, 0)}))
    fix = f.out[-1].extra
    fix[0], fix[1:] = (lambda t, a=fix[0], b=fix[-1]: {n: tuple(arr((tuple(a(t).get(n, ())) + (0,) * 6)[:6]) + arr((tuple(b(t).get(n, ())) + (0,) * 6)[:6])) for n in set(a(t)) | set(b(t))}), []
    # the blow: it rears with its front wings behind it and rakes the air with both
    rear = {"Pelvis": (-27, 0, 0, 0, 7, 17), "Chest": (-12, 0, 0), "Neck1": (-16, 0, 0), "Neck2": (-10, 0, 0), "Head": (58, 0, 0), "Jaw": (10, 0, 0), **both("FArm", (4, -34, 30)), **both("FFore", (0, -12, 12)), **both("FLead", (0, -16, 10)), **both("FTip", (0, -14, 0)), **both("BArm", (10, -6, 16)), "Tail1": (22, 0, 0), "Tail2": (14, 0, 0), "Tail3": (8, 0, 0)}
    rake = {"Pelvis": (-4, 0, 0, 0, -8, 5), "Chest": (6, 0, 0), "Neck1": (4, 0, 0), "Neck2": (4, 0, 0), "Head": (20, 0, 0), "Jaw": (26, 0, 0), **both("FArm", (26, 16, -40)), **both("FFore", (0, 14, -14)), **both("FLead", (0, 16, -12)), **both("FTip", (0, 22, 0)), **both("BArm", (12, 20, -6)), "Tail1": (2, 0, 0), "Tail2": (-2, 0, 0), "Tail3": (-6, 0, 0)}
    f.strike(rear, rake, t=(1.5, 0.5, 2.2), hold=0.5)
    f.stagger({"Pelvis": (-20, 8, 9, 5, 7, 7), "Chest": (-10, 5, 8), "Neck1": (-14, 0, 9), "Neck2": (-10, 0, 9), "Head": (24, 9, 14), "Jaw": (16, 0, 0), "FArm_L": (10, -26, 16), "FArm_R": (16, -14, 10), "BArm_L": (12, -6, 14), "BArm_R": (12, -2, -14)}, 2.1)
    f.core({"Pelvis": (-24, 0, 0, 0, 4, 15), "Chest": (-14, 0, 0), "Neck1": (-16, 0, 0), "Neck2": (-10, 0, 0), "Head": (50, 0, 0), "Jaw": (8, 0, 0), **both("Vent1", (0, -78, 0)), **both("Vent2", (0, -78, 0)), **both("FArm", (12, -12, 16))}, 1.4)
    return f.out


STEP = dict(stride=120, seconds=3.6)
RESET_SECONDS = 7.5
LOOK = {"Chest": (0.2, 10, 6), "Neck2": (0.4, 18, 10), "Head": (1.0, 32, 22)}
MAPPING = {"FIN_1": parts_of("F", "_R"), "FIN_2": parts_of("F", "_L"), "FIN_3": parts_of("B", "_R"), "FIN_4": parts_of("B", "_L"), "ROCK_ON_THE_RIDGE": ["Head", "Jaw", "Neck1", "Neck2"], "RIDGE_BETWEEN_THE_FINS": ["Pelvis", "Torso", "Chest", *TAIL, "Fork_L", "Fork_R"], "HIDDEN_BEHIND_THE_COLUMNS": [a + n + x for a in "FB" for n in ("Leg1", "Leg2", "Foot", "Grip", "Thumb") for x in ("_L", "_R")], "PILLARS_AND_RIDGE": ["Root"]}
LAMPS = [dict(socket="VentCore", channel="core", color="#69DCE1", range=40, power=5), dict(socket="Head", channel="eye", color="#A978FF", range=24, power=2.5)]
NOTES = {"pose": "Measured with open wings and its paws on level ground. Awake it stands on four pillars of 22 to 29 studs.", "site": "The ridge of basalt columns and the four pillars are props of the site. No storm of the world is changed: wind, dust and the one distant bolt are local."}
FX = {"Dormant": [dict(t=0, kind="mist", socket="Mist", size=16, seconds=8, wide=210, rate=1.3, color="#9A96C4"), dict(t=0, kind="dust", socket="Spiral", size=7, seconds=8, wide=150, rate=0.25, color="#A7A4CC")],
      "Reveal": [dict(t=0, kind="mist", socket="Mist", size=16, seconds=9.5, wide=210, rate=1.3, color="#9A96C4"), dict(t=1.5, kind="bolt", socket="FarSky", size=200, seconds=0.42, color="#CFC6FF")]
      + [dict(t=OPEN[fin], kind="dust", socket=f"FinTop_{fin[0]}{fin[2]}", size=7, seconds=0.9, wide=26, rate=1.6, color="#8F8CB0") for fin in ROW]
      + [dict(t=OPEN[fin] + 0.9, kind="spark", socket=f"SparGlow_{fin[0]}{fin[2]}", size=7, seconds=0.9, wide=30, rate=1.2, color="#7BE6E6") for fin in ROW]
      + [dict(t=6.2, kind="dust", socket="Nest", size=12, seconds=1.8, wide=120, rate=2.0, color="#8F8CB0"), dict(t=10.1, kind="dust", socket="Nest", size=14, seconds=0.9, wide=150, rate=3.0, color="#A7A4CC"), dict(t=11.6, kind="spark", socket="VentCore", size=8, seconds=1.0, wide=16, rate=1.6, color="#7BE6E6")],
      "ActionPreview": [dict(t=0.35, kind="dust", socket="Recovery", size=14, seconds=0.5, wide=120, rate=4, color="#A7A4CC"), dict(t=0.35, kind="spark", socket="SparGlow_FL", size=8, seconds=0.5, wide=30, rate=2, color="#7BE6E6"), dict(t=0.35, kind="spark", socket="SparGlow_FR", size=8, seconds=0.5, wide=30, rate=2, color="#7BE6E6")]}
