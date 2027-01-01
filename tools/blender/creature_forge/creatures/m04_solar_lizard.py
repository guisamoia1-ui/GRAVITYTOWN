"""GT_M04_SOLAR_LIZARD: a long lizard of smoked bronze with blades of sun glass along its back. Asleep it is a lit vein in a
rock face; the eyes and the blades break the line, the tail comes loose, it drops, runs to a stone and stops."""
import math

import numpy as np

from ..beast import Beast, gem, scale_row
from ..dune import axle, looks as dune_looks, put, shape, slab
from ..forge import Look, arr, basis, curve, euler, lerp, smoothstep, unit
from ..motion import Clip, both, m_euler, merge, track

SEED = 442
REACH = 2.0
# hip, knee, ankle of the left side. Fore legs bend back, hind legs bend forward: a sprinter's crouch.
LEG = {"F": ((0.95, -3.1, 2.85), (1.62, -2.0, 2.15), (1.48, -3.9, 0.55)), "B": ((0.9, 1.7, 2.7), (1.66, 0.4, 2.35), (1.5, 2.5, 0.55))}


def bend(n, s):
    h, k, a = (arr(p) * (s, 1, 1) for p in LEG[n])
    d = unit(a - h)
    return tuple(unit((k - h) - d * np.dot(k - h, d)))


LEGS = {f"{n}{x}": dict(hip=f"{n}1{x}", knee=f"{n}2{x}", ankle=f"{n}3{x}", pole=bend(n, s)) for n in LEG for s, x in ((1, "_L"), (-1, "_R"))}
SPINE = [("Pelvis", (0, 1.6, 2.75)), ("Torso", (0, -0.4, 2.95)), ("Chest", (0, -2.3, 3.1)), ("Neck", (0, -4.1, 3.15)), ("Head", (0, -5.3, 3.3))]
TAIL = [(0, 2.9, 2.7), (0, 4.5, 2.5), (0, 6.2, 2.3), (0, 7.9, 2.2), (0, 9.5, 2.2), (0, 11.4, 2.3)]
# ---- the rock face: its plane, and how the lizard lies on it
FACE = 9.0
NOSE = unit((-0.86, 0, 0.51))  # it climbs to the left of whoever looks
ON_WALL = basis(-NOSE, (0, -1, 0))
AT_WALL = arr((0.4, FACE - 1.35, 7.0))


def looks():
    return dune_looks(2.2, 0.30) + [
        Look("Scale", "#5E3423", "#1E0D08", "#D08A58", "chitin", tile=2.4, ao=1.0, edge=0.9, vary=0.10, metal=0.25, rough=0.5),
        Look("Rock", "#7E4630", "#33170D", "#C98A62", "redstone", tile=6.0, ao=0.95, edge=0.5, vary=0.12, rough=0.92)]


def build(c):
    k = c.k
    c.joint("Root", None, (0, 0, 0))
    last = "Root"
    for n, p in SPINE:
        c.joint(n, last, p)
        last = n
    c.joint("Jaw", "Head", (0, -5.7, 2.95))
    last = "Pelvis"
    for i in range(5):
        c.joint(f"Tail{i + 1}", last, TAIL[i])
        last = f"Tail{i + 1}"
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, p in LEG.items():
            last = "Chest" if n == "F" else "Pelvis"
            for i in range(3):
                c.joint(f"{n}{i + 1}{x}", last, arr(p[i]) * (s, 1, 1))
                last = f"{n}{i + 1}{x}"
    CREST = (("Crest1", "Chest", (0, -3.2, 3.75)), ("Crest2", "Chest", (0, -1.9, 3.75)), ("Crest3", "Torso", (0, -0.5, 3.6)), ("Crest4", "Pelvis", (0, 1.0, 3.45)))
    for n, parent, p in CREST:
        c.joint(n, parent, p)
    c.joint("Plate1", "Root", (-3.6, FACE - 1.2, 8.0))
    c.joint("Plate2", "Root", (2.6, FACE - 1.2, 5.0))

    def mid(joint, look, *ch, **kw):
        for q in ch:
            c.add(joint, look, q, q.mirror(), **kw)

    def pair(joint, look, *ch, **kw):
        for q in ch:
            c.add(joint + "_L", look, q, **kw)
            c.add(joint + "_R", look, q.mirror(), **kw)

    # ---- trunk
    for j, st in (("Pelvis", [((0, 3.2, 2.7), 0.62, 0.55), ((0, 1.9, 2.72), 0.95, 0.80), ((0, 0.3, 2.85), 0.90, 0.80)]),
                  ("Torso", [((0, 0.6, 2.82), 0.80, 0.72), ((0, -0.8, 2.92), 0.94, 0.86), ((0, -1.9, 3.02), 0.94, 0.84)]),
                  ("Chest", [((0, -1.5, 3.0), 0.86, 0.80), ((0, -2.8, 3.05), 1.10, 1.02), ((0, -4.0, 3.12), 0.78, 0.74)]),
                  ("Neck", [((0, -3.7, 3.12), 0.70, 0.66), ((0, -4.7, 3.22), 0.64, 0.60), ((0, -5.4, 3.3), 0.56, 0.52)])):
        c.add(j, "Joint", gem(k, st, 9, 0.06))
    for j, y, z, w, l in (("Neck", -4.6, 2.66, 0.9, 1.3), ("Chest", -3.3, 2.16, 1.35, 1.5), ("Chest", -2.0, 2.16, 1.4, 1.4), ("Torso", -0.7, 2.10, 1.35, 1.4), ("Pelvis", 0.7, 2.04, 1.3, 1.5), ("Pelvis", 2.1, 1.98, 1.1, 1.4)):  # the pale belly
        c.add(j, "Sand", put(slab(k, shape(w, l), 0.34, 0.8, 0.04), (0, y, z), (0, -0.05, -1), (0, 1, 0)))
    # ---- scales: three rows on each flank, all leaning back
    rows = (("Neck", -4.9, -4.0, 3, 0.62), ("Chest", -3.9, -2.1, 4, 0.98), ("Torso", -1.9, -0.3, 3, 0.94), ("Pelvis", 0.0, 2.5, 4, 0.92))
    for j, y0, y1, n, r in rows:
        n = max(2, round(n * (1 if k.lod < 2 else 0.5)))
        for row, (a, l, h) in enumerate(((24, 1.15, 0.36), (62, 1.25, 0.44), (102, 1.15, 0.38))):
            a = math.radians(a)
            pts, nr = [], []
            for i in range(n):
                y = lerp(y0, y1, (i + 0.5 * (row % 2)) / n)
                q = arr((math.sin(a), 0, math.cos(a)))
                m = lerp(3.3, 2.75, (y + 5) / 7.5) if y > -3 else lerp(3.22, 3.05, min(1, (y + 5) / 2))
                pts.append(arr((0, y, m)) + q * r * (0.93, 1, 0.90))
                nr.append(q)
            big = 7.0 / (3.5 * n) * ((y1 - y0) / 1.6)
            for q in scale_row(k, pts + [pts[-1] + (0, 0.5, 0)], nr + [nr[-1]], l * max(1, big * 0.9), h * 1.15, 0.13, 0.09, 26, 15, 4, 0.03)[:n]:
                mid(j, "Scale" if (row + n) % 3 else "Copper", q, until=2 if row == 1 else 1)

    # ---- blades of sun glass: two rows that open like a V, the tallest over the shoulders
    def blades(j, y, z, length, tall, lean, n=1):
        for s in (1, -1):
            a, b = arr((s * 0.14, y, z)), arr((s * (0.20 + tall * 0.30), y + length * 0.95, z + tall))
            d = arr((s * 0.5, 0, 0.0))
            outline = [a, a + (s * 0.05, length * 0.9, -0.25), b, lerp(a, b, 0.52) + (0, -0.16 * length, 0.10 * tall), lerp(a, b, 0.55) + (0, length * 0.30, -0.28 * tall)]
            th = 0.13
            pts = [p + (s * w * th, 0, 0) for p in outline[:2] + outline[3:] for w in (-1, 1)] + [b] + [lerp(a, b, 0.4) + (s * 0.30, length * 0.16, -0.05 * tall)]
            c.add(j, "Sun", k.stone(pts, 0.03))
            e = [a + (s * 0.16, 0.05, 0.12), lerp(a, b, 0.5) + (s * 0.24, length * 0.10, -0.06 * tall), lerp(a, b, 0.86) + (s * 0.05, 0, 0)]
            c.add(j, "Glow", k.tube(e, 0.045, 4, smooth=False), part="seam", until=1)

    blades("Crest1", -3.5, 3.85, 1.7, 1.55, 0)
    blades("Crest2", -2.3, 3.85, 2.3, 2.45, 0)
    blades("Crest3", -0.8, 3.65, 1.9, 1.75, 0)
    blades("Crest4", 0.6, 3.45, 1.8, 1.30, 0)
    for j, y, z, l, t in (("Neck", -4.75, 3.65, 1.0, 0.7), ("Pelvis", 2.0, 3.30, 1.5, 0.85), ("Tail1", 3.3, 3.05, 1.5, 0.75), ("Tail2", 4.9, 2.78, 1.5, 0.62), ("Tail3", 6.6, 2.52, 1.5, 0.52), ("Tail4", 8.2, 2.38, 1.4, 0.42)):
        blades(j, y, z, l, t, 0)

    # ---- tail: five stones with a glass tip
    R = (0.60, 0.50, 0.41, 0.32, 0.23, 0.05)
    for i in range(5):
        a, b = arr(TAIL[i]), arr(TAIL[i + 1])
        j = f"Tail{i + 1}"
        if i < 4:
            c.add(j, "Joint", gem(k, [(a - (0, 0.15, 0), R[i] * 0.85, R[i] * 0.8), (lerp(a, b, 0.4), R[i], R[i] * 0.9), (b, R[i + 1] * 0.9, R[i + 1] * 0.85)], 7, 0.04))
            for q in scale_row(k, [a + (R[i] * 0.55, -0.1, R[i] * 0.45), lerp(a, b, 0.5) + (R[i] * 0.5, -0.1, R[i] * 0.4), b], [(0.8, 0, 0.7)] * 3, 1.35, R[i] * 0.85, 0.10, 0.08, 14, 10, 4, 0.03)[:2]:
                mid(j, "Scale", q, until=2 if i < 3 else 1)
            c.add(j, "Sand", put(slab(k, shape(R[i] * 1.5, 1.5), 0.22, 0.8, 0.03), lerp(a, b, 0.5) - (0, 0, R[i] * 0.86), (0, 0, -1), (0, 1, 0)), until=1)
        else:
            c.add(j, "Sun", k.blade([a - (0, 0.1, 0), lerp(a, b, 0.5) + (0, 0, 0.1), b + (0, 0, 0.45)], [0.34, 0.30, 0.02], 0.7, 6, up=(1, 0, 0)))
            c.add(j, "Joint", k.ball(0.26, 7, a), until=1)

    # ---- head: a pointed helm of bronze, a pale jaw
    o = arr((0, -5.9, 3.35))
    c.add("Head", "Joint", k.stone([o + p for p in ((0.55, 0.7, 0.25), (-0.55, 0.7, 0.25), (0.5, 0.6, -0.35), (-0.5, 0.6, -0.35), (0.42, -0.8, 0.0), (-0.42, -0.8, 0.0), (0.18, -2.0, -0.42), (-0.18, -2.0, -0.42))], 0.04))
    mid("Head", "Scale", k.stone([o + p for p in ((0, 0.5, 0.72), (0, -0.7, 0.52), (0, -2.25, -0.22), (0.20, -2.1, -0.36), (0.62, -0.75, 0.30), (0.80, 0.25, 0.48), (0.35, 0.95, 0.72), (0.15, -1.9, -0.44))], 0.04))
    mid("Head", "Copper", k.stone([o + p for p in ((0.52, -0.95, -0.10), (0.80, -0.1, 0.02), (0.72, 0.65, -0.05), (0.50, 0.3, -0.42), (0.22, -2.0, -0.46), (0.30, -1.5, -0.22), (0.45, -0.9, -0.42))], 0.03))
    mid("Head", "Scale", k.blade([o + (0.55, 0.3, 0.42), o + (0.82, 1.0, 0.72), o + (0.86, 1.75, 1.15)], [0.34, 0.26, 0.02], 0.7, 6))  # horns
    mid("Head", "Sun", k.blade([o + (0.16, 0.2, 0.62), o + (0.24, 0.95, 1.05), o + (0.22, 1.5, 1.65)], [0.30, 0.24, 0.02], 0.6, 5), until=1)
    for s in (1, -1):
        c.add("Head", "Glow", k.stone([o + (s * x, y, z) for x, y, z in ((0.36, -1.45, -0.14), (0.72, -0.55, 0.22), (0.76, -0.42, 0.06), (0.54, -1.05, -0.16), (0.70, -0.95, 0.06))], 0), part="eye")
    c.add("Jaw", "Sand", k.stone([o + p for p in ((0.58, 0.45, -0.28), (-0.58, 0.45, -0.28), (0.48, -0.8, -0.34), (-0.48, -0.8, -0.34), (0.15, -2.12, -0.46), (-0.15, -2.12, -0.46), (0.34, 0.3, -0.78), (-0.34, 0.3, -0.78), (0, -1.5, -0.74))], 0.04))

    # ---- legs: a ball at each joint, scales outside, five toes with claws of amber
    for n, (A, B, W) in LEG.items():
        A, B, W = arr(A), arr(B), arr(W)
        out = unit((1, 0, 0.35))
        pair(n + "1", "Joint", k.ball(0.55, 8, A), until=1)
        pair(n + "1", "Scale", gem(k, [(A, 0.46, 0.50), (lerp(A, B, 0.45), 0.52, 0.56), (B, 0.32, 0.34)], 7, 0.04))
        pair(n + "1", "Copper", k.plate(1.5, 0.48, 0.16, 0.10, 16, 4, edge=0.03).turn(basis(unit(B - A), out)).move(A + out * 0.42))
        pair(n + "2", "Joint", axle(k, B, unit(np.cross(B - A, W - B)), 0.34, 0.36, 9))
        pair(n + "2", "Scale", gem(k, [(B, 0.30, 0.32), (lerp(B, W, 0.35), 0.40, 0.42), (W, 0.24, 0.24)], 7, 0.04))
        pair(n + "2", "Scale", k.plate(1.2, 0.34, 0.13, 0.09, 12, 4, edge=0.03).turn(basis(unit(W - B), out)).move(B + out * 0.26), until=1)
        pair(n + "3", "Joint", k.ball(0.30, 7, W))
        pair(n + "3", "Joint", gem(k, [(W + (0, 0.1, 0.05), 0.28, 0.24), (arr((W[0], W[1] - 0.35, 0.28)), 0.42, 0.24)], 7, 0.03))
        for i in range(5 if k.lod == 0 else 3):
            a = math.radians((-62 + 31 * i) if k.lod == 0 else (-50 + 50 * i))
            d = arr((math.sin(a), -math.cos(a), 0))
            p = arr((W[0], W[1] - 0.32, 0.22))
            pair(n + "3", "Scale", gem(k, [(p + d * 0.1, 0.13, 0.15), (p + d * 0.55 + (0, 0, 0.06), 0.14, 0.15), (p + d * 0.92 - (0, 0, 0.08), 0.10, 0.11)], 5, 0.02))
            pair(n + "3", "Sun", k.blade([p + d * 0.86 - (0, 0, 0.04), p + d * 1.15 + (0, 0, 0.0), p + d * 1.42 - (0, 0, 0.19)], [0.11, 0.09, 0.01], 0.9, 4), until=1)

    # ---- asleep: the rock face with a vein of glass, and the stone it runs to
    def rock_wall():
        """Leaning sheets of rock, each over the next, that run along the vein."""
        m = 9 if k.lod < 2 else 5
        for row in range(6 if k.lod < 2 else 4):
            step = 15.6 / (6 if k.lod < 2 else 4)
            for i in range(-1, m + 1):
                l = 25.0 / m
                t = (i + 0.5 * (row % 2) + k.u(-0.16, 0.16)) * l - 12.5
                p = arr((t, 0, -0.5 + (row + 0.5) * step))
                w = l * k.u(1.02, 1.30)
                h = step * k.u(1.05, 1.35)
                skew = 0.55 * h
                out = [(-w / 2 - skew / 2, -h / 2), (w / 2 - skew / 2, -h / 2 + k.u(-0.3, 0.3)), (w / 2 + skew / 2, h / 2 + k.u(-0.3, 0.3)), (-w / 2 + skew / 2, h / 2)]
                deep = k.u(1.6, 2.1)
                face = FACE + k.u(-0.05, 0.45)
                pts = []
                for x, z in out:
                    q = arr((min(12.0 + k.u(-1.0, 0.8), max(-12.0 - k.u(-1.0, 0.8), p[0] - x)), 0, max(-0.6, p[2] + z)))
                    pts += [q + (0, face + 0.22 * (z > 0), 0), q * (1, 1, 1) + (0, face + deep + 1.2, 0)]
                c.add("Root", "Rock", k.stone(pts, 0.14), dormant=True, part="wall")

    rock_wall()
    u = arr((NOSE[0], 0, NOSE[2]))
    v = arr((-u[2], 0, u[0])) * -1.0
    for t, l, h, off in ((-15.0, 3.6, 0.8, -0.3), (-12.2, 3.2, 1.1, 0.1), (7.4, 2.6, 1.0, 0.2), (9.6, 2.8, 0.7, -0.1), (-9.6, 2.6, 0.7, -0.5)):  # the vein goes on to both sides of it
        p = arr((AT_WALL[0], FACE + 0.05, AT_WALL[2])) + u * t + v * off
        if abs(p[0]) > 11 or p[2] < 0.2:
            continue
        c.add("Root", "Sun", k.stone([p - u * l / 2, p + u * l / 2, p + u * l * 0.1 + v * h / 2, p - u * l * 0.2 - v * h / 2, p + arr((0, -0.42, 0)), p + u * l * 0.25 + arr((0, -0.3, 0)) - v * h * 0.25, p + arr((0, 0.5, 0))], 0.04), dormant=True, part="wall")
    for j, t, side, w, h in (("Plate1", 5.6, 1, 4.2, 2.3), ("Plate1", 2.2, 1, 3.8, 2.7), ("Plate1", 2.4, -1, 4.4, 2.7), ("Plate2", -1.6, 1, 4.0, 2.7), ("Plate2", -1.8, -1, 4.2, 2.8), ("Plate1", 6.0, -1, 3.4, 2.2)):  # sheets of rock over its legs: only the back shows
        p = arr((AT_WALL[0], FACE - 1.25, AT_WALL[2])) + u * t + v * side * (0.95 + h / 2)
        o4 = [(-w / 2, -h / 2), (w * 0.42, -h * 0.46), (w / 2, h * 0.30), (w * 0.2, h / 2), (-w * 0.44, h * 0.42)]
        c.add(j, "Rock", put(slab(k, o4, 0.8, 0.84, 0.07), p, (0.10 * side * u[2], -1, 0.05), v * side), dormant=True, part="plate" + j[-1])
    c.add("Root", "Rock", k.rock((3.0, 2.6, 2.3), 0.16, 18, (4.7, -3.6, 0.55)), dormant=True, part="stone")  # the stone where it stops
    c.add("Root", "Rock", k.rock((1.5, 1.3, 1.0), 0.10, 12, (6.4, -2.2, 0.25)), dormant=True, part="stone", until=1)
    for x, y, w in ((-8.5, 6.6, 2.2), (-5.6, 7.3, 1.3), (7.8, 6.8, 2.0), (3.9, 7.4, 1.1), (9.9, 5.6, 1.2), (-10.3, 5.4, 1.1)):
        c.add("Root", "Rock", k.rock((w * 1.2, w, w * 0.8), 0.1, 12, (x, y, w * 0.15)), dormant=True, part="wall", until=1)
    c.socket("Head", "Head", o + (0, -1.2, 0.3))
    c.socket("CoreExpose", "Chest", (0, -2.9, 4.4), (0, 0, 1))
    c.socket("TailHit", "Tail5", arr(TAIL[5]))
    c.socket("SpawnDust", "Root", (0, 0, 0.3))
    c.socket("WallDust", "Root", (0.4, FACE - 1.0, 6.4))
    c.proxy("Body", "Torso", (0, -0.6, 3.0), (2.4, 6.4, 2.4))
    c.proxy("Head", "Head", (0, -6.5, 3.3), (1.8, 3.2, 1.6))
    c.proxy("Tail", "Tail2", (0, 5.8, 2.5), (1.2, 4.6, 1.2))
    for s, x in ((1, "_L"), (-1, "_R")):
        for n, (A, B, W) in LEG.items():
            c.proxy(f"Leg{n}{x}", f"{n}2{x}", (B[0] * s, (B[1] + W[1]) / 2, 1.3), (1.0, 1.9, 2.4))


VIEWS = {"hero": ((-9, -15.5, 4.6), (0.3, -0.5, 2.7), 42, None), "close": ((-4.6, -11, 4.4), (0, -4.2, 3.2), 40, None), "wall": ((-5, -25, 7), (-1.0, 4, 6.0), 44, None), "top": ((-4, -10, 16), (0, 1.5, 2), 42, None)}
AVATAR = (5.4, -6.0, 0)
READY = merge({"Pelvis": (-2, 0, 0), "Neck": (4, 0, 0), "Head": (6, 0, 0)}, {"Tail1": (10, 0, 0), "Tail2": (12, 0, -10), "Tail3": (12, 0, -16), "Tail4": (10, 0, -20), "Tail5": (6, 0, -20)})
STANCE = {n: ((0, 0, 0), (0, 0, 0)) for n in LEGS}
FLAT = {"Crest1": (-34, 0, 0), "Crest2": (-40, 0, 0), "Crest3": (-34, 0, 0), "Crest4": (-28, 0, 0)}
PELVIS = arr(SPINE[0][1])
SLEEP = merge({"Pelvis": (*m_euler(ON_WALL), *(AT_WALL - PELVIS)), "Torso": (0, 0, 5), "Chest": (0, 0, -6), "Neck": (-6, 0, -5), "Head": (-4, 0, 4), "Tail1": (-3, 0, -4), "Tail2": (-3, 0, 6), "Tail3": (-2, 0, 8), "Tail4": (-2, 0, 4), "Tail5": (0, 0, -4)}, FLAT)


def on_wall(rig):
    """Feet flat on the rock: wide apart, soles to the stone."""
    out = {}
    for n in LEGS:
        s = 1 if n.endswith("L") else -1
        p = rig.rest(n) + arr((s * 0.55, 0.9 if n[0] == "B" else -0.5, 0))
        q = AT_WALL + ON_WALL @ (p - PELVIS)
        q[1] = FACE - 0.50
        out[n] = (tuple(q - rig.rest(n)), tuple(m_euler(ON_WALL)))
    return out


def clips(rig):
    DEN = on_wall(rig)
    b = Beast(rig, 6, READY, STANCE, SLEEP, DEN, spine=("Pelvis", "Torso", "Chest", "Head"), tail=("Tail1", "Tail2", "Tail3", "Tail4", "Tail5"), lag=(60, 8, 0.7), channels=("eye", "seam"))

    def after(c):
        c.show(0, "plate1", False).show(0, "plate2", False)
        return c

    d = b.asleep("Dormant", 6, True)
    w6 = 2 * math.pi / 6
    d.add(lambda t: {"Torso": (0.8 * math.sin(w6 * t), 0, 0), "Tail4": (0, 0, 2.0 * max(0, math.sin(w6 * t)) ** 5)})
    d.light(0, "seam", 0.30).light(2.2, "seam", 0.75).light(4.4, "seam", 0.34).light(6, "seam", 0.30)
    b.out.append(d)

    T = 4.8
    c = b.asleep("Reveal", T)
    for t, v in ((0.0, 0.30), (0.4, 1.3), (0.7, 0.5), (1.1, 1.5), (2.2, 0.9), (T, 0.85)):
        c.light(t, "seam", v)
    c.light(0.75, "eye", 0).light(0.9, "eye", 1.6).light(T, "eye", 1.0)
    # the head first, then the blades, then the tail lets go
    c.key(0.8, "Head", r=SLEEP["Head"]).key(1.05, "Head", r=(-26, 0, -18), ease="out").key(1.55, "Head", r=(-20, 0, 24), ease="io").key(1.95, "Head", r=(-14, 0, 6), ease="io")
    for i in range(4):
        n = f"Crest{i + 1}"
        t0 = 1.0 + 0.10 * i
        c.key(t0, n, r=FLAT[n]).key(t0 + 0.24, n, r=(9, 0, 0), ease="over").key(t0 + 0.6, n, r=(0, 0, 0))
    for i in range(5):
        n = f"Tail{i + 1}"
        r = arr(SLEEP[n][:3])
        c.key(1.3 + 0.05 * i, n, r=r).key(1.62 + 0.05 * i, n, r=(20, 0, 10 - 3 * i), ease="out").key(1.95 + 0.05 * i, n, r=(8, 0, -14), ease="io")
    for n, t0, s in (("Plate1", 1.0, 1), ("Plate2", 1.25, -1)):  # the sheets over its legs come off and fall
        c.key(t0 - 0.25, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0, n, r=(5, 0, 1.5 * s), p=(0, -0.35, 0)).key(t0 + 0.72, n, r=(64, 8 * s, 10 * s), p=(0.3 * s, -2.6, -9.5), ease="in")
        c.show(0, "plate" + n[-1], True).show(t0 + 0.78, "plate" + n[-1], False)
    # the drop: it turns in the air and lands facing whoever woke it
    land = arr((0.9, 4.6, 0))
    turn = euler(0, 0, 14)
    way = track([(1.9, AT_WALL, ON_WALL), (2.02, AT_WALL + (0, 0.15, -0.1), ON_WALL), (2.28, arr((-0.2, 6.6, 6.2)), basis((-0.25, 1, 0.5), (0, -0.5, 1))), (2.62, PELVIS + land + (0, 0, -0.55), turn), (2.85, PELVIS + land + (0, -0.3, -0.1), turn), (3.25, PELVIS + (0.9, 2.2, 0.05), euler(0, 0, 8)), (3.75, PELVIS + (0, -0.25, -0.35), euler(3, 0, -4)), (4.15, PELVIS, euler(-2, 0, 0))])
    c.pin("Pelvis", lambda t: (*way(t), 1.0) if t > 1.9 else (np.eye(3), (0, 0, 0), 0.0))
    for n in LEGS:
        p, r = DEN[n]
        air = (2.04, 2.10) if n[0] == "F" else (2.10, 2.16)
        c.feet[n]["w"] = [(0.0, np.array([1.0]), "io"), (air[0], np.array([1.0]), "io"), (air[1], np.array([0.0]), "io"), (2.42, np.array([0.0]), "io"), (2.58, np.array([1.0]), "io")]
        at = (euler(0, 0, 14) @ (rig.rest(n) - PELVIS * (1, 1, 0))) + PELVIS * (1, 1, 0) + land - rig.rest(n)
        c.foot(2.2, n, p=p, r=r).foot(2.25, n, p=tuple(at), r=(0, 0, 14))
        # the run: two strides each, diagonal pairs
        ph = 0.0 if n in ("F_L", "B_R") else 0.17
        c.step(2.78 + ph, 3.02 + ph, n, (0.9, 2.6, 0), 0.7, turn=(0, 0, 8), toe=14)
        c.step(3.14 + ph, 3.38 + ph, n, (0.35, 0.5, 0), 0.7, turn=(0, 0, 0), toe=14)
        c.step(3.50 + ph, 3.70 + ph, n, (0, 0, 0), 0.4, toe=8)
        c.mark(2.60, "FOOT_" + n).mark(3.02 + ph, "FOOT_" + n).mark(3.38 + ph, "FOOT_" + n)
    for t, f, k2 in ((2.15, 22, -34), (2.55, -12, 22)):  # legs gather in the air and reach for the ground
        for x in ("_L", "_R"):
            c.key(t, "F1" + x, r=(f, 0, 0)).key(t, "F2" + x, r=(k2, 0, 0)).key(t, "B1" + x, r=(-f, 0, 0)).key(t, "B2" + x, r=(-k2, 0, 0))
    for j, a in (("Torso", 9), ("Chest", -7)):
        c.key(1.9, j, r=SLEEP[j][:3]).key(2.3, j, r=(a * 0.6, 0, 0)).key(2.65, j, r=(-a * 0.5, 0, 0)).key(3.1, j, r=(0, 0, a)).key(3.45, j, r=(0, 0, -a)).key(3.9, j, r=(0, 0, a * 0.3)).key(T, j, r=(0, 0, 0))
    c.key(2.3, "Neck", r=(-10, 0, 0)).key(2.7, "Neck", r=(-4, 0, 0)).key(3.8, "Neck", r=(8, 0, 0)).key(T, "Neck", r=READY["Neck"])
    c.key(2.4, "Head", r=(-12, 0, 0)).key(3.5, "Head", r=(-2, 0, 0)).key(3.95, "Head", r=(8, 0, 16), ease="out").key(4.4, "Head", r=(2, 0, -10), ease="io").key(T, "Head", r=READY["Head"])
    for i in range(5):
        n = f"Tail{i + 1}"
        e = arr(READY[n])
        c.key(2.35 + 0.04 * i, n, r=(14, 0, 8)).key(2.8 + 0.05 * i, n, r=(4, 0, -9)).key(3.2 + 0.05 * i, n, r=(5, 0, 9)).key(3.7 + 0.05 * i, n, r=e + (7, 0, 8), ease="io").key(4.4, n, r=e)
    for t, m in ((0.0, "DISCOVERED"), (0.3, "OMEN_START"), (0.9, "EYE_REVEAL"), (1.0, "PART_RELEASE"), (1.9, "LEAP"), (2.6, "LANDED"), (4.1, "ASSEMBLED"), (4.7, "AWAKE_READY")):
        c.mark(t, m)
    b.out.append(c)

    crest = lambda t, w, a=1.0: {f"Crest{i}": (a * 2.2 * math.sin(w * t - 0.6 * i), 0, 0) for i in (1, 2, 3, 4)}
    after(b.idle(6, 0.9, 1.3, extra=lambda t: {**crest(t, 2 * w6), "Jaw": (2.0 * max(0, math.sin(2 * w6 * t)) ** 3, 0, 0)}))
    after(b.look(5, (3, 7, 12, 22)))
    global STEP
    wl = 2 * math.pi / 0.62
    STEP = b.walk({"F_L": 0.0, "B_R": 0.04, "F_R": 0.5, "B_L": 0.54}, 2.9, 0.62, 0.85, 0.52, 16, bob=0.6, twist=1.7, roll=0.8, pitch=0.7, drop=0.28, extra=lambda t: merge(crest(t, 2 * wl, 0.6), {"Torso": (0, 0, -3 * math.cos(wl * t))}))
    after(b.out[-1])
    # the tail winds up to one side and comes round in a short leap
    up = {"Pelvis": (3, 0, 20, -0.2, 0.5, -0.55), "Torso": (0, 0, 8), "Chest": (-3, 0, 8), "Neck": (0, 0, 6), "Head": (-4, 0, -26), **{f"Tail{i}": (4, 0, 17) for i in (1, 2, 3, 4, 5)}, **{f"Crest{i}": (8, 0, 0) for i in (1, 2, 3, 4)}}
    hit = {"Pelvis": (-4, -6, -34, 0.3, 0.2, 0.15), "Torso": (0, 0, -10), "Chest": (0, 0, -8), "Neck": (0, 0, -6), "Head": (-4, 0, 30), **{f"Tail{i}": (1, 0, -21) for i in (1, 2, 3, 4, 5)}}

    def place(yaw, extra=(0, 0, 0)):
        m = euler(0, 0, yaw)
        q = PELVIS * (1, 1, 0)
        return {n: (tuple(m @ (rig.rest(n) - q) + q - rig.rest(n) + arr(extra)), (0, 0, yaw)) for n in LEGS}

    for q in b.strike(up, hit, feet=place(12), feet2=place(-22), t=(0.75, 0.30, 1.2), hop=0.9, glow="seam", late={f"Tail{i}": 0.03 * i for i in (1, 2, 3, 4, 5)}):
        after(q)
    after(b.stagger({"Pelvis": (-8, 10, 10, 0.4, 0.8, -0.5), "Chest": (-8, 0, 8), "Neck": (-8, 0, 8), "Head": (-16, 0, 16), "Tail1": (14, 0, -16), "Tail2": (10, 0, -12), **{f"Crest{i}": (-22, 0, 0) for i in (1, 2, 3, 4)}}, 1.2))
    b.core({"Pelvis": (-16, 0, 0, 0, 0.3, 0.35), "Chest": (-10, 0, 0), "Neck": (6, 0, 0), "Head": (14, 0, 0), **{f"Crest{i}": (24, 0, 0) for i in (1, 2, 3, 4)}}, 0.8)
    for q in b.out[-2:]:
        after(q)
    return b.out


STEP = dict(stride=2.9 / 0.52, seconds=0.62)
RESET_SECONDS = 3.6
LOOK = {"Chest": (0.25, 10, 4), "Neck": (0.5, 20, 8), "Head": (1.0, 34, 16)}
MAPPING = {"ROCK_FACE": ["Root"], "ROCK_SHEETS": ["Plate1", "Plate2"], "LIT_VEIN": ["Crest1", "Crest2", "Crest3", "Crest4"], "SHAPE_IN_THE_ROCK": ["Pelvis", "Torso", "Chest", "Neck", "Head", "Jaw"], "END_OF_THE_VEIN": ["Tail1", "Tail2", "Tail3", "Tail4", "Tail5"], "CRACKS": [f"{n}{i}{x}" for n in "FB" for i in (1, 2, 3) for x in ("_L", "_R")]}
LAMPS = [dict(socket="CoreExpose", channel="seam", color="#FFAA3C", range=11, power=1.6)]
NOTES = {"clips": "Wall-crawl is the Locomotion on a wall field, pause = ReadyIdle, tail sweep = TelegraphPreview and ActionPreview, short leap = the fall of the Reveal, reattach = Reset."}
FX = {"Reveal": [dict(t=0.9, kind="dust", socket="WallDust", size=1.1, seconds=0.9, wide=7, rate=1.0, color="#D9A877"), dict(t=1.0, kind="sand", socket="WallDust", size=0.9, seconds=1.2, wide=8, rate=1.4), dict(t=2.6, kind="dust", socket="SpawnDust", size=1.0, seconds=0.25, wide=6, rate=2, color="#E2BC84")],
      "ActionPreview": [dict(t=0.3, kind="dust", socket="SpawnDust", size=1.1, seconds=0.25, wide=6, rate=2, color="#E2BC84")]}
