"""GT_M01_ANCHOR_GARGOYLE: a guardian of old stone, half cat and half lizard, that holds on with the hook of its tail."""
import math

import numpy as np

from ..beast import Beast, chain, eye, gem, paw, scale_row, taper
from ..forge import Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, both, merge, put

SEED = 112
BACK = 10.5  # the plinth stands behind the place where the creature waits awake
REACH = 1.6
LEGS = {
    "F_L": dict(hip="FUpper_L", knee="FLower_L", ankle="FFoot_L", pole=(0.3, 1, 0)), "F_R": dict(hip="FUpper_R", knee="FLower_R", ankle="FFoot_R", pole=(-0.3, 1, 0)),
    "H_L": dict(hip="HUpper_L", knee="HLower_L", ankle="HFoot_L", pole=(0.3, -1, 0)), "H_R": dict(hip="HUpper_R", knee="HLower_R", ankle="HFoot_R", pole=(-0.3, -1, 0)),
}


def looks():
    def lichen(p, n, c, ao, joint):
        k = smoothstep(0.5, 0.95, n[:, 2]) * smoothstep(0.05, 0.5, noise(p, 0.9, 5, 3))
        return lerp(c, rgb("#8C9A5C") * 0.9, (k * 0.55)[:, None])

    return [
        Look("Ivory", "#DCCDB0", "#5E4C38", "#FFF3DA", "ivory", tile=5.5, ao=1.0, edge=0.75, vary=0.08, paint=lichen),
        Look("Brass", "#CC8A40", "#3E2A14", "#FFE09A", "brass", tile=4, ao=0.9, edge=0.7, vary=0.05, metal=1.0, rough=0.3),
        Look("Dark", "#423D3A", "#171412", "#7E7872", "deepstone", tile=5, ao=0.9, edge=0.4, vary=0.06),
        Look("Glow", "#35C4AE", "#35C4AE", "#35C4AE", None, ao=0, edge=0, vary=0, glow=4.0),
    ]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 2.6, 4.5))
    c.joint("Torso", "Pelvis", (0, 0.5, 4.9))
    c.joint("Neck", "Torso", (0, -2.9, 5.7))
    c.joint("Head", "Neck", (0, -4.5, 6.15))
    c.joint("Jaw", "Head", (0, -4.9, 5.55))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.joint("Ring" + x, "Torso", (s * 2.35, -2.35, 5.0))
        c.joint("FUpper" + x, "Torso", (s * 1.9, -2.4, 5.0))
        c.joint("FLower" + x, "FUpper" + x, (s * 2.35, -1.35, 2.95))
        c.joint("FFoot" + x, "FLower" + x, (s * 2.45, -2.75, 1.05))
        c.joint("HUpper" + x, "Pelvis", (s * 1.45, 3.0, 4.4))
        c.joint("HLower" + x, "HUpper" + x, (s * 1.95, 1.9, 2.75))
        c.joint("HFoot" + x, "HLower" + x, (s * 2.0, 3.65, 1.35))
    tail = [(0, 4.3, 4.6), (0, 5.8, 3.9), (0, 7.3, 3.9), (0, 8.7, 4.8), (0, 9.3, 6.3), (0, 8.9, 7.7)]
    for i in range(5):
        c.joint(f"Tail{i + 1}", "Pelvis" if i == 0 else f"Tail{i}", tail[i])
    c.joint("Hook", "Tail5", tail[5])

    # ---- body: dark core, faceted stone on it
    c.add("Torso", "Dark", gem(k, [((0, 1.4, 4.9), 1.0, 1.0), ((0, -0.8, 4.9), 1.5, 1.35), ((0, -2.9, 5.2), 1.1, 1.1)], 8, 0.1))
    c.add("Pelvis", "Dark", gem(k, [((0, 1.2, 4.75), 0.9, 0.95), ((0, 2.8, 4.5), 1.2, 1.1), ((0, 4.2, 4.5), 0.7, 0.7)], 8, 0.1))
    c.add("Torso", "Ivory", gem(k, [((0, -0.2, 4.5), 1.35, 1.1), ((0, -1.6, 4.45), 1.75, 1.6), ((0, -3.2, 4.9), 1.25, 1.3), ((0, -3.9, 5.3), 0.7, 0.7)], 8, 0.12))  # chest
    c.add("Torso", "Ivory", gem(k, [((0, -3.1, 3.5), 0.5, 0.35), ((0, -2.6, 2.95), 0.55, 0.4), ((0, -1.4, 3.1), 0.5, 0.3)], 6, 0.08))  # keel
    for s, x in ((1, "_L"), (-1, "_R")):
        for i, (y, z, l) in enumerate(((-0.4, 5.35, 2.6), (0.55, 5.15, 2.25), (1.45, 5.0, 1.8))):  # ribs that overlap backwards
            pl = k.plate(l, 0.72 - 0.1 * i, 0.28, 0.24, bend=75, rows=6, edge=0.09)
            c.add("Torso", "Ivory", pl.turn(basis((s * 0.75, 0.25, -0.45), (s * 0.6, 0.1, 0.8))).move((s * 0.55, y, z + 0.55)))
        sh = gem(k, [((s * 1.0, -2.7, 6.15), 0.5, 0.55), ((s * 1.85, -2.5, 5.45), 1.05, 1.35), ((s * 2.2, -2.0, 4.1), 0.75, 1.0)], 8, 0.1, up=(0, 1, 0))
        c.add("Torso", "Ivory", sh)
        hip = gem(k, [((s * 0.55, 2.7, 5.35), 0.6, 0.6), ((s * 1.25, 2.9, 4.75), 0.95, 1.1), ((s * 1.5, 3.0, 4.0), 0.7, 0.9)], 8, 0.1, up=(0, 1, 0))
        c.add("Pelvis", "Ivory", hip)
        # ring of the anchor
        rc = np.array([s * 2.72, -2.35, 5.15])
        sec = [(-0.26, -0.3), (0.16, -0.3), (0.3, 0), (0.16, 0.3), (-0.26, 0.3)]
        tilt = lambda q: q.turn(basis((s, -0.12, 0.05), (0, 0, 1)) if s > 0 else basis((s, -0.12, 0.05), (0, 0, 1))).move(rc)
        c.add("Ring" + x, "Brass", tilt(k.ring(0.98, sec, (20, 340), 22)))
        c.add("Ring" + x, "Dark", tilt(k.ring(0.72, [(-0.5, -0.16), (0.1, -0.16), (0.1, 0.05), (-0.5, 0.05)], sides=18)))
        c.add("Ring" + x, "Glow", tilt(k.ring(0.58, [(-0.1, -0.2), (0.13, -0.2), (0.13, 0.24), (-0.1, 0.24)], sides=18)), part="core")
        # fore leg
        a, b, w = c.at("FUpper" + x), c.at("FLower" + x), c.at("FFoot" + x)
        c.add("FUpper" + x, "Dark", k.ball(0.62, 10, a))
        c.add("FUpper" + x, "Ivory", gem(k, taper(a + (0, 0, -0.1), b, 0.95, 0.62, 1.12, 0.3, 1.25), 7, 0.09, up=(0, 1, 0)))
        c.add("FLower" + x, "Dark", k.ball(0.55, 10, b))
        c.add("FLower" + x, "Ivory", gem(k, taper(b, w, 0.66, 0.5, 1.15, 0.3, 1.1), 7, 0.08, up=(0, 1, 0)))
        spur = k.plate(1.15, 0.34, 0.14, 0.15, bend=14, rows=5, edge=0.05)
        c.add("FLower" + x, "Ivory", spur.turn(basis((s * 0.1, 0.9, 0.62), (0, 0.6, -0.8))).move(b + (0, 0.25, -0.3)))
        cuff = k.ring(0.52, [(-0.05, -0.42), (0.18, -0.46), (0.3, -0.22), (0.2, 0.0), (0.3, 0.24), (0.18, 0.46), (-0.05, 0.42)], sides=10, axis="y").turn(basis(w - b, (0, 1, 0))).move(lerp(b, w, 0.8))
        c.add("FLower" + x, "Brass", cuff)
        c.add("FFoot" + x, "Dark", k.ball(0.42, 8, w))
        body, toes, claws = paw(k, (w[0], w[1] - 0.45, 0), 1.25, 4, 30, 0.42)
        c.add("FFoot" + x, "Ivory", body, *toes)
        c.add("FFoot" + x, "Ivory", *claws, col=rgb("#7B6A52"), until=1)
        # hind leg
        a, b, w = c.at("HUpper" + x), c.at("HLower" + x), c.at("HFoot" + x)
        c.add("HUpper" + x, "Ivory", gem(k, taper(a + (0, 0.15, 0.1), b, 1.02, 0.58, 1.15, 0.32, 1.35), 8, 0.1, up=(0, 1, 0)))
        knee = k.plate(1.2, 0.5, 0.2, 0.2, bend=30, rows=5, edge=0.06)
        c.add("HUpper" + x, "Ivory", knee.turn(basis((0, 0.25, 1), (0, -1, 0.2))).move(b + (0, -0.5, -0.2)))
        c.add("HLower" + x, "Dark", k.ball(0.52, 10, b))
        c.add("HLower" + x, "Ivory", gem(k, taper(b, w, 0.6, 0.38, 1.1, 0.25, 1.15), 7, 0.07, up=(0, 1, 0)))
        c.add("HFoot" + x, "Dark", k.ball(0.38, 8, w))
        g = np.array([w[0], w[1] - 0.75, 0.0])
        c.add("HFoot" + x, "Ivory", gem(k, [(w + (0, 0.15, 0.1), 0.36, 0.34), (lerp(w, g, 0.5) + (0, 0, 0.2), 0.42, 0.4), (g + (0, 0, 0.45), 0.5, 0.4)], 7, 0.06, up=(0, 1, 0)))
        cuff = k.ring(0.38, [(-0.05, -0.3), (0.16, -0.34), (0.25, 0), (0.16, 0.34), (-0.05, 0.3)], sides=10, axis="y").turn(basis(g + (0, 0, 0.5) - w, (0, 1, 0))).move(lerp(w, g + (0, 0, 0.5), 0.4))
        c.add("HFoot" + x, "Brass", cuff)
        body, toes, claws = paw(k, g, 1.1, 4, 28, 0.4)
        c.add("HFoot" + x, "Ivory", body, *toes)
        c.add("HFoot" + x, "Ivory", *claws, col=rgb("#7B6A52"), until=1)
        c.proxy("FLeg" + x, "FLower" + x, (s * 2.4, -2.2, 2.2), (1.3, 2.0, 3.2))
        c.proxy("HLeg" + x, "HLower" + x, (s * 2.0, 2.8, 2.0), (1.3, 2.4, 3.2))
        c.proxy("Foot_F" + x, "FFoot" + x, (w[0] * 1.2, -3.4, 0.5), (1.8, 2.4, 1.0))
        c.proxy("Foot_H" + x, "HFoot" + x, (w[0], 2.6, 0.5), (1.6, 2.2, 1.0))
    # ---- neck and crest: blades of stone from the brow to the hips
    nk, hd = c.at("Neck"), c.at("Head")
    c.add("Neck", "Ivory", gem(k, [(nk + (0, 0.5, -0.1), 0.95, 1.0), (lerp(nk, hd, 0.5) + (0, 0, 0.05), 0.92, 0.95), (hd + (0, 0.1, 0.05), 0.7, 0.72)], 8, 0.09))
    for j, pts in (("Neck", [((0, -4.15, 6.95), 1.5, 62), ((0, -3.3, 6.75), 1.9, 52)]), ("Torso", [((0, -2.5, 6.45), 2.15, 44), ((0, -1.4, 6.2), 2.0, 36), ((0, -0.3, 6.0), 1.75, 30), ((0, 0.75, 5.8), 1.5, 26)]), ("Pelvis", [((0, 1.8, 5.5), 1.35, 24), ((0, 2.8, 5.35), 1.15, 20), ((0, 3.6, 5.1), 1.0, 12)])):
        for p, l, a in pts:
            for s in (0, 1, -1):
                if s and l < 1.3:
                    continue
                q = k.plate(l * (1.08 if s == 0 else 0.78), lambda t, g=(0.78 if s == 0 else 0.56): g * (0.62 + 0.7 * math.sin(math.pi * min(1, t * 1.1))) * max(0.03, 1 - t ** 2.2) ** 0.8, 0.3, 0.26, bend=-16, rows=4, edge=0.08)
                r = math.radians(a)
                c.add(j, "Ivory", q.turn(basis((s * 0.34, math.cos(r), math.sin(r)), (s * 0.5, -math.sin(r), math.cos(r)))).move(arr(p) + (s * 0.5, 0.1, -0.12 * abs(s))), until=2 if s == 0 else 1)
    # ---- head: a beak of stone, two swept horns, eyes in a V
    o = hd
    skull = k.stone([o + q for q in [(-0.85, 0.35, 0.05), (0.85, 0.35, 0.05), (-0.95, -0.35, 0.55), (0.95, -0.35, 0.55), (-0.5, 0.2, 0.95), (0.5, 0.2, 0.95), (0, -0.7, 1.05), (-0.62, -1.2, 0.35), (0.62, -1.2, 0.35), (0, -1.9, 0.18), (-0.28, -2.05, -0.28), (0.28, -2.05, -0.28), (-0.72, -0.9, -0.3), (0.72, -0.9, -0.3), (-0.6, 0.3, -0.45), (0.6, 0.3, -0.45)]], 0.1)
    c.add("Head", "Ivory", skull)
    brow = k.plate(2.3, lambda t: 0.5 * (1 - t) ** 0.5 + 0.1 * math.sin(math.pi * t) + 0.03, 0.2, 0.2, bend=34, rows=6, edge=0.06)
    c.add("Head", "Ivory", brow.turn(basis((0, -1, 0.02), (0, 0.1, 1))).move(o + (0, 0.05, 1.05)))
    for s in (1, -1):
        cheek = k.plate(1.9, 0.5, 0.2, 0.2, bend=-18, rows=6, edge=0.07)
        c.add("Head", "Ivory", cheek.turn(basis((s * 0.55, 0.85, -0.12), (s * 0.8, -0.5, 0.3))).move(o + (s * 0.62, -0.95, 0.0)))
        horn = k.plate(2.5, lambda t: 0.44 * (1 - t ** 1.6) + 0.03, 0.22, 0.24, bend=-28, rows=7, edge=0.07)
        c.add("Head", "Ivory", horn.turn(basis((s * 0.35, 0.85, 0.5), (s * 0.5, -0.4, 0.8))).move(o + (s * 0.62, -0.25, 0.75)))
        ear = k.plate(1.5, lambda t: 0.3 * (1 - t ** 1.6) + 0.03, 0.14, 0.16, bend=-20, rows=5, edge=0.05)
        c.add("Head", "Ivory", ear.turn(basis((s * 0.75, 0.75, 0.1), (s * 0.3, -0.3, 0.9))).move(o + (s * 0.85, -0.1, 0.3)), until=1)
        c.add("Head", "Dark", k.stone([o + (s * a, b, z) for a, b, z in ((0.3, -1.55, 0.1), (0.78, -0.85, 0.5), (0.82, -0.75, 0.15), (0.45, -1.5, -0.2), (0.6, -0.8, 0.0))], 0.03), until=1)
        c.add("Head", "Glow", k.stone([o + (s * a, b, z) for a, b, z in ((0.2, -1.78, 0.14), (0.24, -1.82, -0.06), (0.9, -0.82, 0.55), (0.86, -0.95, 0.24), (0.5, -1.2, 0.2), (0.5, -1.35, 0.35))], 0.0), part="eye")
    c.add("Head", "Brass", k.stone([o + q for q in ((0, -1.45, 0.72), (-0.16, -1.1, 0.95), (0.16, -1.1, 0.95), (0, -0.75, 1.24), (0, -1.05, 1.16))], 0.03), until=1)
    c.add("Head", "Dark", gem(k, [(o + (0, 0.1, -0.3), 0.45, 0.3), (o + (0, -1.5, -0.35), 0.3, 0.16)], 6, 0.03))
    jw = c.at("Jaw")
    c.add("Jaw", "Ivory", k.stone([o + q for q in [(-0.55, 0.0, -0.45), (0.55, 0.0, -0.45), (-0.6, -0.9, -0.42), (0.6, -0.9, -0.42), (-0.22, -1.75, -0.42), (0.22, -1.75, -0.42), (0, -1.6, -0.95), (-0.3, -0.5, -0.95), (0.3, -0.5, -0.95)]], 0.07))
    c.add("Jaw", "Glow", k.stone([o + q for q in [(-0.3, -0.5, -0.4), (0.3, -0.5, -0.4), (-0.12, -1.55, -0.38), (0.12, -1.55, -0.38), (0, -1.0, -0.3)]], 0), part="core", until=1)
    # ---- tail
    r = [0.95, 0.82, 0.7, 0.6, 0.5, 0.42]
    for i, st in enumerate(chain(k, tail, r, 7, 0.07)):
        c.add(f"Tail{i + 1}", "Ivory", st)
        c.add(f"Tail{i + 1}", "Dark", k.ball(r[i] * 0.72, 8, tail[i]), until=1)
        d = unit(arr(tail[i + 1]) - arr(tail[i]))
        up = unit(np.cross((1, 0, 0), d)) * (1 if i < 9 else -1)
        sp = k.plate(1.0 - 0.07 * i, 0.34 - 0.03 * i, 0.14, 0.13, bend=-10, rows=4, edge=0.04)
        c.add(f"Tail{i + 1}", "Ivory", sp.turn(basis(d * 0.85 + up * 0.5, up)).move(arr(tail[i]) + d * 0.25 + up * r[i] * 0.85), until=1)
    h = arr(tail[5])
    hook = curve([h + q for q in ((0, 0.0, -0.1), (0, -0.45, 0.75), (0, -1.5, 1.15), (0, -2.75, 0.75), (0, -3.5, -0.35))], 4)
    n = len(hook)
    c.add("Hook", "Brass", k.sweep(hook, lambda t: [(-0.46 * hook_w(t), 0.0), (-0.12 * hook_w(t), -0.62 * hook_w(t)), (0.12 * hook_w(t), -0.62 * hook_w(t)), (0.46 * hook_w(t), 0.0), (0.13 * hook_w(t), 0.56 * hook_w(t)), (-0.13 * hook_w(t), 0.56 * hook_w(t))], angle=28))
    c.add("Hook", "Brass", k.blade([h + (0, 0.1, 0.35), h + (0, 0.75, 0.65), h + (0, 1.25, 1.35)], [0.3, 0.22, 0.02], 0.7), k.blade([h + (0, -0.5, 0.35), h + (0, -0.75, -0.25), h + (0, -0.6, -0.8)], [0.25, 0.2, 0.02], 0.7))
    c.add("Hook", "Dark", k.ball(0.46, 8, h))
    # ---- asleep: the plinth, which stays
    c.add("Root", "Ivory", k.box((8.4, 12.6, 1.3), 0.14, (0, BACK + 0.6, 0)), k.box((7.3, 11.4, 1.1), 0.14, (0, BACK + 0.6, 1.3)), dormant=True, part="plinth")
    c.add("Root", "Brass", k.box((7.5, 11.6, 0.22), 0.05, (0, BACK + 0.6, 1.95)), dormant=True, part="plinth", until=1)
    c.socket("Head", "Head", o + (0, -1.9, 0.1))
    c.socket("CoreExpose", "Torso", (0, -2.35, 5.0))
    c.socket("Ring_L", "Ring_L", (2.9, -2.35, 5.15), (1, 0, 0))
    c.socket("Ring_R", "Ring_R", (-2.9, -2.35, 5.15), (-1, 0, 0))
    c.socket("TailHook", "Hook", h + (0, -3.4, -0.2))
    c.socket("FootFL", "FFoot_L", (2.45, -3.4, 0))
    c.socket("FootFR", "FFoot_R", (-2.45, -3.4, 0))
    c.socket("FootHL", "HFoot_L", (2.0, 2.6, 0))
    c.socket("FootHR", "HFoot_R", (-2.0, 2.6, 0))
    c.socket("SpawnDust", "Root", (0, BACK, 2.5))
    c.proxy("Body", "Torso", (0, -0.6, 4.9), (4.4, 6.4, 3.2))
    c.proxy("Hips", "Pelvis", (0, 3.0, 4.6), (3.6, 3.2, 2.6))
    c.proxy("Head", "Head", o + (0, -0.9, 0.2), (2.0, 3.0, 1.9))
    c.proxy("Tail", "Tail3", (0, 8.0, 4.4), (1.4, 4.0, 2.2))


def hook_w(t):
    return max(0.05, (1 - t ** 1.7) * 1.05 + 0.12 * math.sin(math.pi * t))


VIEWS = {"close": ((7.5, -13, 5.5), (0, -1.6, 4.3), 45, None), "sleep": ((17, -14, 7), (0, 6, 4.0), 42, None)}
AVATAR = (-6.5, 0.5, 0)
TOP = 2.4  # the plinth

READY = merge({"Pelvis": (0, 0, 0, 0, 0, -0.35), "Torso": (4, 0, 0), "Neck": (8, 0, 0), "Head": (-6, 0, 0), "Jaw": (0, 0, 0), "Tail1": (4, 0, 0)})
STANCE = {"F_L": ((0.25, -0.5, 0), (0, 0, 8)), "F_R": ((-0.25, 0.35, 0), (0, 0, -8)), "H_L": ((0.25, 0.3, 0), (0, 0, 8)), "H_R": ((-0.25, -0.5, 0), (0, 0, -8))}


def clips(rig):
    sleep = {"Pelvis": (4, 0, -14, 0.5, 0.4 + BACK, -2.05 + TOP), "Torso": (-10, 0, -20), "Neck": (26, 0, -34), "Head": (4, 10, -30), "Jaw": (-3, 0, 0),
             "Tail1": (6, 0, 44), "Tail2": (20, 0, 44), "Tail3": (14, -8, 46), "Tail4": (-14, -24, 40), "Tail5": (-20, -20, 30), "Hook": (-10, -30, 14)}
    at = lambda leg, x, y, z: tuple(arr((x, y + BACK, z)) - rig.rest(leg))
    den = {"F_L": (at("F_L", 2.35, -3.0, TOP + 0.95), (0, 0, 6)), "F_R": (at("F_R", -1.9, -3.5, TOP + 0.95), (0, 0, -6)), "H_L": (at("H_L", 2.6, 2.6, TOP + 1.3), (0, 0, 16)), "H_R": (at("H_R", -1.9, 3.2, TOP + 1.3), (0, 0, -10))}
    b = Beast(rig, 6.0, READY, STANCE, sleep, den, tail=["Tail1", "Tail2", "Tail3", "Tail4", "Tail5"], jaw="Jaw")
    b.dormant(6, 0.3)

    # 4.6 s: the sculpture turns its head, puts one fore paw down, uncurls its tail, and waits
    c = b.asleep("Reveal", 4.6)
    up = merge(sleep, {"Pelvis": (2, 0, -8, 0.3, 0.3 + BACK, TOP - 0.9), "Torso": (-4, 0, -8)})
    c.key(0.35, "Head", r=sleep["Head"]).key(0.95, "Head", r=(-4, 4, 22), ease="heavy").key(0.3, "Neck", r=sleep["Neck"]).key(1.15, "Neck", r=(4, 0, 10), ease="heavy")
    c.light(0.45, "eye", 0).light(0.62, "eye", 1.3).light(1.2, "eye", 1).light(0.3, "seam", 0.1).light(1.0, "core", 0).light(1.9, "core", 1.1).light(4.6, "core", 1)
    c.key(0.9, "Pelvis", r=sleep["Pelvis"][:3], p=sleep["Pelvis"][3:]).key(1.6, "Pelvis", r=up["Pelvis"][:3], p=up["Pelvis"][3:], ease="heavy")
    c.key(0.9, "Torso", r=sleep["Torso"]).key(1.7, "Torso", r=(10, 0, -4), ease="heavy")
    # first the fore paw on the ground, then the other, then the hind legs follow
    # first one fore paw on the ground, then the other; the hind legs jump down, and two steps bring it forward
    walk = [("F_L", 1.15, 1.85, 2.2, 1.6), ("F_R", 1.8, 2.35, 0.4, 1.4), ("H_L", 2.15, 2.75, 3.4, 2.1), ("F_L", 2.5, 2.95, -0.8, 0.9), ("H_R", 2.45, 3.05, 2.2, 2.1), ("F_R", 2.95, 3.4, -0.2, 0.8), ("H_L", 3.1, 3.55, 0.2, 0.9), ("F_L", 3.4, 3.85, -0.5, 0.6), ("H_R", 3.5, 3.95, -0.5, 0.8), ("F_R", 3.85, 4.2, 0.35, 0.4), ("H_L", 3.95, 4.3, 0.3, 0.4)]
    for leg, t0, t1, y, lift in walk:
        side = 1 if leg.endswith("L") else -1
        c.step(t0, t1, leg, (side * 0.25, y, 0), lift, (0, 0, side * 8), 16)
    c.key(1.75, "Pelvis", r=(10, 0, -5), p=(0.3, BACK - 2.0, TOP - 0.7), ease="io").key(2.25, "Pelvis", r=(20, 0, -3), p=(0.2, 6.2, TOP - 1.1), ease="io").key(2.25, "Neck", r=(-12, 0, 6)).key(2.25, "Head", r=(-12, 0, 10))
    c.key(2.8, "Pelvis", r=(8, 0, 2), p=(0, 3.0, 0.0), ease="io").key(2.45, "Torso", r=(-10, 0, 0)).key(3.0, "Torso", r=(6, 0, 0)).key(3.15, "Pelvis", r=(-4, 0, 0), p=(0, 1.4, -0.9), ease="land").key(3.7, "Pelvis", r=(2, 0, -2), p=(0, 0.2, -0.3))
    c.key(4.4, "Pelvis", r=READY["Pelvis"][:3], p=READY["Pelvis"][3:], ease="heavy").key(4.3, "Torso", r=READY["Torso"]).key(3.3, "Neck", r=(4, 0, -6)).key(4.5, "Neck", r=READY["Neck"], ease="heavy").key(3.3, "Head", r=(2, 0, -8)).key(4.5, "Head", r=READY["Head"], ease="heavy")
    for i, j in enumerate(b.tail + ("Hook",)):
        c.key(1.5 + 0.12 * i, j, r=sleep[j]).key(2.5 + 0.16 * i, j, r=tuple(-0.2 * v for v in sleep[j]), ease="heavy").key(3.3 + 0.16 * i, j, r=READY.get(j, (0, 0, 0)), ease="io")
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (0.6, "EYE_REVEAL"), (1.15, "PART_RELEASE"), (1.85, "FOOT_F_L"), (3.05, "ASSEMBLED"), (4.5, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    b.idle(6, 1.0, 1.0)
    b.look(5)
    global STEP
    STEP = b.walk({"H_L": 0.0, "F_R": 0.06, "H_R": 0.5, "F_L": 0.56}, 2.9, 0.95, 0.9, 0.56, 20, twist=1.2, drop=0.15)
    # the hook: it turns on its fore paws and lets the tail strike over its shoulder
    b.strike({"Pelvis": (-6, 0, 20, 0, 0.5, -0.9), "Torso": (-6, 0, 14), "Neck": (18, 0, 10), "Head": (-8, 0, 8), "Jaw": (14, 0, 0), "Tail1": (18, 0, -14), "Tail2": (20, 0, -10), "Tail3": (6, 0, 0), "Tail4": (-10, 0, 0), "Hook": (-20, 0, 0)},
             {"Pelvis": (12, 0, -14, 0, -0.8, -0.5), "Torso": (8, 0, -8), "Neck": (4, 0, -4), "Head": (-10, 0, 0), "Jaw": (18, 0, 0), "Tail1": (52, 0, 0), "Tail2": (40, 0, 0), "Tail3": (24, 0, 0), "Tail4": (-6, 0, 0), "Tail5": (-18, 0, 0), "Hook": (-10, 0, 0)},
             feet={"H_L": ((0.9, 0.6, 0), (0, 0, 14)), "H_R": ((-0.9, 0.2, 0), (0, 0, -14))}, t=(0.9, 0.3, 1.1), late={"Tail3": 0.03, "Tail4": 0.05, "Hook": 0.07})
    b.stagger({"Pelvis": (-4, 8, 10, 0.5, 0.5, -0.7), "Torso": (-10, 6, 12), "Neck": (-14, 0, 16), "Head": (-12, 10, 12), "Jaw": (16, 0, 0)})
    return b.out


STEP = dict(stride=2.9 / 0.56, seconds=0.95)
RESET_SECONDS = 3.2
LOOK = {"Torso": (0.25, 14, 4), "Neck": (0.5, 26, 14), "Head": (1.0, 34, 20)}
MAPPING = {"SCULPTURE": ["Pelvis", "Torso", "Neck", "Head", "Jaw", "FUpper_L", "FLower_L", "FFoot_L", "FUpper_R", "FLower_R", "FFoot_R", "HUpper_L", "HLower_L", "HFoot_L", "HUpper_R", "HLower_R", "HFoot_R", "Tail1", "Tail2", "Tail3", "Tail4", "Tail5", "Hook"], "PLINTH": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#5FE8D6", range=10, power=1.2), dict(socket="Head", channel="eye", color="#5FE8D6", range=6, power=0.8)]
FX = {"Reveal": [dict(t=1.15, kind="dust", socket="SpawnDust", size=1.6, seconds=0.9, wide=6, rate=0.8), dict(t=1.9, kind="dust", socket="FootFL", size=1.5, seconds=0.25, rate=2), dict(t=2.55, kind="dust", socket="FootFR", size=1.5, seconds=0.25, rate=2), dict(t=3.0, kind="dust", socket="FootHL", size=1.4, seconds=0.3, rate=2)],
      "ActionPreview": [dict(t=0.24, kind="spark", socket="TailHook", size=1.6, seconds=0.25, rate=3)]}
