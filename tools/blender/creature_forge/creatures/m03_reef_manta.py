"""GT_M03_REEF_MANTA: a leaf of coral draped over a stone arch. The leaf folds its tips, lets go, and glides."""
import math

import numpy as np

from ..beast import gem
from ..forge import arr, basis, curve, euler, join, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, both, merge
from ..reef import coral, fan, looks as reef_looks, sea, shell, sponge, table
from ..wings import Flyer, along, line, mantle

SEED = 331
REACH = 2.0
LEGS = {}
Z, SPAN = 6.4, 12.4
BACK, HIGH = 9.5, 11.2  # the arch: behind the place where it floats awake
lead = line([(0, -4.6), (0.12, -4.0), (0.3, -2.9), (0.55, -1.7), (0.8, 0.6), (1, 3.9)])
trail = line([(0, 4.6), (0.14, 4.2), (0.3, 4.9), (0.42, 3.4), (0.58, 4.3), (0.7, 3.2), (0.84, 4.3), (0.93, 3.9), (1, 4.3)])


def height(a, s):
    return Z + 1.0 * math.sin(math.pi * min(1, a * 1.05)) + 1.5 * a ** 3 - 0.9 * s * (1 - a) ** 2 + 0.22 * math.sin(a * 11) * s * s


def thick(a, s):
    return lerp(1.5, 0.16, min(1, a * 1.5) ** 0.6) * math.sin(math.pi * min(1, 0.06 + s * 0.94)) ** 0.7 + 0.05


def looks():
    return reef_looks(3.6, 0.3)


CHAIN = [("Torso", 0), ("Fin1", 2.4), ("Fin2", 6.0), ("Fin3", 9.3)]


def hang(ch):
    pos = along(ch, lambda p: abs(p[0]), CHAIN, 1.1)
    pos.w = [[(j if j == "Torso" else j + ("_L" if v[0] >= 0 else "_R"), q) for j, q in w] for v, w in zip(pos.v, pos.w)]
    return pos


def on_wing(a, s, side, lift=0.0):
    return arr((side * a * SPAN, lerp(lead(a), trail(a), s), height(a, s) + thick(a, s) / 2 + lift))


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 0.8, Z))
    c.joint("Torso", "Pelvis", (0, -0.4, Z))
    c.joint("Head", "Torso", (0, -2.6, Z + 0.1))
    for s, x in ((1, "_L"), (-1, "_R")):
        for i, d in ((1, 2.4), (2, 6.0), (3, 9.3)):
            c.joint(f"Fin{i}{x}", "Torso" if i == 1 else f"Fin{i - 1}{x}", (s * d, 0.4 * i, height(d / SPAN, 0.5)))
        c.joint("Horn" + x, "Torso", (s * 1.25, 0.2, Z + 0.9))
    c.joint("Tail1", "Pelvis", (0, 4.0, Z - 0.5))
    c.joint("Tail2", "Tail1", (0, 7.0, Z - 0.7))
    c.joint("Tail3", "Tail2", (0, 9.6, Z - 0.5))

    web = mantle(k, SPAN, lead, trail, height, thick, 10, 36)
    a = np.clip(np.abs(web.v[:, 0]) / SPAN, 0, 1)
    d = np.array([(p[1] - lead(q)) / max(0.3, trail(q) - lead(q)) for p, q in zip(web.v, a)])
    web.tint = arr([lerp(sea(0.38 + 0.25 * y + 0.06 * math.sin(p[0] * 2.3)), sea(0.10 + 0.3 * y), float(smoothstep(0.72, 1.0, x))) for p, x, y in zip(web.v, a, d)])
    c.add("Torso", "Fin", hang(web))
    # ribs of ivory that fork towards the border, like veins of a leaf
    for s in (1, -1):
        def rib(pts, r0, r1, until=2):
            p = [on_wing(a, q, s, -0.02) for a, q in pts]
            c.add("Torso", "Coral", hang(k.tube(curve(p, k.n(4, 1)), np.linspace(r0, r1, len(curve(p, k.n(4, 1)))), 6, smooth=False, squash=0.75, knobs=0.18)), until=until)
        rib([(0.06, 0.22), (0.22, 0.12), (0.42, 0.10), (0.66, 0.10), (0.88, 0.12), (0.99, 0.3)], 0.62, 0.10)
        for (a0, q0), (a1, q1), (a2, q2), r in (((0.16, 0.16), (0.24, 0.45), (0.28, 0.93), 0.36), ((0.32, 0.12), (0.42, 0.5), (0.55, 0.95), 0.34), ((0.52, 0.12), (0.62, 0.5), (0.72, 0.9), 0.27), ((0.70, 0.12), (0.79, 0.45), (0.86, 0.92), 0.22)):
            rib([(a0, q0), (a1, q1), (a2, q2)], r, 0.07)
            rib([(lerp(a0, a1, 0.7), lerp(q0, q1, 0.7)), (a1 + 0.07, q1 + 0.12), (a2 + 0.09, q2 - 0.12)], r * 0.6, 0.05, 1)
            rib([(a1, q1), (a1 - 0.03, q1 + 0.2), (a2 - 0.10, q2 - 0.10)], r * 0.5, 0.05, 1)
        # the edge of light, only where the wing is thinnest
        edge = [on_wing(q, 1.0, s, -0.02) for q in np.linspace(0.55, 1.0, k.n(14, 5))]
        c.add("Torso", "Glow", hang(k.tube(edge, 0.05, 4, smooth=False)), part="seam", until=1)
    # body: shells in rows from the brow to the tail
    c.add("Torso", "Hide", gem(k, [((0, -3.0, Z + 0.2), 1.5, 0.9), ((0, -0.8, Z + 0.35), 2.2, 1.35), ((0, 2.0, Z + 0.1), 1.7, 1.1), ((0, 4.6, Z - 0.45), 0.7, 0.6)], 9, 0.1))
    for y, x, l, h, look in ((-1.9, 0, 3.0, 1.25, "Coral"), (-0.4, 0.95, 2.7, 1.0, "Reef"), (-0.4, -0.95, 2.7, 1.0, "Reef"), (0.7, 0, 2.9, 1.1, "Coral"), (2.0, 0.6, 2.2, 0.75, "Reef"), (2.0, -0.6, 2.2, 0.75, "Reef"), (3.0, 0, 2.2, 0.7, "Coral")):
        c.add("Torso" if y < 1.5 else "Pelvis", look, shell(k, l, h, 0.35, 0.16, 16, 0.06, 4, 4, 6).turn(basis((x * 0.18, 1, 0.16), (x * 0.3, -0.16, 1))).move((x, y, Z + 1.45 - 0.14 * max(0, y + 0.5) - 0.18 * abs(x))))
    # the mask: a beak that points down, two eyes beside it
    o = arr((0, -3.4, Z + 0.45))
    c.add("Head", "Coral", k.stone([o + p for p in ((0, 1.6, 1.15), (0.95, 0.8, 0.75), (-0.95, 0.8, 0.75), (0.75, -1.1, 0.25), (-0.75, -1.1, 0.25), (0, -2.0, -0.35), (0, -2.3, -1.15), (0, -0.4, -0.9), (0, -1.2, 0.62))], 0.08))
    for s in (1, -1):
        c.add("Head", "Coral", shell(k, 3.3, 0.95, 0.3, 0.2, 20, 0.05, 3, 4, 6, 46).turn(basis((s * 0.9, 0.5, 0.28), (-s * 0.2, -0.5, 1))).move(o + (s * 0.55, -0.9, 0.5)))
        c.add("Head", "Reef", k.blade([o + (s * 0.9, -0.3, -0.2), o + (s * 1.5, -1.9, -0.7), o + (s * 1.1, -3.1, -1.9)], [0.6, 0.55, 0.06], 0.4, 5))
        e = o + arr((s * 1.22, -0.82, 0.02))
        m = basis(unit((s * 0.72, -0.7, 0.05)), (0, 0, 1))
        rim = [(-0.50, 0.05), (-0.15, 0.27), (0.35, 0.18), (0.55, -0.12), (0.1, -0.24)]
        c.add("Head", "Deep", k.stone([e + m @ arr((-s * x * 1.35, t, z * 1.6)) for x, z in rim for t in (-0.4, 0.05)], 0.02))
        c.add("Head", "Glow", k.stone([e + m @ arr((-s * x, t, z)) for x, z in rim for t in (-0.2, 0.13)], 0), part="eye")
        # antlers of rose coral, laid back like sails
        b = c.at("Horn" + ("_L" if s > 0 else "_R"))
        c.add("Horn" + ("_L" if s > 0 else "_R"), "Rose", coral(k, b - (0, 0, 0.35), (s * 0.28, 0.42, 1), 5.0, 0.36, 3, (s * 0.5, -1, 0.2), 32, 3 if k.lod == 0 else 2, 7, 0.25))
        # vents under the belly
        for i in range(3):
            c.add("Torso", "Glow", k.blade([(s * 0.5, -1.6 + i * 0.9, Z - 0.86), (s * 1.1, -1.3 + i * 0.9, Z - 0.80), (s * 1.6, -0.9 + i * 0.9, Z - 0.62)], [0.10, 0.14, 0.03], 0.6, 4), part="core", until=1)
    # ---- tail: a stalk with three pairs of leaves
    links = [("Pelvis", 0), ("Tail1", 4.2), ("Tail2", 7.0), ("Tail3", 9.6)]
    stalk = curve([(0, 3.6, Z - 0.35), (0, 6, Z - 0.7), (0, 8.4, Z - 0.65), (0, 10.6, Z - 0.3), (0, 12.4, Z + 0.2)], k.n(4, 1))
    c.add("Pelvis", "Hide", along(k.tube(stalk, np.linspace(0.62, 0.07, len(stalk)), 7, smooth=False), lambda p: p[1], links, 0.9))
    for y, l, sp in ((6.2, 2.6, 1.0), (8.6, 3.0, 1.1), (10.6, 3.6, 1.0)):
        z = float(np.interp(y, stalk[:, 1], stalk[:, 2]))
        for s in (1, -1):
            r0 = [(0, y, z), (0, y + 0.5, z)]
            ends = [(s * 0.9 * sp, y + l * 0.45, z + 0.2), (s * 1.25 * sp, y + l * 0.8, z + 0.25), (s * 0.5, y + l * 1.25, z + 0.35), (s * 0.05, y + l, z + 0.1)]
            w, ribs = fan(k, r0, ends, 0.10, 4, 4, 2, 0.05, (0, 0, 1), 0.06, (0.3, 1.0), 0.06)
            for q in [w] + ribs:
                c.add("Pelvis", "Fin", along(q, lambda p: p[1], links, 0.9))
    # ---- asleep: the arch and its garden
    grey = rgb("#5B7F8C")
    n = 11
    for i in range(n):
        g = math.pi * i / (n - 1)
        r = 1.9 - 0.5 * math.sin(g)
        p = arr((math.cos(g) * 6.6, BACK + 0.4 * math.sin(i * 2.0), math.sin(g) * 8.6 + 0.4))
        c.add("Root", "Reef", k.rock((r * k.u(2.3, 2.9), r * k.u(2.2, 2.8), r * k.u(2.3, 2.9)), 0.14, 16, p).roughen(0.16, 0.5, i), dormant=True, part="arch", col=grey)
    for i, (x, y, z, kind, look, size) in enumerate(((8.0, BACK - 1.5, 0, "coral", "Rose", 4.5), (-8.4, BACK - 1.2, 0, "table", "Rose", 2.4), (-6.0, BACK - 3.0, 0, "sponge", "Coral", 2.2), (5.0, BACK - 3.0, 0, "table", "Coral", 1.7), (9.4, BACK + 1, 0, "sponge", "Lapis", 2.4), (-9.6, BACK + 1, 0, "coral", "Coral", 4.0), (7.4, BACK - 1.0, 5.2, "table", "Coral", 1.5), (-7.3, BACK - 1.0, 4.6, "table", "Lapis", 1.6), (-3.4, BACK + 1.6, 8.6, "coral", "Coral", 2.6), (3.9, BACK + 1.7, 8.4, "coral", "Lapis", 2.8))):
        p = arr((x, y, z))
        out = unit((x * 0.12, -0.4, 1)) if z == 0 else unit((x * 0.3, -0.6, 0.8))
        g = coral(k, p, out, size, size * 0.075, 2) if kind == "coral" else table(k, p + out * size * 0.45, out, size) if kind == "table" else sponge(k, p, out, size)
        c.add("Root", look, g, dormant=True, part="arch", until=2 if i < 5 else 1)
    # leaves of a true coral beside it: the false one is the third
    for s, z, t in ((1, 6.4, 0.9), (-1, 6.0, -0.9)):
        b = arr((s * 5.9, BACK - 1.6, z))
        w, ribs = fan(k, [b + (0, 0, 0.3), b - (0, 0, 0.3)], [b + (s * 1.2, -1.8, 2.4), b + (s * 3.4, -1.9, 1.4), b + (s * 4.1, -1.4, -0.8), b + (s * 2.6, -1.0, -2.6)], 0.14, 6, 5, 2, 0.06, (s * 0.2, -1, 0.3), 0.10)
        c.add("Root", "Fin", w, *ribs, dormant=True, part="arch")
    c.socket("Head", "Head", o + (0, -1, 0))
    c.socket("CoreExpose", "Torso", (0, -0.7, Z - 0.9), (0, 0, -1))
    c.socket("FinTip_L", "Fin3_L", (SPAN, 4, height(1, 0.8)))
    c.socket("FinTip_R", "Fin3_R", (-SPAN, 4, height(1, 0.8)))
    c.socket("TailTip", "Tail3", (0, 13.5, Z + 0.4), (0, 1, 0))
    c.socket("SpawnDust", "Root", (0, BACK, HIGH - 1))
    c.proxy("Body", "Torso", (0, 0.2, Z + 0.2), (5.0, 9.4, 2.8))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.proxy("Fin" + x, "Fin2" + x, (s * 7.2, 1.2, Z + 1.1), (8.0, 6.4, 0.9))
    c.proxy("Tail", "Tail2", (0, 8.6, Z - 0.5), (1.2, 8.0, 1.0))


VIEWS = {"sleep": ((12, -24, 7), (0, 4, 7.2), 36, None), "close": ((7, -15, 8.6), (0, -1, 6.6), 40, None), "top": ((3, -14, 24), (0, 1, 6), 36, None)}
AVATAR = (-8, -4, 0)
READY = merge({"Pelvis": (-8, 0, 0), "Head": (6, 0, 0), "Tail1": (8, 0, 0), "Tail2": (6, 0, 0), "Tail3": (6, 0, 0)}, both("Fin1", (0, -3, 0)), both("Fin2", (0, 3, 0)), both("Fin3", (0, 8, 0)))
FINS = [("Fin1", 1.0, 0.0), ("Fin2", 0.9, 0.11), ("Fin3", 0.9, 0.23)]
SLEEP = merge({"Pelvis": (34, 0, 0, 0, BACK - 1.9, HIGH - Z - 0.3), "Torso": (4, 0, 0), "Head": (10, 0, 0), "Tail1": (-46, 0, 0), "Tail2": (-36, 0, 6), "Tail3": (-20, 0, 8)}, both("Fin1", (0, 30, -4)), both("Fin2", (0, 30, -6)), both("Fin3", (0, 12, -4)))


def clips(rig):
    f = Flyer(rig, 9, READY, SLEEP, FINS, beat=17, spine=("Pelvis", "Torso", "Head"), tail=("Tail1", "Tail2", "Tail3"), dim=0.12, lag=(22, 6, 0.9))
    sway = lambda t, w, a: merge({"Tail2": (a * 2 * math.sin(w * t), 0, a * 3 * math.sin(w * t + 1)), "Tail3": (a * 3 * math.sin(w * t - 0.6), 0, a * 4 * math.sin(w * t + 0.4))}, both("Fin3", (0, a * 2 * math.sin(w * t - 0.5), 0)), both("Horn", (a * 0.8 * math.sin(w * t), 0, 0)))
    d = f.asleep("Dormant", 6, True)
    d.add(lambda t: sway(t, 2 * math.pi / 6, 1.0))
    f.out.append(d)

    T = 4.9
    c = f.asleep("Reveal", T)
    c.add(lambda t: {k: tuple(np.array(v) * float(smoothstep(1.2, 0.2, t))) for k, v in sway(t, 2 * math.pi / 6, 1.0).items()})
    # the tips fold, once to the right and once on both sides; then the leaf peels off the stone
    for x, t0 in (("_R", 0.35), ("_L", 0.95)):
        m = 1 if x == "_L" else -1
        c.key(t0, "Fin3" + x, r=(0, m * 12, m * -4)).key(t0 + 0.4, "Fin3" + x, r=(0, m * -62, 0), ease="out").key(t0 + 0.8, "Fin3" + x, r=(0, m * -40, 0)).key(2.0, "Fin3" + x, r=(0, m * -14, 0))
        c.key(t0 + 0.5, "Fin2" + x, r=(0, m * 30, m * -6)).key(1.95, "Fin2" + x, r=(0, m * -26, 0), ease="heavy")
        c.key(1.2, "Fin1" + x, r=(0, m * 30, m * -4)).key(2.1, "Fin1" + x, r=(0, m * -34, 0), ease="heavy").key(2.5, "Fin1" + x, r=(0, m * 20, 0), ease="in").key(3.0, "Fin1" + x, r=(0, m * -8, 0)).key(4.5, "Fin1" + x, r=READY["Fin1" + x][:3])
        c.key(2.55, "Fin2" + x, r=(0, m * 20, 0), ease="in").key(3.1, "Fin2" + x, r=(0, m * -4, 0)).key(4.5, "Fin2" + x, r=READY["Fin2" + x][:3])
        c.key(2.7, "Fin3" + x, r=(0, m * 16, 0), ease="io").key(3.2, "Fin3" + x, r=(0, m * -6, 0)).key(4.5, "Fin3" + x, r=READY["Fin3" + x][:3])
    s = arr(SLEEP["Pelvis"][3:])
    c.light(1.3, "eye", 0).light(1.5, "eye", 1.5).light(1.62, "eye", 0).light(1.74, "eye", 1.4).light(T, "eye", 1.0).light(1.6, "seam", 0.12).light(2.3, "seam", 1.2).light(T, "seam", 0.85).light(2.2, "core", 0).light(2.9, "core", 1.3).light(T, "core", 1.0)
    c.key(1.3, "Head", r=SLEEP["Head"]).key(1.9, "Head", r=(-20, 0, 0), ease="heavy").key(3.4, "Head", r=(4, 0, -8)).key(4.6, "Head", r=READY["Head"])
    c.key(1.7, "Pelvis", r=SLEEP["Pelvis"][:3], p=s).key(2.15, "Pelvis", r=(26, 0, 0), p=s + (0, -0.4, 0.9), ease="out").key(2.9, "Pelvis", r=(-22, -8, 6), p=s + (-1.0, -3.0, 4.2), ease="io").key(3.7, "Pelvis", r=(14, 12, -6), p=(1.0, 0.2, 1.8), ease="sine").key(4.7, "Pelvis", r=READY["Pelvis"][:3], p=(0, 0, 0), ease="sine")
    c.key(1.8, "Torso", r=SLEEP["Torso"]).key(2.6, "Torso", r=(0, 0, 0))
    for i, n in enumerate(("Tail1", "Tail2", "Tail3")):
        c.key(1.9 + 0.12 * i, n, r=SLEEP[n]).key(3.0 + 0.14 * i, n, r=(18, 0, -6), ease="io").key(4.5 + 0.1 * i, n, r=READY[n])
    for t, m in ((0.0, "DISCOVERED"), (0.35, "OMEN_START"), (1.45, "EYE_REVEAL"), (2.1, "PART_RELEASE"), (3.3, "ASSEMBLED"), (4.8, "AWAKE_READY")):
        c.mark(t, m)
    f.out.append(c)

    horns = lambda t, w: both("Horn", (1.4 * math.sin(w * t - 1), 0, 0))
    f.hover(6, 2, 0.7, 1.0, 0.035, extra=lambda t: horns(t, 2 * math.pi / 3))
    f.look(5, (5, 10, 24))
    global STEP
    STEP = f.glide(1.9, 22, 1, 1.4, 4, 0.05, lean={"Pelvis": (3, 0, 0)}, extra=lambda t: horns(t, 2 * math.pi / 1.9))
    # a flat turn that lashes the tail around
    f.strike({"Pelvis": (-10, 0, -34, 0, 1.4, -0.9), "Torso": (0, 0, -8), "Head": (8, 0, 18), "Tail1": (0, 0, -24), "Tail2": (0, 0, -30), "Tail3": (0, 0, -26), **both("Fin1", (0, 14, 0)), **both("Fin2", (0, 16, 0)), **both("Fin3", (0, 14, 0))},
             {"Pelvis": (-4, 0, 372, 0, -2.6, 1.4), "Torso": (0, 0, 6), "Head": (0, 0, -8), "Tail1": (4, 0, 30), "Tail2": (4, 0, 36), "Tail3": (4, 0, 30), **both("Fin1", (0, -14, 0)), **both("Fin2", (0, -12, 0)), **both("Fin3", (0, -8, 0))}, t=(0.9, 0.75, 1.4))
    z = next(q for q in f.out if q.name == "Recovery").keys[("Pelvis", "r")]
    z[0] = (0.0, z[0][1] - np.array([0, 0, 360.0]), "io")  # a whole turn is where it began
    f.stagger({"Pelvis": (-26, 14, 10, 0.5, 1.2, -0.4), **both("Fin1", (0, -24, 0)), **both("Fin2", (0, 18, 0)), "Head": (-12, 0, 8)})
    f.core({"Pelvis": (-46, 0, 0, 0, 0.6, 0.6), "Head": (22, 0, 0), **both("Fin1", (0, -16, 0))})
    return f.out


STEP = dict(stride=22, seconds=1.9)
RESET_SECONDS = 3.4
LOOK = {"Torso": (0.5, 24, 10), "Head": (1.0, 22, 14)}
MAPPING = {"CORAL_LEAF": ["Pelvis", "Torso", "Fin1_L", "Fin2_L", "Fin3_L", "Fin1_R", "Fin2_R", "Fin3_R", "Tail1", "Tail2", "Tail3"], "ROSE_CORAL_ON_THE_ARCH": ["Horn_L", "Horn_R"], "KNOB_OF_SHELL": ["Head"], "ARCH": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#7BE8D6", range=13, power=1.4)]
FX = {"Reveal": [dict(t=0.4, kind="drop", socket="FinTip_R", size=0.9, seconds=0.8, wide=2, rate=0.7), dict(t=1.0, kind="drop", socket="FinTip_L", size=0.9, seconds=0.8, wide=2, rate=0.7), dict(t=2.0, kind="dust", socket="SpawnDust", size=1.2, seconds=0.5, wide=10, rate=1.2, color="#DCEFEA"), dict(t=2.1, kind="drop", socket="SpawnDust", size=1.2, seconds=1.4, wide=9, rate=1.2)]}
