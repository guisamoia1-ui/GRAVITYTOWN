"""GT_M01_ORBITAL_RAY: a manta of pearl that sleeps as the heart of an orrery, rolled up inside five pieces of a broken orbit.

The island branch (S06.1) already flies a ray of its own (RayBody, RayWing, RayTip, RayTail, RayPlate, RayLook, RayRules).
This one is a complement in staging: same idea, pale skin, teal heart, golden pieces; it replaces nothing there."""
import math

import numpy as np

from ..forge import Look, arr, basis, curve, euler, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, both, merge
from ..wings import Flyer, along, crescent, line, mantle, ribbon

SEED = 111
REACH = 2.0
LEGS = {}
Z = 7.0  # how high it hangs
SPAN = 17.2
BACK, HIGH = 9.0, 9.4  # the orrery: behind the place where it floats awake, and higher
lead = line([(0, -5.6), (0.1, -5.5), (0.25, -4.5), (0.5, -2.0), (0.75, 1.1), (0.9, 3.2), (1, 4.9)])
trail = line([(0, 6.0), (0.1, 6.9), (0.2, 5.2), (0.32, 3.4), (0.5, 2.9), (0.75, 3.5), (0.9, 4.4), (1, 5.1)])


def height(a, s):
    return Z + 1.7 * math.sin(math.pi * min(1, a * 0.95)) + 0.9 * a ** 2.2 + 0.35 * math.sin(math.pi * s) * (1 - a) - 0.5 * s * (1 - a) + 0.35 * math.sin(a * 9) * s ** 2


def thick(a, s):
    return lerp(2.1, 0.22, min(1, a * 1.25) ** 0.55) * math.sin(math.pi * min(1, 0.06 + s * 0.94)) ** 0.7 + 0.06


def looks():
    def skin(p, n, c, ao, joint):
        a = np.clip(np.abs(p[:, 0]) / SPAN, 0, 1)
        d = noise(p, 0.16, 3, 3)
        k = smoothstep(0.15, 1.0, a * 0.8 + 0.25 * d + 0.25 * smoothstep(1, 6, p[:, 1]))
        c = lerp(c, rgb("#79AFC6"), (k * 0.7)[:, None])
        v = np.abs(noise(p * np.array([0.6, 1, 0.3]), 0.42, 8, 2))
        c = lerp(c, rgb("#F4FCFF"), (smoothstep(0.09, 0.0, v) * 0.55)[:, None])
        under = smoothstep(0.1, -0.7, n[:, 2])
        return lerp(c, rgb("#E9E2EE"), (under * 0.45)[:, None])

    return [
        Look("Skin", "#CDC4DC", "#6F6A93", "#FFFFFF", "membrane", tile=9, ao=0.7, edge=0.35, vary=0.07, rough=0.35, paint=skin),
        Look("Pearl", "#E3DAD6", "#7E6C78", "#FFFFFF", "ivory", tile=7, ao=0.95, edge=0.7, vary=0.05, rough=0.4),
        Look("Brass", "#D08F42", "#40290F", "#FFE3A4", "brass", tile=4, ao=0.9, edge=0.7, vary=0.05, metal=1.0, rough=0.3),
        Look("Edge", "#7FD9DC", "#4FA9BC", "#E6FFFF", "membrane", tile=8, ao=0.2, edge=0.3, vary=0.05, rough=0.2, alpha=0.62),
        Look("Glow", "#35C4AE", "#35C4AE", "#35C4AE", None, ao=0, edge=0, vary=0, glow=4.0),
    ]


RING = 4.4
ON_WING = [("Plate1", "Fin2_L", 0.36, 1), ("Plate2", "Fin2_R", 0.36, -1), ("Plate3", "Fin3_L", 0.72, 1), ("Plate4", "Fin3_R", 0.72, -1)]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 0.6, Z))
    c.joint("Torso", "Pelvis", (0, -0.6, Z))
    c.joint("Head", "Torso", (0, -3.0, Z + 0.3))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.joint("Fin1" + x, "Torso", (s * 2.7, 0, height(2.7 / SPAN, 0.5)))
        c.joint("Fin2" + x, "Fin1" + x, (s * 7.4, 0.4, height(7.4 / SPAN, 0.5)))
        c.joint("Fin3" + x, "Fin2" + x, (s * 12.2, 1.9, height(12.2 / SPAN, 0.5)))
    c.joint("Tail1", "Pelvis", (0, 5.0, Z - 0.35))
    c.joint("Tail2", "Tail1", (0, 9.2, Z - 0.1))
    for name, fin, a, s in ON_WING:
        c.joint(name, fin, (s * a * SPAN, lead(a) + RING - 0.75, height(a, 0.15)))
    c.joint("Plate5", "Pelvis", (0, 1.2, Z - 1.2))

    chain = [("Torso", 0), ("Fin1", 2.7), ("Fin2", 7.4), ("Fin3", 12.2)]

    def hang(ch):
        pos = along(ch, lambda p: abs(p[0]), chain, 1.5)
        pos.w = [[(j if j == "Torso" else j + ("_L" if v[0] >= 0 else "_R"), q) for j, q in w] for v, w in zip(pos.v, pos.w)]
        return pos

    c.add("Torso", "Skin", hang(mantle(k, SPAN, lead, trail, height, thick, 11, 34, part=(0, 0.9))))
    rim = lambda a, s: 0.1
    far = lambda a: trail(a) + 0.75 * math.sin(math.pi * min(1, a * 1.02)) + 0.35 * math.sin(a * 26) * math.sin(math.pi * a) + 0.25
    near = lambda a: lerp(lead(a), trail(a), 0.84)
    c.add("Torso", "Edge", hang(mantle(k, SPAN * 1.004, near, far, lambda a, s: height(a, 0.84 + 0.16 * s) - 0.22 * s * math.cos(a * 20), rim, 3, 40)))
    # ---- shell on the back, hood over the heart
    for i, (y, l, h) in enumerate(((-2.9, 3.5, 1.35), (-0.7, 3.4, 1.15), (1.5, 3.1, 0.9), (3.4, 2.6, 0.66))):
        q = k.plate(l, h, 0.42, 0.34, bend=12 + 5 * i, rows=6, cross=0.16, edge=0.1)
        c.add("Torso" if i < 2 else "Pelvis", "Pearl", q.turn(basis((0, 1, 0.16), (0, -0.16, 1))).move((0, y, Z + 1.28 - 0.2 * i)))
        if i:
            c.add("Torso" if i < 2 else "Pelvis", "Brass", k.stone([(0, y + 0.25, Z + 1.9 - 0.22 * i), (0.22, y + 0.7, Z + 1.82 - 0.22 * i), (-0.22, y + 0.7, Z + 1.82 - 0.22 * i), (0, y + 1.35, Z + 1.86 - 0.22 * i), (0, y + 0.7, Z + 2.04 - 0.22 * i), (0, y + 0.7, Z + 1.4 - 0.22 * i)], 0.02), until=1)
    o = arr((0, -4.1, Z + 0.35))
    c.add("Head", "Glow", k.ball((1.05, 1.5, 1.0), 18, o), part="core")
    hood = k.plate(4.0, lambda t: 1.5 * math.sin(math.pi * min(1, 0.22 + 0.62 * t)) * (1 - 0.75 * t ** 3), 0.5, 0.36, bend=30, rows=8, cross=0.32, edge=0.12)
    c.add("Head", "Pearl", hood.turn(basis((0, -1, 0.02), (0, 0, 1))).move((0, -1.9, Z + 1.6)))
    for s in (1, -1):
        side = k.plate(4.3, lambda t: 0.62 * (1 - t ** 2) + 0.04, 0.24, 0.24, bend=-26, rows=8, edge=0.08)
        c.add("Head", "Pearl", side.turn(basis((s * 0.34, -1, -0.02), (s * 1, 0.25, 0.25))).move((s * 1.0, -2.2, Z + 0.15)))
        horn = curve([(s * 1.55, -4.3, Z + 0.1), (s * 2.0, -5.6, Z - 0.05), (s * 1.75, -6.8, Z - 0.35), (s * 1.1, -7.5, Z - 0.6)], 3)
        c.add("Head", "Skin", k.blade(horn[::3] if k.lod else horn[::2], np.interp(np.linspace(0, 1, len(horn[::3] if k.lod else horn[::2])), [0, 0.4, 1], [0.62, 0.5, 0.05]), 0.45))
        frame = curve([(s * 0.2, -5.75, Z + 0.95), (s * 0.95, -5.1, Z + 0.8), (s * 1.25, -4.1, Z + 0.25), (s * 1.0, -3.0, Z - 0.4), (s * 0.2, -2.5, Z - 0.8)], 3)
        c.add("Head", "Brass", k.sweep(frame[:: 1 if k.lod == 0 else 2], [(-0.15, -0.1), (0.15, -0.1), (0.18, 0.1), (0, 0.2), (-0.18, 0.1)], angle=30))
        c.add("Head", "Glow", k.stone([arr((s * x, y, z)) for x, y, z in ((1.62, -4.5, Z + 0.55), (1.86, -5.1, Z + 0.45), (1.9, -4.9, Z + 0.25), (1.72, -4.2, Z + 0.3))], 0), part="eye", until=1)
        # lobes behind the wings, and the two veils that trail from them
        veil = ribbon(k, [(s * 1.9, 5.6, Z - 0.35), (s * 2.3, 7.6, Z - 0.8), (s * 2.0, 9.8, Z - 0.4), (s * 1.5, 12.0, Z - 0.9)], [0.9, 0.75, 0.5, 0.06], 0.08, curl=0.5)
        c.add("Pelvis", "Edge", along(veil, lambda p: p[1], [("Pelvis", 0), ("Tail1", 6.4), ("Tail2", 9.6)], 1.2))
    belly = k.plate(6.6, lambda t: 1.25 * math.sin(math.pi * min(1, 0.2 + 0.75 * t)) + 0.03, 0.34, 0.26, bend=-10, rows=8, cross=0.18, edge=0.09)
    c.add("Torso", "Pearl", belly.turn(basis((0, 1, 0), (0, 0, -1))).move((0, -2.4, Z - 1.05)))
    c.add("Torso", "Brass", *[k.stone([arr((x, -1.1 + 1.5 * i + y, Z - 1.44 + z)) for x, y, z in ((0, -0.5, 0), (0.24 - 0.04 * i, 0, 0), (-0.24 + 0.04 * i, 0, 0), (0, 0.5, 0), (0, 0, -0.16), (0, 0, 0.2))], 0.02) for i in range(3)], until=1)
    # ---- tail
    tail = k.tube([(0, 4.4, Z - 0.3), (0, 7, Z - 0.3), (0, 9.4, Z - 0.05), (0, 11.6, Z + 0.35), (0, 13.0, Z + 0.45)], [0.8, 0.52, 0.34, 0.2, 0.12], 8, squash=0.7)
    links = [("Pelvis", 0), ("Tail1", 5.0), ("Tail2", 9.2)]
    c.add("Pelvis", "Skin", along(tail, lambda p: p[1], links, 1.0))
    c.add("Tail2", "Pearl", k.stone([(0, 11.9, Z + 0.4), (0.55, 13.0, Z + 0.5), (-0.55, 13.0, Z + 0.5), (0, 14.6, Z + 0.55), (0, 13.0, Z + 0.85), (0, 13.0, Z + 0.15)], 0.04))
    c.add("Tail2", "Brass", k.stone([(0, 12.5, Z + 0.82), (0.2, 13.0, Z + 0.84), (-0.2, 13.0, Z + 0.84), (0, 13.6, Z + 0.8), (0, 13.0, Z + 0.95), (0, 13, Z + 0.5)], 0), until=1)
    # ---- the five pieces of the orbit: sickles whose middle is the joint
    for name, fin, a, s in ON_WING:
        at = c.at(name)
        cr = crescent(k, RING, 66, 0.85, 0.42)
        c.add(name, "Brass", cr.move(at))
        gem = k.stone([arr((x, -RING - 0.1 + y, z)) for x, y, z in ((0, 0, 0.75), (0, 0, -0.75), (0.42, 0.1, 0), (-0.42, 0.1, 0), (0, -0.55, 0), (0, 0.35, 0))], 0.03)
        c.add(name, "Pearl", gem.move(at), until=1)
    at = c.at("Plate5")
    c.add("Plate5", "Brass", crescent(k, RING, 66, 0.85, 0.42).turn(euler(-118)).move(at))
    c.add("Plate5", "Pearl", k.stone([arr((x, -RING - 0.1 + y, z)) for x, y, z in ((0, 0, 0.75), (0, 0, -0.75), (0.42, 0.1, 0), (-0.42, 0.1, 0), (0, -0.55, 0), (0, 0.35, 0))], 0.03).turn(euler(-118)).move(at), until=1)
    # ---- what stays: the bracket of the orrery and its anchor
    m = arr((0, BACK, HIGH))
    hoop = k.ring(6.4, [(-0.18, -0.34), (0.2, -0.28), (0.34, 0), (0.2, 0.28), (-0.18, 0.34)], (-60, 240), 40)
    c.add("Root", "Brass", hoop.copy().move(m), dormant=True, part="orrery")
    for z0, z1, r in ((6.1, 8.6, 0.62), (-6.0, -7.4, 0.5)):
        mid = (z0 + z1) / 2
        if z0 > 0:
            c.add("Root", "Pearl", k.stone([m + (x, y, z) for x, y, z in ((0, 0, z0), (0, 0, z1), (r, 0, mid), (-r, 0, mid), (0, r, mid), (0, -r, mid))], 0.05), dormant=True, part="orrery")
    for a in (-60, 240):
        q = math.radians(a)
        e = m + arr((math.cos(q), 0, math.sin(q))) * 6.4
        c.add("Root", "Pearl", k.ball(0.55, 8, e), dormant=True, part="orrery")
    c.add("Root", "Pearl", k.lathe([(0, 0), (3.6, 0), (3.6, 0.7), (3.0, 0.9), (2.9, 1.5), (1.5, 1.8), (1.2, 2.5), (0, 2.6)], 12, angle=25).move((0, BACK, 0)), dormant=True, part="orrery")
    c.add("Root", "Brass", k.ring(2.6, [(-0.2, -0.16), (0.2, -0.16), (0.2, 0.16), (-0.2, 0.16)], sides=20, axis="z").move((0, BACK, 1.62)), dormant=True, part="orrery", until=1)
    c.socket("Head", "Head", (0, -5.6, Z + 0.4))
    c.socket("CoreExpose", "Head", o)
    c.socket("Belly", "Torso", (0, -1, Z - 1.5), (0, 0, -1))
    c.socket("FinTip_L", "Fin3_L", (SPAN, 5, height(1, 0.5)))
    c.socket("FinTip_R", "Fin3_R", (-SPAN, 5, height(1, 0.5)))
    c.socket("TailTip", "Tail2", (0, 14.4, Z + 0.5), (0, 1, 0))
    c.socket("SpawnDust", "Root", m)
    c.proxy("Body", "Torso", (0, 0.2, Z), (6.0, 10.5, 2.6))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.proxy("Fin" + x, "Fin2" + x, (s * 8.6, 1.4, Z + 1.3), (9.0, 6.0, 1.0))
    c.proxy("Tail", "Tail1", (0, 8.6, Z - 0.1), (1.2, 7.0, 1.0))


VIEWS = {"sleep": ((13, -22, 8), (0, 4, 8.6), 36, None), "close": ((9, -17, 10), (0, -1, 7), 42, None), "under": ((8, -22, 1.5), (0, 0, 8), 36, None)}
AVATAR = (-8, -4, 0)
READY = merge({"Pelvis": (-9, 0, 0), "Head": (6, 0, 0), "Tail1": (7, 0, 0), "Tail2": (5, 0, 0)}, both("Fin1", (0, -3, 0)), both("Fin2", (0, 2, 0)), both("Fin3", (0, 6, 0)))
FINS = [("Fin1", 1.0, 0.0), ("Fin2", 0.85, 0.11), ("Fin3", 0.8, 0.22)]


def ring_place(i, spin, at=(0, BACK, HIGH)):
    """Turn and place of piece i when the five are one ring around the heart, facing the visitor."""
    a = math.radians(72 * i + spin)
    lean = euler(-118) if i == 4 else np.eye(3)
    own, up = lean @ arr((0, -1, 0)), lean @ arr((0, 0, 1))
    out, tan = arr((math.sin(a), 0, math.cos(a))), arr((math.cos(a), 0, -math.sin(a)))
    A = np.stack([own, up, np.cross(own, up)], axis=1)
    B = np.stack([out, tan, np.cross(out, tan)], axis=1)
    return B @ A.T, arr(at)


SLEEP = merge({"Pelvis": (-90, 0, 0, 0, BACK - 0.6, HIGH - Z - 0.2), "Head": (-4, 0, 0), "Tail1": (-18, 0, 0), "Tail2": (-24, 0, 0)}, both("Fin1", (0, 92, 0)), both("Fin2", (0, 84, 0)), both("Fin3", (0, 76, 0)))


def clips(rig):
    sleep = SLEEP
    f = Flyer(rig, 10, READY, sleep, FINS, beat=15, spine=("Pelvis", "Torso", "Head"), tail=("Tail1", "Tail2"), dim=0, lag=(24, 6, 0.8))
    # the ring turns a fifth in one loop, so it closes: every piece takes the place of the next
    d = f.asleep("Dormant", 8, True)
    for i in range(5):
        d.pin(f"Plate{i + 1}", lambda t, i=i: (*ring_place(i, 9 * t, (0, BACK - 1.4, HIGH)), 1.0))
    d.add(lambda t: {"Pelvis": (0, 0, 2.5 * math.sin(2 * math.pi * t / 8), 0, 0, 0.12 * math.sin(2 * math.pi * t / 4))})
    d.light(0, "core", 0.25).light(4, "core", 0.5).light(8, "core", 0.25)
    f.out.append(d)

    c = Clip(rig, "Reveal", 4.8, False, sleep)
    f.lights(c, 0, True, core=0.25)
    c.light(0.5, "core", 0.25).light(0.8, "core", 1.6).light(1.8, "core", 1.0).light(4.8, "core", 1.0).light(1.3, "eye", 0).light(1.6, "eye", 1.4).light(2.4, "eye", 1)
    # the pulse: the ring spins once and throws its pieces outwards
    for i in range(5):
        def place(t, i=i):
            turn = 9 * max(0.0, t - 0.35) + 420 * max(0.0, t - 0.35) ** 2.2
            share = 1 - float(smoothstep(1.35 + 0.16 * i, 2.5 + 0.16 * i, t))
            wide = 1.5 * float(smoothstep(0.5, 1.4, t))
            m, at = ring_place(i, min(turn, 560))
            a = math.radians(72 * i + min(turn, 560))
            return m, at + arr((math.sin(a) * wide, -1.4 - 0.6 * wide, math.cos(a) * wide)), share
        c.pin(f"Plate{i + 1}", place)
    for i, (j, a, t0) in enumerate((("Fin1", (0, -16, 0), 1.0), ("Fin2", (0, -18, 0), 1.25), ("Fin3", (0, -24, 0), 1.5))):
        sl = {"Fin1": 92, "Fin2": 84, "Fin3": 76}[j]
        for n, v in both(j, (0, sl, 0)).items():
            c.key(t0, n, r=v[:3])
        for n, v in both(j, a).items():
            c.key(t0 + 0.95, n, r=v[:3], ease="heavy")
        for n in both(j, a):
            c.key(3.9 + 0.12 * i, n, r=READY[n][:3], ease="sine")
    c.key(1.15, "Pelvis", r=(-90, 0, 0), p=(0, BACK - 0.6, HIGH - Z - 0.2)).key(2.3, "Pelvis", r=(-58, 0, 0), p=(0, BACK - 3.4, HIGH - Z + 1.0), ease="io").key(3.4, "Pelvis", r=(6, 0, 0), p=(0, 2.2, 1.0), ease="io").key(4.5, "Pelvis", r=(-9, 0, 0), p=(0, 0, 0), ease="sine")
    c.key(1.2, "Head", r=sleep["Head"][:3]).key(2.2, "Head", r=(18, 0, 0), ease="heavy").key(4.4, "Head", r=READY["Head"])
    c.key(1.2, "Tail1", r=sleep["Tail1"][:3]).key(2.6, "Tail1", r=(14, 0, 0)).key(4.4, "Tail1", r=READY["Tail1"]).key(1.4, "Tail2", r=sleep["Tail2"][:3]).key(2.8, "Tail2", r=(16, 0, 0)).key(4.5, "Tail2", r=READY["Tail2"])
    c.add(lambda t: {k: tuple(np.array((tuple(v) + (0,) * 6)[:6]) * float(smoothstep(2.9, 3.9, t) * smoothstep(4.8, 4.0, t))) for k, v in f.flap(0.6 * (t - 2.9), 0.9).items()})
    for t, m in ((0.0, "DISCOVERED"), (0.35, "OMEN_START"), (1.0, "PART_RELEASE"), (1.6, "EYE_REVEAL"), (3.9, "ASSEMBLED"), (4.7, "AWAKE_READY")):
        c.mark(t, m)
    f.out.append(c)

    f.hover(6, 2, 0.75, 1.0, 0.035, extra=lambda t: {f"Plate{i + 1}": (4 * math.sin(2 * math.pi * t / 6 + i), 0, 0) for i in range(5)})
    f.look(5, (5, 10, 24))
    global STEP
    STEP = f.glide(1.8, 24, 1, 1.5, 4, 0.05, lean={"Pelvis": (4, 0, 0)})
    # the controlled roll: gathers, rolls once around its own axis, and comes to rest
    f.strike({"Pelvis": (-26, 0, 0, 0, 1.6, 0.8), **both("Fin1", (0, -34, 0)), **both("Fin2", (0, -22, 0)), **both("Fin3", (0, -16, 0)), "Head": (10, 0, 0)},
             {"Pelvis": (4, 360, 0, 0, -3.5, 0), **both("Fin1", (0, 20, 0)), **both("Fin2", (0, 16, 0)), **both("Fin3", (0, 12, 0))}, t=(0.9, 0.85, 1.4))
    z = next(q for q in f.out if q.name == "Recovery").keys[("Pelvis", "r")]
    z[0] = (0.0, z[0][1] - np.array([0, 360.0, 0]), "io")  # a whole turn is where it began
    f.stagger({"Pelvis": (-24, 14, 10, 0.6, 1.4, -0.4), **both("Fin1", (0, -22, 0)), **both("Fin2", (0, 18, 0)), "Head": (-10, 0, 8)})
    f.core({"Head": (-16, 0, 0), "Plate5": (-26, 0, 0, 0, 0.8, 0.6), **{f"Plate{i}": (0, 0, (1 if i % 2 else -1) * 18) for i in (1, 2, 3, 4)}})
    return f.out


STEP = dict(stride=24, seconds=1.8)
RESET_SECONDS = 3.4
LOOK = {"Torso": (0.5, 24, 10), "Head": (1.0, 22, 14)}
MAPPING = {"ORBIT_PIECE_1": ["Plate1"], "ORBIT_PIECE_2": ["Plate2"], "ORBIT_PIECE_3": ["Plate3"], "ORBIT_PIECE_4": ["Plate4"], "ORBIT_PIECE_5": ["Plate5"], "ROLLED_MANTLE": ["Torso", "Fin1_L", "Fin2_L", "Fin3_L", "Fin1_R", "Fin2_R", "Fin3_R", "Head", "Tail1", "Tail2"], "BRACKET": ["Root"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#5FE8D6", range=14, power=1.6)]
NOTES = {"status": "STAGED: complement to the ray of the S06.1 branch, which stays as it is. Same ID as in the dossier; adopt only by decision of the owner of S06.1."}
FX = {"Reveal": [dict(t=0.4, kind="spark", socket="SpawnDust", size=1.4, seconds=1.0, wide=9, rate=1.2, color="#8FF0E2"), dict(t=3.2, kind="spark", socket="FinTip_L", size=0.9, seconds=1.2, rate=0.6, color="#BFF7F0"), dict(t=3.2, kind="spark", socket="FinTip_R", size=0.9, seconds=1.2, rate=0.6, color="#BFF7F0")]}
