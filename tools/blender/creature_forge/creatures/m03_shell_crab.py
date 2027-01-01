"""GT_M03_SHELL_CRAB: a shell with a garden on top. It turns by itself; then small legs come out, one after the other,
and two claws that are nothing alike."""
import math

import numpy as np

from ..beast import Beast, gem
from ..forge import arr, basis, curve, euler, join, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, both, merge
from ..reef import coral, looks as reef_looks, shell, sponge, table

SEED = 332
REACH = 2.0
LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=(0.35 * s, 0, 1)) for n in ("F", "B") for s, x in ((1, "_L"), (-1, "_R"))}
Z = 3.9  # the middle of the body when it stands


def looks():
    return reef_looks(3.0, 0.35)


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    c.joint("Pelvis", "Root", (0, 0.6, Z))
    c.joint("Shell", "Pelvis", (0, 0.6, Z + 0.6))
    c.joint("Head", "Pelvis", (0, -1.6, Z - 0.1))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, hip, knee, ankle in (("F", (2.3, -0.3, 3.7), (4.3, -0.6, 4.7), (5.7, -0.9, 2.0)), ("B", (2.1, 2.2, 3.7), (3.9, 3.4, 4.6), (5.1, 4.3, 2.0))):
            last = "Pelvis"
            for i, p in enumerate((hip, knee, ankle)):
                c.joint(f"{n}{i + 1}{x}", last, arr(p) * (s, 1, 1))
                last = f"{n}{i + 1}{x}"
        big = s > 0
        c.joint("Arm1" + x, "Pelvis", (s * 2.2, -1.7, 3.6))
        c.joint("Arm2" + x, "Arm1" + x, (s * 4.3, -2.9, 4.3))
        c.joint("Claw" + x, "Arm2" + x, (s * 4.9, -4.3, 3.4))
        c.joint("Thumb" + x, "Claw" + x, (s * (4.1 if big else 4.3), -5.1, 2.8))

    # ---- body under the shell, and the mask with two eyes in the dark
    c.add("Pelvis", "Deep", gem(k, [((0, -2.0, Z), 1.6, 0.9), ((0, 0.4, Z), 2.9, 1.35), ((0, 2.8, Z + 0.1), 2.0, 1.0)], 10, 0.1))
    belly = [((x, -0.2 + y, Z - 0.9 - 0.12 * abs(x)), l) for x, y, l in ((0, -1.6, 2.2), (0, 0.3, 2.0), (0, 1.9, 1.6))]
    for p, l in belly:
        c.add("Pelvis", "Coral", shell(k, l, 1.35, 0.25, 0.14, 14, 0.04, 3, 4, 6).turn(basis((0, 1, 0.05), (0, 0.05, -1))).move(p), until=1)
    o = arr((0, -2.35, Z - 0.15))
    c.add("Head", "Coral", k.stone([o + p for p in ((0.95, 0.2, 0.15), (-0.95, 0.2, 0.15), (0.75, -0.35, 0.25), (-0.75, -0.35, 0.25), (0.62, -0.5, -0.5), (-0.62, -0.5, -0.5), (0, -0.62, 0.05), (0.3, -0.35, -1.15), (-0.3, -0.35, -1.15), (0, 0.6, -0.9), (0.8, 0.5, -0.6), (-0.8, 0.5, -0.6))], 0.06))
    for s in (1, -1):
        c.add("Head", "Coral", shell(k, 1.5, 0.42, 0.3, 0.2, 18, 0.04, 3, 4, 5, 46).turn(basis((s * 0.5, -0.1, -1), (s * 0.4, -1, 0))).move(o + (s * 0.62, -0.42, 0.1)), until=1)
        e = o + arr((s * 0.86, -0.62, 0.50))
        m = basis(unit((s * 0.38, -1, 0.0)), (0, 0, 1))
        rim = [(-0.62, -0.10), (-0.30, 0.20), (0.35, 0.30), (0.66, 0.16), (0.2, -0.24), (-0.25, -0.28)]
        c.add("Head", "Glow", k.stone([e + m @ arr((s * x, t, z)) for x, z in rim for t in (-0.2, 0.1)], 0), part="eye")
        c.add("Head", "Deep", k.stone([e + m @ arr((s * x * 1.5, t, z * 1.9)) for x, z in rim for t in (-0.5, 0.02)], 0.03))
    c.add("Pelvis", "Deep", k.stone([(x, y, z) for x in (-2.0, 2.0) for y in (-1.9, 0) for z in (Z + 0.1, Z + 1.0)], 0.1))

    # ---- the shell: a broken rim of ivory, a dome of turquoise, a garden
    at = c.at("Shell")
    rim = k.n(15, 8)
    for i in range(rim):
        a = 2 * math.pi * (i + 0.5) / rim
        d = arr((math.cos(a), math.sin(a), 0))
        l = (2.5 + 0.35 * math.sin(i * 2.3)) * (0.86 if d[1] < -0.75 else 1.0)
        c.add("Shell", "Coral", shell(k, l, 1.15 * 15 / rim, 0.28, 0.24, 30, 0.12, 4, 4, 6, 50).turn(basis((d[0], d[1], 0.06 if d[1] < -0.75 else -0.30), (d[0] * 0.3, d[1] * 0.3, 1))).move(at + d * (1.9, 1.75, 0) + (0, 0, 0.75 + 0.1 * math.sin(i * 1.7))))
    for ring, (n, r, z, tilt, l, h) in enumerate(((11, 2.0, 1.02, 0.62, 2.0, 1.15), (7, 1.05, 1.62, 0.95, 1.5, 1.0))):
        n = k.n(n, 5)
        for i in range(n):
            a = 2 * math.pi * (i + 0.5 * ring) / n + 0.2
            d = arr((math.cos(a), math.sin(a), 0))
            look = "Reef" if (i + ring) % 4 else "Lapis"
            c.add("Shell", look, shell(k, l * k.u(0.9, 1.15), h * 11 / max(n, 9) * (1 if ring == 0 else 0.9), 0.3, 0.2, 30, 0.07, 3, 4, 5, 52).turn(basis((d[0], d[1], -tilt * 0.62), (d[0] * 0.6, d[1] * 0.6, 1))).move(at + d * r * 0.62 + (0, 0, z + 0.38)))
    dome = k.ball((2.5, 2.35, 1.75), 14, at + (0, 0, 0.35))
    dome.v[:, 2] = np.maximum(dome.v[:, 2], at[2] + 0.1)
    c.add("Shell", "Deep", dome)
    top = at + (0, 0, 1.9)
    c.add("Shell", "Reef", sponge(k, top + (0.35, 0.3, -0.1), (0.08, 0.1, 1), 1.75, 5))
    c.add("Shell", "Rose", coral(k, top + (1.35, -0.9, -0.55), (0.42, -0.3, 1), 3.2, 0.26, 3, (0.2, -1, 0), 32, 3, 6))
    for x, y, z, r, look in ((-1.9, -0.9, -0.55, 1.25, "Rose"), (-2.7, 0.7, -1.0, 1.0, "Rose"), (-0.9, 0.3, 0.55, 0.95, "Rose"), (2.4, 0.9, -0.9, 0.95, "Lapis"), (1.5, 2.0, -0.7, 0.9, "Rose"), (-1.3, 2.1, -0.7, 0.8, "Coral")):
        d = unit((x * 0.16, y * 0.16, 1))
        c.add("Shell", look, table(k, top + (x, y, z) + d * r * 0.4, d, r), until=2 if r > 0.94 else 1)
    c.add("Shell", "Lapis", coral(k, top + (-0.9, 1.3, -0.3), (-0.3, 0.4, 1), 2.2, 0.2, 2, (0, -1, 0)), until=1)

    # ---- walking legs: blue joints, ivory points
    for s, x in ((1, "_L"), (-1, "_R")):
        for n in ("F", "B"):
            A, B, D = (c.at(f"{n}{i}{x}") for i in (1, 2, 3))
            tip = D + arr((s * 0.18, -0.1 if n == "F" else 0.1, -D[2]))
            c.add(n + "1" + x, "Deep", k.ball(0.62, 8, A), until=1)
            c.add(n + "1" + x, "Reef", gem(k, [(A, 0.45, 0.48), (lerp(A, B, 0.55), 0.66, 0.66), (B, 0.46, 0.46)], 7, 0.05))
            c.add(n + "1" + x, "Coral", k.ring(0.62, [(-0.1, -0.13), (0.12, -0.1), (0.12, 0.1), (-0.1, 0.13)], sides=10).turn(basis(unit(B - A))).move(lerp(A, B, 0.82)), until=1)
            c.add(n + "2" + x, "Deep", k.ball(0.5, 8, B))
            c.add(n + "2" + x, "Reef", gem(k, [(B, 0.42, 0.44), (lerp(B, D, 0.35), 0.66, 0.6), (D, 0.44, 0.44)], 7, 0.05))
            c.add(n + "2" + x, "Rose", shell(k, 1.9, 0.62, 0.45, 0.2, 14, 0.06, 3, 4, 5).turn(basis(unit(D - B), unit((s, 0, 0.6)))).move(B + (s * 0.28, 0, 0.35)))
            c.add(n + "3" + x, "Deep", k.ball(0.45, 8, D), until=1)
            c.add(n + "3" + x, "Coral", gem(k, [(D + (0, 0, 0.25), 0.36, 0.36), (lerp(D, tip, 0.3), 0.55, 0.5), (lerp(D, tip, 0.7), 0.34, 0.32), (tip, 0.05, 0.05)], 7, 0.04))
        # ---- claws: the left one crushes, the right one pinches
        big = s > 0
        A, B, W, H = (c.at(n + x) for n in ("Arm1", "Arm2", "Claw", "Thumb"))
        c.add("Arm1" + x, "Deep", k.ball(0.7, 8, A))
        c.add("Arm1" + x, "Reef", gem(k, [(A, 0.55, 0.55), (lerp(A, B, 0.55), 0.85, 0.85), (B, 0.62, 0.62)], 8, 0.06))
        c.add("Arm1" + x, "Coral", shell(k, 1.9, 0.85, 0.4, 0.2, 24, 0.08, 4, 4, 6).turn(basis(unit(B - A), (0, -0.2, 1))).move(A + (s * 0.3, 0, 0.6)), until=1)
        c.add("Arm2" + x, "Deep", k.ball(0.72, 8, B))
        c.add("Arm2" + x, "Reef", gem(k, [(B, 0.6, 0.6), (lerp(B, W, 0.5), 0.88, 0.88), (W, 0.66, 0.66)], 8, 0.06))
        c.add("Claw" + x, "Deep", k.ball(0.7, 8, W), until=1)
        if big:
            palm = gem(k, [(W + (0.1, -0.1, 0.5), 0.95, 0.9), (W + (0.35, -1.0, 0.1), 1.65, 1.75), (W + (0.45, -1.7, -1.2), 1.45, 1.4), (W + (0.15, -1.9, -2.3), 0.75, 0.8), (W + (-0.45, -1.9, -3.1), 0.16, 0.2)], 10, 0.10, up=(1, 0, 0)).roughen(0.13, 0.9, 5)
            c.add("Claw" + x, "Rose", palm)
            for i, (t, z, r) in enumerate(((-0.55, -1.2, 0.30), (-0.62, -1.75, 0.27), (-0.62, -2.25, 0.22), (-0.45, 0.2, 0.26))):  # blunt teeth
                c.add("Claw" + x, "Coral", k.ball((r, r * 1.3, r), 7, W + (t, -1.85, z)), until=1)
            c.add("Claw" + x, "Coral", shell(k, 2.6, 1.15, 0.4, 0.16, 34, 0.10, 5, 5, 7).turn(basis((0.3, -0.5, -0.9), (0.9, -0.5, 0.4))).move(W + (1.1, -0.6, 1.2)))
            thumb = gem(k, [(H + (0.2, 0.1, 0.2), 0.62, 0.62), (H + (-0.35, -0.5, -0.6), 0.72, 0.8), (H + (-0.35, -0.75, -1.5), 0.48, 0.52), (H + (0.1, -0.95, -2.25), 0.08, 0.1)], 8, 0.07, up=(1, 0, 0)).roughen(0.08, 1.2, 9)
            c.add("Thumb" + x, "Rose", thumb)
            c.add("Claw" + x, "Rose", coral(k, W + (0.75, -0.55, 0.75), (0.5, 0.2, 1), 1.5, 0.18, 2), until=1)
        else:
            palm = gem(k, [(W + (0, -0.1, 0.35), 0.72, 0.72), (W + (-0.2, -0.8, 0.0), 1.15, 1.25), (W + (-0.2, -1.3, -0.9), 0.95, 0.9)], 9, 0.08, up=(1, 0, 0))
            c.add("Claw" + x, "Reef", palm)
            c.add("Claw" + x, "Rose", shell(k, 2.0, 0.95, 0.4, 0.18, 30, 0.09, 4, 4, 6).turn(basis((-0.25, -0.45, -0.9), (-0.9, -0.5, 0.4))).move(W + (-0.85, -0.45, 0.85)))
            c.add("Claw" + x, "Coral", k.blade([W + (-0.45, -1.2, -0.7), W + (-0.75, -1.75, -1.9), W + (-0.25, -2.0, -3.1)], [0.66, 0.52, 0.03], 0.62, 6))
            c.add("Thumb" + x, "Coral", k.blade([H + (0.0, 0.0, 0.1), H + (0.55, -0.6, -1.1), H + (0.15, -1.1, -2.35)], [0.52, 0.42, 0.03], 0.62, 6))
            c.add("Thumb" + x, "Deep", k.ball(0.42, 7, H), until=1)

    # ---- asleep: the bed of the reef around the shell
    grey = rgb("#5B7F8C")
    for i in range(13):
        a = 2 * math.pi * i / 13 + 0.15
        r = 6.9 + 1.0 * math.sin(i * 2.7)
        front = math.sin(a) < -0.45
        z = k.u(1.2, 2.0) if front else k.u(2.2, 4.0)
        c.add("Root", "Reef", k.rock((k.u(2.6, 3.8), k.u(2.2, 3.2), z), 0.14, 16, (math.cos(a) * r * 1.05, 0.8 + math.sin(a) * r, z * 0.3)).roughen(0.14, 0.5, i), dormant=True, part="bed", col=grey)
    for i, (x, y, kind, look, size) in enumerate(((7.2, 3.4, "coral", "Rose", 4.2), (-7.4, 3.0, "sponge", "Rose", 2.3), (-6.4, -3.8, "table", "Rose", 1.7), (5.2, 6.4, "sponge", "Coral", 2.6), (-4.2, 7.0, "coral", "Coral", 4.4), (7.6, -2.4, "table", "Coral", 1.5), (-8.2, -0.6, "coral", "Lapis", 3.0), (1.0, 7.8, "table", "Lapis", 2.0))):
        p = arr((x, y, 0.6))
        g = coral(k, p, (x * 0.03, 0, 1), size, size * 0.075, 2) if kind == "coral" else table(k, p + (0, 0, size * 0.5), (x * 0.04, -0.2, 1), size) if kind == "table" else sponge(k, p, (x * 0.02, 0, 1), size)
        c.add("Root", look, g, dormant=True, part="bed", until=2 if i < 5 else 1)
    c.socket("Head", "Head", o + (0, -0.6, 0.5))
    c.socket("CoreExpose", "Pelvis", (0, 0.4, Z - 0.9), (0, 0, -1))
    c.socket("ClawHit_L", "Claw_L", c.at("Claw_L") + (-0.2, -2.0, -2.6))
    c.socket("ClawHit_R", "Claw_R", c.at("Claw_R") + (-0.2, -2.0, -2.8))
    c.socket("SpawnDust", "Root", (0, 0.5, 0.3))
    c.proxy("Body", "Shell", at + (0, 0, 0.9), (7.6, 7.2, 3.4))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.proxy("Claw" + x, "Claw" + x, c.at("Claw" + x) + (s * 0.1, -1.1, -1.0), (2.8, 2.8, 4.2))
        c.proxy("LegF" + x, "F2" + x, (s * 5.0, -0.8, 2.6), (2.2, 1.6, 4.8))
        c.proxy("LegB" + x, "B2" + x, (s * 4.5, 3.9, 2.6), (2.0, 2.0, 4.8))


VIEWS = {"sleep": ((9, -22, 6.5), (0, 0, 3), 40, None), "close": ((5.5, -12, 5), (0.2, -1, 3.8), 40, None), "top": ((3, -13, 15), (0, 0.5, 3), 40, None)}
AVATAR = (-8.5, -5, 0)
READY = {"Pelvis": (-3, 0, 0), "Head": (3, 0, 0), "Arm1_L": (0, 0, 4), "Arm1_R": (0, 0, -4)}
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
DOWN = -2.75  # how deep it sits on its bed
# everything folded under the rim
SLEEP = merge({"Pelvis": (0, 0, 0, 0, 0, DOWN), "Shell": (0, 0, 0), "Head": (10, 0, 0, 0, 1.0, 0.2)},
              {"Arm1_L": (0, 0, -52, -0.7, 0.9, 0.2), "Arm2_L": (0, 0, -78), "Claw_L": (74, 0, 0), "Arm1_R": (0, 0, 52, 0.7, 0.9, 0.2), "Arm2_R": (0, 0, 78), "Claw_R": (74, 0, 0)})
DEN = {"F_L": ((-3.0, 0.9, -1.35), (0, 0, 0)), "F_R": ((3.0, 0.9, -1.35), (0, 0, 0)), "B_L": ((-2.6, -1.7, -1.35), (0, 0, 0)), "B_R": ((2.6, -1.7, -1.35), (0, 0, 0))}


def clips(rig):
    b = Beast(rig, 8, READY, STANCE, SLEEP, DEN, spine=("Pelvis", "Shell"), channels=("eye",))
    d = b.asleep("Dormant", 6, True)
    w6 = 2 * math.pi / 6
    d.add(lambda t: {"Shell": (0, 0, 2.2 * math.sin(w6 * t) * max(0.0, math.sin(w6 * t / 2)) ** 6)})
    b.out.append(d)

    T = 4.6
    c = b.asleep("Reveal", T)
    # the shell turns alone, back and forth, in little jerks
    for t, a in ((0.3, 0), (0.62, 26), (0.85, 22), (1.15, 58), (1.45, 52), (1.9, -14), (2.2, 0)):
        c.key(t, "Shell", r=(0, 0, a), ease="out")
    c.key(0.3, "Shell", p=(0, 0, 0)).key(0.7, "Shell", p=(0, 0, 0.35)).key(1.9, "Shell", p=(0, 0, 0.3)).key(2.3, "Shell", p=(0, 0, 0), ease="land")
    c.light(1.25, "eye", 0).light(1.4, "eye", 1.5).light(1.85, "eye", 1.2).light(1.93, "eye", 0).light(2.05, "eye", 1.3).light(T, "eye", 1.0)
    # the legs, one after the other
    for i, n in enumerate(("F_R", "B_L", "F_L", "B_R")):
        t0 = 1.35 + 0.24 * i
        p = arr(DEN[n][0])
        out = arr((p[0] * 0.1, p[1] * 0.1, 0.0))
        c.foot(t0, n, p=p, r=(0, 0, 0)).foot(t0 + 0.2, n, p=lerp(p, out, 0.55) + (0, 0, 1.5), ease="out").foot(t0 + 0.38, n, p=(out[0], out[1], 0), ease="in")
        c.foot(3.0 + 0.1 * i, n, p=(out[0], out[1], 0)).foot(3.35 + 0.1 * i, n, p=(0, 0, 0))
        c.mark(t0 + 0.38, "FOOT_" + n)
    c.key(2.35, "Pelvis", r=(0, 0, 0), p=(0, 0, DOWN)).key(2.5, "Pelvis", r=(2, 0, 0), p=(0, 0, DOWN - 0.12)).key(3.15, "Pelvis", r=(-7, 0, 0), p=(0, 0, 0.55), ease="out").key(3.5, "Pelvis", r=(2, 0, 0), p=(0, 0, -0.25), ease="io").key(4.3, "Pelvis", r=READY["Pelvis"], p=(0, 0, 0))
    c.key(2.4, "Head", r=(10, 0, 0), p=(0, 1.0, 0.2)).key(3.0, "Head", r=(-8, 0, 0), p=(0, 0, 0), ease="out").key(4.3, "Head", r=READY["Head"])
    for s, x, t0 in ((1, "_L", 2.55), (-1, "_R", 2.85)):
        q = SLEEP["Arm1" + x]
        c.key(t0, "Arm1" + x, r=q[:3], p=q[3:]).key(t0 + 0.5, "Arm1" + x, r=(-16, s * -18, s * 20), p=(0, 0, 0), ease="heavy").key(t0 + 1.3, "Arm1" + x, r=READY["Arm1" + x], ease="io")
        c.key(t0 + 0.1, "Arm2" + x, r=SLEEP["Arm2" + x]).key(t0 + 0.6, "Arm2" + x, r=(-22, s * -14, s * 18), ease="heavy").key(t0 + 1.35, "Arm2" + x, r=(0, 0, 0))
        c.key(t0 + 0.1, "Claw" + x, r=SLEEP["Claw" + x]).key(t0 + 0.65, "Claw" + x, r=(-46, 0, 0), ease="heavy").key(t0 + 1.4, "Claw" + x, r=(0, 0, 0))
        m = 1 if s > 0 else -1
        c.key(t0 + 0.45, "Thumb" + x, r=(0, 0, 0)).key(t0 + 0.7, "Thumb" + x, r=(0, m * 34, 0), ease="out").key(t0 + 0.95, "Thumb" + x, r=(0, m * 30, 0)).key(t0 + 1.03, "Thumb" + x, r=(0, 0, 0), ease="in")
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (1.35, "EYE_REVEAL"), (1.4, "PART_RELEASE"), (3.6, "ASSEMBLED"), (4.5, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    def arms(t, w, a=1.0):
        return {"Arm1_L": (a * 2 * math.sin(w * t), 0, a * 1.5 * math.sin(w * t + 0.6)), "Claw_L": (a * 3 * math.sin(w * t - 0.7), 0, 0), "Arm1_R": (a * 2 * math.sin(w * t + 2.2), 0, a * 1.5 * math.sin(w * t + 2.8)), "Claw_R": (a * 3 * math.sin(w * t + 1.5), 0, 0),
                "Thumb_L": (0, 7 * max(0, math.sin(w * t)) ** 4, 0), "Thumb_R": (0, -12 * max(0, math.sin(2 * w * t + 1)) ** 6, 0), "Head": (1.5 * math.sin(w * t - 0.5), 0, 3 * math.sin(w * t / 2))}

    b.idle(6, 1.0, 0.7, extra=lambda t: arms(t, 2 * w6))
    l = b.look(5, (16, 4))
    l.add(lambda t: {"Head": (0, 0, 14 * math.sin(2 * math.pi * t / 5)), **arms(t, 4 * math.pi / 5, 0.5)})
    # it goes sideways: the body turns three quarters and the legs reach across
    global STEP
    yaw, keep, pose = 64, b.stance, b.ready
    m = euler(0, 0, yaw)
    middle = arr((0, 0.6, 0))
    b.stance = {n: (tuple(m @ (rig.rest(n) - middle) + middle - rig.rest(n)), (0, 0, yaw)) for n in LEGS}
    b.ready = merge(READY, {"Pelvis": (-2, 0, yaw, 0, 0, -0.3), "Arm1_L": (-14, 0, 10), "Arm1_R": (-14, 0, -10)})
    STEP = b.walk({"F_L": 0.0, "B_R": 0.5, "B_L": 0.25, "F_R": 0.75}, 2.5, 0.72, 1.0, 0.56, 0, bob=1.0, twist=0.35, roll=0.8, pitch=0.5, drop=0.0, extra=lambda t: {n: tuple(0.6 * q for q in v) for n, v in arms(t, 2 * math.pi / 0.72).items() if "Thumb" not in n})
    b.stance, b.ready = keep, pose
    # the crusher goes up and comes down; the pincer guards
    b.strike({"Pelvis": (-9, 6, 12, 0, 0.9, 0.1), "Arm1_L": (-58, -10, 10), "Arm2_L": (-52, 0, 0), "Claw_L": (-34, 0, 0), "Thumb_L": (0, 36, 0), "Arm1_R": (6, 0, 14), "Arm2_R": (0, 0, 20), "Head": (-6, 0, -8)},
             {"Pelvis": (9, -4, -10, 0, -1.3, -0.7), "Arm1_L": (20, 0, -14), "Arm2_L": (16, 0, 0), "Claw_L": (10, 0, 0), "Thumb_L": (0, 0, 0), "Arm1_R": (10, 0, -10), "Head": (4, 0, 6)}, t=(0.9, 0.26, 1.2), glow="eye")
    b.stagger({"Pelvis": (-12, 8, 8, 0.3, 1.0, -0.6), "Shell": (0, 0, -18), "Arm1_L": (-20, 0, 16), "Arm1_R": (-20, 0, -16), "Head": (-10, 0, 8)})
    b.core({"Pelvis": (-30, 0, 0, 0, 1.2, 0.9), "Shell": (-6, 0, 0), "Arm1_L": (-26, -14, 26), "Arm1_R": (-26, 14, -26)}, 0.9)
    return b.out


STEP = dict(stride=2.5 / 0.56, seconds=0.72)
RESET_SECONDS = 3.2
LOOK = {"Pelvis": (0.35, 16, 4), "Head": (1.0, 22, 12)}
MAPPING = {"TURNING_SHELL": ["Shell"], "UNDER_THE_RIM": ["Pelvis", "Head", "Arm1_L", "Arm2_L", "Claw_L", "Thumb_L", "Arm1_R", "Arm2_R", "Claw_R", "Thumb_R"], "SMALL_LEGS": [f"{n}{i}{x}" for n in "FB" for i in (1, 2, 3) for x in ("_L", "_R")], "REEF_BED": ["Root"]}
LAMPS = [dict(socket="Head", channel="eye", color="#7BE8D6", range=9, power=1.3)]
FX = {"Reveal": [dict(t=0.35, kind="dust", socket="SpawnDust", size=1.1, seconds=1.4, wide=9, rate=0.9, color="#DCE8DF"), dict(t=0.5, kind="drop", socket="SpawnDust", size=0.9, seconds=2.2, wide=8, rate=0.8), dict(t=2.6, kind="dust", socket="SpawnDust", size=1.3, seconds=0.6, wide=10, rate=1.3, color="#DCE8DF")],
      "ActionPreview": [dict(t=0.24, kind="dust", socket="ClawHit_L", size=1.1, seconds=0.25, wide=2, rate=2.5, color="#DCE8DF")]}
