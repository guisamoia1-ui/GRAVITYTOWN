"""living: the places of the Living Island (GT-RESET-03). Opened for it: board 05-LIFE-LAW C05 (a gallery under the island, arches
carried by the rock), GT-R03-GI-01 (session modules: gold frames, light of cyan) and 03-KIT for the architecture.

    LowerGallery   a lookout over the bay of the Heart; two stairs go down the cliff to a gallery under it and a sanctuary in a bay
                   of its own. Origin: the floor of the gallery, on the line of the rim; the plaza lies 20 studs above.
    PulseDais      where the Orbital Pulse is steadied: a round floor, a ring above it that is the floor while gravity pulls UP
    PulseOrb, StarMap, SessionArrow, SessionPlate, RoofMark   things that the client shows and takes away
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from landmarks_common import *

F, C, TOP = 0.0, 15.0, 20.0  # floor of the gallery, its ceiling, the lookout
IN, OUT = 8.0, 25.0  # studs from the rim: the wall before the rock, the outer edge


def deck_edge(m, points, high=1.8, size=1.5):
    """The moulded edge of a floor: `points` along its top, the void on the right hand."""
    strip(m, TRIM, [(p[0], p[1], p[2] - high) for p in points], [(0, 0), (0.18, 0.06), (0.24, 0.4), (0.62 * size * 0.6, 0.7), (0.62 * size * 0.7, high), (0, high)], smooth=20)
    strip(m, BRASS, [(p[0], p[1], p[2] - high * 0.62) for p in points], [(0.5 * size * 0.6, 0), (0.72 * size * 0.62, 0.05), (0.72 * size * 0.62, 0.3), (0.5 * size * 0.6, 0.34)], ao=False)


def floor(m, x0, x1, d0, d1, z, thick=1.8, under=True):
    slab(m, "MarblePaving", x0, x1, -d1, -d0, z - 0.4, z, skip="dlrfb", ao=True)
    if under:
        slab(m, STONE, x0, x1, -d1, -d0, z - thick, z - 0.4, skip="t")
    solid(m, ((x0 + x1) / 2, -(d0 + d1) / 2, z - thick / 2), (x1 - x0, d1 - d0, thick))


def console(m, x, d0, d1, z, drop, half=1.1, n=6, line=True):
    """A quarter arch of stone that carries an edge (d1, z) from the rock (d0, z - drop): the visible anchor of the gallery."""
    run = d1 - d0
    pts = [(d0 + run * (1 - math.cos(math.pi / 2 * i / n)), z - drop + drop * math.sin(math.pi / 2 * i / n)) for i in range(n + 1)]
    v, f = [], []
    for s in (-1, 1):
        v += [(x + s * half, -d, h) for d, h in pts] + [(x + s * half, -d0 + 3, z), (x + s * half, -d0 + 3, z - drop)]
    k = n + 3
    fan = [(k - 1, i, i + 1) for i in range(0, 1)] + [(k - 2, k - 1, i) for i in range(0, 0)]
    for i in range(n):
        fan.append((k - 2, i, i + 1) if i else (k - 2, k - 1, 0))
    fan.append((k - 2, 0, 1))
    seen, tri = set(), []
    for t in fan:
        if t not in seen and len(set(t)) == 3:
            seen.add(t)
            tri.append(t)
    f += [tuple(reversed(t)) for t in tri] + [tuple(k + i for i in t) for t in tri]
    f += [(i, i + 1, k + i + 1, k + i) for i in range(n)]
    m.mesh(STONE, v, f, smooth=25)
    if line:
        w = [(x + s * 0.3, -d - 0.12, h - 0.16) for s in (-1, 1) for d, h in pts]
        m.mesh(BRASS, w, [(i, i + 1, n + 1 + i + 1, n + 1 + i) for i in range(n)], ao=False, smooth=40)


def bay(m, r0, z, a0, a1, n, d=OUT):
    """Points of the round front, from a0 to a1 degrees (270 points at the Heart)."""
    return [(math.cos(math.radians(a0 + (a1 - a0) * i / n)) * r0, -d + math.sin(math.radians(a0 + (a1 - a0) * i / n)) * r0, z) for i in range(n + 1)]


R = 13.0  # of the round front


def wall_lamp(m, x, y, z):
    """A lantern on a bracket of brass before a wall that looks along -y; it is read as well by who stands on the ceiling."""
    m.box(BRASS, (x, y - 0.08, z + 0.5), (0.7, 0.16, 1.5), skip="b", ao=False)
    m.sweep(BRASS, [Vector((x, y - 0.1, z + 0.9)), Vector((x, y - 0.8, z + 1.5)), Vector((x, y - 1.5, z + 1.35))], [(-0.09, -0.09), (0.09, -0.09), (0.09, 0.09), (-0.09, 0.09)], up=Vector((1, 0, 0)), caps=False, ao=False)
    at = (x, y - 1.5, z)
    m.lathe("LampLit", [(0.3, -0.75), (0.46, 0.6)], at, 6, smooth=20, ao=False)
    m.lathe(BRASS, [(0, -1.1), (0.16, -0.95), (0.4, -0.8), (0.38, -0.7)], at, 6, smooth=20, ao=False)
    m.lathe("EnamelTeal", [(0.66, 0.6), (0.6, 0.72), (0.28, 1.05), (0.1, 1.3), (0, 1.45)], at, 6, smooth=20)
    for i in range(6):
        c, s = math.cos(math.radians(i * 60)), math.sin(math.radians(i * 60))
        m.cylinder(BRASS, (x + c * 0.34, y - 1.5 + s * 0.34, z - 0.75), (x + c * 0.5, y - 1.5 + s * 0.5, z + 0.62), 0.045, sides=4, caps=False, ao=False)


def grown(m):
    """What grows in the gallery (board GT-RESET02 04-LANDMARKS, "hidden route"): white flowers in troughs along the wall, green
    that climbs down from its crown, lilac over the great openings, and a fringe under the round front, seen from the bridge."""
    for s in (-1, 1):
        for i, x in enumerate((35.4, 47.0, 59.0)):
            planter(m, (s * x, -9.5, F), 5.0, 1.8, 1.5, flowers=WHITES[i % 3], seed=i + 60 + s)
            solid(m, (s * x, -9.5, F + 0.9), (5.4, 2.2, 1.8))
            wall_lamp(m, s * x, -IN, 9.6)
        planter(m, (s * 11.0, -9.5, F), 2.8, 1.8, 1.5, flowers=WHITES[0], seed=70 + s)
        solid(m, (s * 11.0, -9.5, F + 0.9), (3.2, 2.2, 1.8))
        wall_lamp(m, s * 4.9, -IN, 9.6)
        for i, (x0, x1, drop) in enumerate(((13.4, 20.4, 6.0), (26.0, 33.6, 7.5), (43.4, 50.6, 4.5), (55.6, 62.4, 5.5))):
            vines(m, (s * x0, -IN, C - 0.3), (s * x1, -IN, C - 0.3), drop, 2.0, 2.2, seed=80 + i + 5 * s, flowers=WHITES[i % 3] if i % 2 else None)
        wisteria(m, (s * 16.0, -OUT - 0.3, C - 0.3), (s * 29.4, -OUT - 0.3, C - 0.3), 4.4, 1.9, 1.5, seed=90 + s, green=0.35)
        wisteria(m, (s * 16.0, -OUT + 2.1, C - 0.2), (s * 29.4, -OUT + 2.1, C - 0.2), 3.8, 2.1, 1.5, yaw=180, seed=94 + s, green=0.5)
        vines(m, (s * 31, -16.9, F - 0.3), (s * 59, -16.9, F - 0.3), 5.0, 2.4, 3.4, seed=97 + s)
    around_ = bay(m, R + 0.75, F - 0.25, 184, 356, 9)
    for i in range(9):
        a = 184 + 172 * (i + 0.5) / 9
        vines(m, around_[i], around_[i + 1], 6.5 if i % 2 else 4.5, 2.3, 2.0, yaw=a + 90, seed=100 + i, flowers=WHITES[i % 3])
    for i, a in enumerate((198, 234, 270, 306, 342)):  # a basket outside each low rail
        p = bay(m, R + 0.1, F + 0.7, a, a, 1)[0]
        bloom(m, (0, 0, 0), (2.5, 0.7, 0.9), 12, 8, 0.8, 0.6, WHITES if i % 2 else HYDRANGEA, seed=110 + i, matrix=Matrix.Translation(p) @ Matrix.Rotation(math.radians(a + 90), 4, "Z"))


def gallery():
    m = Model("LowerGallery")
    # --- the lookout, level with the square
    slab(m, "StonePaving", -33, 33, -OUT, 9, TOP - 0.4, TOP + 0.06, skip="d")
    slab(m, STONE, -33, 33, -OUT, -IN, C, TOP - 0.4, skip="tb")
    slab(m, STONE, -33, 33, -IN, 0, TOP - 2, TOP - 0.4, skip="tb")
    solid(m, (0, -8, TOP - 1), (66, 34, 2))
    solid(m, (0, -(IN + OUT) / 2, (C + TOP) / 2), (66, OUT - IN, TOP - C))
    front = bay(m, R + 0.6, 0, 180, 360, 14)
    top = [(p[0], p[1], TOP + 0.06) for p in front]
    m.mesh("StonePaving", [(0, -OUT, TOP + 0.06)] + top, [(0, i, i + 1) for i in range(1, len(top))])
    m.mesh(STONE, [(0, -OUT, C)] + [(p[0], p[1], C) for p in front], [(0, i + 1, i) for i in range(1, len(front))])
    m.mesh(STONE, [(p[0], p[1], C) for p in front] + [(p[0], p[1], TOP) for p in front], [(i, i + 1, len(front) + i + 1, len(front) + i) for i in range(len(front) - 1)], smooth=30)
    for x, d, w, e in ((0, OUT + 4.6, 24.6, 9.2), (0, OUT + 10.4, 15.5, 5.0)):
        solid(m, (x, -d, (C + TOP) / 2), (w, e, TOP - C))
    line = [(-33, -IN, TOP), (-33, -OUT, TOP), (-R - 0.6, -OUT, TOP)] + [(p[0], p[1], TOP) for p in front][1:-1] + [(R + 0.6, -OUT, TOP), (33, -OUT, TOP), (33, -IN, TOP)]
    crownline(m, [(p[0], p[1], TOP - 1.55) for p in line[1:-1]], 1.5, closed=False)
    crownline(m, [(p[0], p[1], C + 0.1) for p in line[1:-1]], 0.9, closed=False)
    for x in (-27.5, -22, -16.5, 16.5, 22, 27.5):  # lamps and medallions between the two mouldings
        lamp_box(m, Matrix.Translation((x, -OUT, C + 2.5)), 2.4, 0.7)
    for a in range(200, 341, 28):
        p = bay(m, R + 0.6, C + 2.5, a, a, 1)[0]
        lamp_box(m, Matrix.Translation(p) @ Matrix.Rotation(math.radians(a + 90), 4, "Z"), 2.0, 0.7)
    rail(m, [(-33, -OUT + 0.4, TOP), (-R - 0.2, -OUT + 0.4, TOP)], every=9)
    rail(m, bay(m, R + 0.1, TOP, 182, 358, 6), every=9)
    rail(m, [(R + 0.2, -OUT + 0.4, TOP), (33, -OUT + 0.4, TOP)], every=9)
    for s in (-1, 1):
        solid(m, (s * 23, -OUT + 0.4, TOP + 1.7), (20, 1.0, 3.4))
        rail(m, [(s * 32.4, 7.5, TOP), (s * 32.4, -16.4, TOP)], every=9)  # to the stairs it is open
        solid(m, (s * 32.4, -4.4, TOP + 1.7), (1.0, 24, 3.4))
    solid_wall(m, R + 0.1, 0.9, TOP, TOP + 3.4, (0, -OUT), 8, (180, 360))
    emblem(m, (0, -OUT - 1, TOP + 0.16), 6.4, material=BRASS, flat=True, thick=0.16)
    for x in (-24, 24):
        planter(m, (x, -13, TOP), 7, 3.2, 1.7, seed=int(x) + 40)
        solid(m, (x, -13, TOP + 0.9), (7, 3.2, 1.8))
    # --- the gallery under it
    slab(m, ASHLAR, -72, 72, -IN, -IN + 1.5, -2.0, C + 1.8, skip="bd")
    solid(m, (0, -IN + 1.2, (C - 2) / 2), (144, 2.4, C + 2))
    floor(m, -R, R, IN, OUT, F)
    pts = bay(m, R, F, 180, 360, 14)
    m.mesh("MarblePaving", [(0, -OUT, F)] + pts, [(0, i, i + 1) for i in range(1, len(pts))])
    for d, w, e in ((OUT + 4.4, 23.6, 8.8), (OUT + 10, 14.8, 4.8)):
        solid(m, (0, -d, F - 0.9), (w, e, 1.8))
    deck_edge(m, [(-R, -IN, F), (-R, -OUT, F)] + pts[1:-1] + [(R, -OUT, F), (R, -IN, F)])
    band(m, 0, [("Paint", [(9.6, 0.05), (9.1, 0.05)])], circle(32), at=(0, -OUT + 1, F), ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, 0, [("GlowTeal", [(4.9, 0.05), (4.6, 0.05)])], circle(24), at=(0, -OUT + 1, F), ao=False)
    # the cone that carries the bay, out of the rock
    rows, k = 7, 16
    v, f = [], []
    for j in range(rows + 1):
        t = j / rows
        e = 1 - math.sqrt(max(0.0, 1 - (1 - t) ** 2)) * 0.86 - 0.14 * (1 - t)
        r, d, z = 3.2 + (R + 0.1 - 3.2) * (t ** 0.62), IN + 2 + (OUT - IN - 2) * t, -30 + 28.2 * (t ** 1.35)
        v += [(math.cos(math.radians(170 + 200 * i / k)) * r, -d + math.sin(math.radians(170 + 200 * i / k)) * r, z) for i in range(k + 1)]
        if j:
            f += [((j - 1) * (k + 1) + i, (j - 1) * (k + 1) + i + 1, j * (k + 1) + i + 1, j * (k + 1) + i) for i in range(k)]
    m.mesh(STONE, v, f, smooth=60)
    for i in range(0, k + 1, 2):  # its ribs, which end in one drop of brass
        a = [Vector(v[j * (k + 1) + i]) for j in range(rows + 1)]
        g = math.radians(170 + 200 * i / k)
        o = Vector((math.cos(g), math.sin(g), -0.5)).normalized()
        w = Vector((-math.sin(g), math.cos(g), 0)) * 0.42
        q = [p + s * w + o * h for p in a for s, h in ((-1, -0.2), (-1, 0.75), (1, 0.75), (1, -0.2))]
        m.mesh(TRIM, q, [(b * 4 + e, b * 4 + 4 + e, b * 4 + 5 + e, b * 4 + 1 + e) for b in range(rows) for e in range(3)], smooth=20)
    m.lathe(BRASS, [(0, -36), (0.9, -34.6), (0.5, -33.4), (2.1, -32), (3.5, -30.4), (3.1, -29.4)], (0, -IN - 2, 0), 12, smooth=50, ao=False)
    solid(m, (0, -20, -7), (15, 16, 10.4))
    # its columns, arches and low rail
    for a in (180, 216, 252, 288, 324, 360):
        x, y, _ = bay(m, R - 1.1, 0, a, a, 1)[0]
        column_lite(m, x, y, F, C, 0.72)
        solid(m, (x, y, (F + C) / 2), (1.5, 1.5, C - F), a)
    ends = [216 + i * 36 for i in range(4)]
    for a, b in zip([180] + ends, ends + [360]):
        g = (a + b) / 2
        x, y, _ = bay(m, (R - 1.1) * math.cos(math.radians(18)), 0, g, g, 1)[0]
        w = 2 * (R - 1.1) * math.sin(math.radians(18))
        arch(m, (x, y, 7.4), w, C - 7.4, w / 2 - 0.9, 1.6, 0.9, "round", g + 90, 8, w / 2 - 1.2, mould=0.45)
        q = bay(m, R - 0.9, F, a + 4, b - 4, 1)
        rail(m, q, every=12, lamps=False)
        solid(m, (x, y, 1.7), (w - 2, 0.8, 3.4), g + 90)
    for s in (-1, 1):  # the great openings over the broken floor, where one sees the clouds between the two halves
        arch(m, (s * 22.6, -OUT + 0.9, -0.0), 19.2, C, 7.7, 5.3, 1.7, "round", 0, 14, mould=0.8)
        for x in (s * 14.2, s * 31.0):
            solid(m, (x, -OUT + 0.9, C / 2), (2.0, 1.8, C))
    # the wall: niches of teal glaze with the orbit, lamps, banners beside the sanctuary
    for x in (-23, 23, -41, 41, -53, 53, -65, 65):
        opening(m, (x, -IN, 1.6), 3.0, 5.4, 0, "pointed", n=5, bars=2, cross=2, tone=("#2f7f86", "#123c46"), sill=True)
    for x in (-9.2, 9.2):
        banner(m, (x, -IN, 13.4), 4.2, 9.0, wave=0.12)
    opening(m, (0, -IN, 0.2), 3.6, 7.0, 0, "round", n=8, bars=1, cross=0, tone=("#2f7f86", "#0e2f3a"), sill=False)
    # the two walks behind the stairs, and the stairs
    for s in (-1, 1):
        a, b = (30, 71) if s > 0 else (-71, -30)
        floor(m, a, b, IN, 16.4, F)
        c, e = (30, 33.4) if s > 0 else (-33.4, -30)
        floor(m, c, e, 16.4, OUT, F)
        c, e = (60, 71) if s > 0 else (-71, -60)
        floor(m, c, e, 16.4, OUT, F)
        edge = [(s * 30, -IN, F), (s * 30, -OUT, F), (s * 33.4, -OUT, F), (s * 33.4, -16.4, F), (s * 60, -16.4, F), (s * 60, -OUT, F), (s * 71, -OUT, F), (s * 71, -IN, F)]
        deck_edge(m, edge if s > 0 else edge[::-1])
        a, b = (33, 71.6) if s > 0 else (-71.6, -33)
        slab(m, STONE, a, b, -16.9, -IN, C, C + 1.6, skip="b")
        solid(m, ((a + b) / 2, -(IN + 16.9) / 2, C + 0.8), (b - a, 16.9 - IN, 1.6))
        c, e = (60.4, 71.6) if s > 0 else (-71.6, -60.4)
        slab(m, STONE, c, e, -OUT, -16.9, C, C + 1.6)
        solid(m, ((c + e) / 2, -(OUT + 16.9) / 2, C + 0.8), (e - c, OUT - 16.9, 1.6))
        lip = [(s * 33, -16.9, C + 0.2), (s * 60.4, -16.9, C + 0.2), (s * 60.4, -OUT, C + 0.2), (s * 71.6, -OUT, C + 0.2), (s * 71.6, -IN, C + 0.2)]
        crownline(m, lip if s > 0 else lip[::-1], 1.4, closed=False)
        for i in range(3):
            x = s * (33.4 + 4.43 + 8.86 * i)
            arch(m, (x, -16.0, F), 8.86, C, 3.4, 7.0, 1.0, "round", 0, 8, mould=0.45, brass=False)
        for i in range(4):
            solid(m, (s * (33.4 + 8.86 * i), -16.0, C / 2), (1.9, 1.1, C))
        arch(m, (s * 65.8, -OUT + 0.7, F), 11.6, C, 4.2, 6.6, 1.2, "round", 0, 10, mould=0.6)
        rail(m, [(s * 65.8 - 4.2, -OUT + 0.7, F), (s * 65.8 + 4.2, -OUT + 0.7, F)], every=9)
        solid(m, (s * 65.8, -OUT + 0.7, 1.7), (8.6, 0.9, 3.4))
        for x in (s * 60.6, s * 71.0):
            solid(m, (x, -OUT + 0.7, C / 2), (1.6, 1.4, C))
        slab(m, ASHLAR, min(s * 70.6, s * 71.4), max(s * 70.6, s * 71.4), -OUT, -IN, F, C, skip="td")
        solid(m, (s * 71, -(IN + OUT) / 2, C / 2), (0.8, OUT - IN, C))
        opening(m, (s * 70.6, -16.5, 1.8), 3.2, 5.2, -90 * s, "pointed", n=5, tone=("#8fd0d6", "#2f7f86"))
        # the flight: 20 studs in 27
        n, x0, run = 20, 33.0, 27.0
        for i in range(n):
            x = s * (x0 + run * (i + 0.5) / n)
            m.box(TRIM, (x, -20.9, TOP - (i + 1) * TOP / n + 0.5 * TOP / n + 0.0), (run / n + 0.06, 7.6, TOP / n), skip="db" if s > 0 else "db")
        lean = math.atan2(TOP, run)
        mid = Vector((s * (x0 + run / 2), -20.9, TOP / 2 + 0.42))
        turn_ = Matrix.Rotation(lean * s, 4, "Y")
        m.solid_frame(Matrix.Translation(mid) @ turn_ @ Matrix.Translation((0, 0, -0.8)), (math.hypot(run, TOP), 7.8, 1.6))
        for d in (16.9, 24.9):  # its two strings, each a flat arch
            v, k = [], 9
            for q in (-0.45, 0.45):
                for i in range(k):
                    t = i / (k - 1)
                    v += [(s * (x0 + run * t), -d + q, TOP * (1 - t) + 1.3), (s * (x0 + run * t), -d + q, TOP * (1 - t) - 2.2 - 2.6 * (2 * t - 1) ** 2)]
            f = []
            for i in range(k - 1):
                a_, b_ = i * 2, i * 2 + 2
                f += [(a_, a_ + 1, b_ + 1, b_), (2 * k + a_, 2 * k + b_, 2 * k + b_ + 1, 2 * k + a_ + 1), (a_, b_, 2 * k + b_, 2 * k + a_), (a_ + 1, 2 * k + a_ + 1, 2 * k + b_ + 1, b_ + 1)]
            m.mesh(STONE, v, f if s < 0 else [t[::-1] for t in f], smooth=20)
        rail(m, [(s * 33.2, -24.9, TOP + 1.2), (s * 60.0, -24.9, 1.3)], every=9.2, high=3.0)
        m.solid_frame(Matrix.Translation((s * (x0 + run / 2), -24.9, TOP / 2 + 2.6)) @ turn_, (math.hypot(run, TOP), 0.9, 3.2))
        m.solid_frame(Matrix.Translation((s * (x0 + run / 2), -16.9, TOP / 2 + 0.6)) @ turn_, (math.hypot(run, TOP), 0.9, 2.2))
        # what carries it all: consoles out of the cliff
        for x, d in ((31.7, OUT), (42.3, 16.4), (51.2, 16.4), (61.4, OUT), (69.9, OUT)):
            console(m, s * x, IN, d, F - 1.8, 13 + (d - 16) * 0.8)
        o = wisteria(m, (s * 34, -16.95, C + 1.7), (s * 59, -16.95, C + 1.7), 4.2, 2.1, 1.5, seed=9 + s, green=0.55)
        vines(m, (s * 61, -OUT, F), (s * 71, -OUT, F), 7, seed=4 + s)
        wisteria(m, (s * 15, -OUT - 0.7, TOP + 0.3), (s * 32, -OUT - 0.7, TOP + 0.3), 3.6, 2.2, 1.5, seed=3 + s, green=0.5)
        # the gate over the head of the stair: a hoop of brass with a star of the map below in its crown, seen from the square
        for d in (16.0, 25.8):
            m.box(TRIM, (s * 32.4, -d, TOP + 2.2), (1.7, 1.7, 4.4), skip="b")
            m.box(BRASS, (s * 32.4, -d, TOP + 4.6), (2.1, 2.1, 0.4), ao=False)
            solid(m, (s * 32.4, -d, TOP + 2.4), (1.7, 1.7, 4.8))
        hoop = [Vector((s * 32.4, -20.9 + 4.9 * math.cos(math.pi * i / 14), TOP + 4.8 + 4.9 * math.sin(math.pi * i / 14))) for i in range(15)]
        m.sweep(BRASS, hoop, [(-0.3, -0.2), (0.3, -0.2), (0.3, 0.2), (-0.3, 0.2)], up=Vector((s, 0, 0)), caps=False, ao=False)
        crown = Vector((s * 32.4, -20.9, TOP + 9.9))
        star = [crown + Vector((0, math.cos(math.pi * i / 4 + math.pi / 2), math.sin(math.pi * i / 4 + math.pi / 2))) * (2.5 if i % 2 == 0 and i % 4 == 0 else 1.7 if i % 2 == 0 else 0.55) for i in range(8)]
        for e in (-0.45, 0.45):
            tip = crown + Vector((e, 0, 0))
            m.mesh("GlowTeal", star + [tip], [((i + 1) % 8, i, 8) if e < 0 else (i, (i + 1) % 8, 8) for i in range(8)], ao=False)
    # the pedestal of the star map
    m.lathe(TRIM, [(3.0, 0), (3.0, 0.5), (2.4, 0.7), (2.4, 1.1)], (0, -OUT + 1, F), 8, smooth=20)
    m.lathe(STONE, [(1.5, 1.1), (1.25, 1.8), (1.1, 2.6), (1.7, 3.2)], (0, -OUT + 1, F), 8, smooth=20)
    m.lathe(BRASS, [(1.7, 3.2), (1.95, 3.3), (1.95, 3.6), (0, 3.6)], (0, -OUT + 1, F), 8, smooth=20, ao=False)
    solid(m, (0, -OUT + 1, 0.55), (4.8, 4.8, 1.1))
    solid(m, (0, -OUT + 1, 2.3), (2.9, 2.9, 2.6))
    grown(m)
    m.save(ao=0.55, reach=14, ground=None, preview=[((-62, -118, 26), (0, -14, 0), 34), ((52, -60, 8), (4, -18, 4), 46), ((-58, -12, 6), (0, -16, 5), 26), ((9, -33, 7), (-14, -8, 7), 24)])

    def simple(f):
        slab(f, "StonePaving", -33, 33, -OUT, 9, TOP - 5, TOP)
        f.lathe(STONE, [(R + 0.8, C), (R + 1.4, TOP), (0, TOP)], (0, -OUT, 0), 12, (180, 360))
        slab(f, STONE, -72, 72, -IN, -IN + 1.5, -2, C + 1.6)
        for s in (-1, 1):
            slab(f, STONE, min(s * 33, s * 72), max(s * 33, s * 72), -17, -IN, C, C + 1.8)
            slab(f, STONE, min(s * 60, s * 72), max(s * 60, s * 72), -OUT, -17, C, C + 1.8)
            slab(f, STONE, min(s * 30, s * 71), max(s * 30, s * 71), -16.4, -IN, -1.8, 0)
            slab(f, STONE, min(s * 60, s * 71), max(s * 60, s * 71), -OUT, -16.4, -1.8, 0)
            for x in (31, 42, 51, 60.6, 71):
                slab(f, STONE, s * x - 0.9, s * x + 0.9, -OUT if x > 60 or x < 32 else -16.6, -OUT + 1.6 if x > 60 or x < 32 else -15.2, 0, C)
            v = [(s * 33, -24.9, TOP + 3), (s * 33, -24.9, TOP - 5), (s * 60, -24.9, -5), (s * 60, -24.9, 3), (s * 33, -16.9, TOP), (s * 60, -16.9, 0)]
            f.mesh(STONE, v, [(0, 1, 2, 3), (3, 2, 1, 0), (0, 3, 5, 4), (4, 5, 3, 0)])
        for a in (180, 216, 252, 288, 324, 360):
            x, y, _ = bay(f, R - 1.1, 0, a, a, 1)[0]
            f.lathe(STONE, [(0.9, 0), (0.9, C)], (x, y, 0), 4)
        f.lathe(STONE, [(3.2, -30), (6.5, -18), (R, -1.8), (R + 0.6, 0), (0, 0)], (0, -OUT + 4, 0), 10)
    far("LowerGallery", simple, ground=None)


# --- where the Orbital Pulse is steadied ---------------------------------------------------------------------------------------------

DAIS, RING_IN, RING_OUT, RING_LOW, RING_HIGH = 24.0, 11.0, 25.0, 26.0, 29.0
ANCHORS = ((14.0, 270, 0), (18.0, 30, 1), (18.0, 150, 1))  # radius, angle, 1: hangs from the ring above


def socket(m, at, up):
    """The foot of an anchor: a tripod of brass on ivory; up 1 stands on a floor, -1 hangs from the ring."""
    first = len(m.objects)
    m.lathe(TRIM, [(2.6, 0), (2.6, 0.45), (2.0, 0.7), (2.0, 1.0)], (0, 0, 0), 8, smooth=20)
    m.lathe(STONE, [(1.5, 1.0), (1.1, 1.7), (0.95, 2.6), (1.35, 3.2)], (0, 0, 0), 8, smooth=20)
    for i in range(3):
        q = Matrix.Rotation(math.radians(120 * i), 4, "Z")
        m.mesh(BRASS, [q @ Vector(p) for p in ((1.2, -0.25, 3.0), (2.2, -0.2, 4.2), (2.0, 0, 5.6), (2.2, 0.2, 4.2), (1.2, 0.25, 3.0), (1.6, 0, 4.4))], [(0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 4, 5), (0, 4, 3, 1), (1, 3, 2)], ao=False)
    q = Matrix.Translation(at) @ (Matrix.Rotation(math.pi, 4, "X") if up < 0 else Matrix())
    grouped(m, q, first)
    solid(m, (at[0], at[1], at[2] + up * 0.5), (4.4, 4.4, 1.0))
    solid(m, (at[0], at[1], at[2] + up * 2.1), (2.6, 2.6, 2.2))


def dais():
    m = Model("PulseDais")
    t = circle(40)
    band(m, 0, [("MarblePaving", [(DAIS, 0), (19, 0), (12.6, 0)])], t, ao=False)
    o = band(m, 0, [("Paint", [(12.6, 0), (10.2, 0)])], t, ao=False)[0]
    o["gt_hex"] = "#1f6a70"
    band(m, 0, [("MarblePaving", [(10.2, 0), (0, 0)])], circle(24), ao=False)
    for a, b in ((12.75, 12.45), (10.35, 10.05), (22.6, 22.2)):
        band(m, 0, [("Paint", [(a, 0.04), (b, 0.04)])], t, ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, 0, [("GlowTeal", [(20.9, 0.05), (20.5, 0.05)])], t, ao=False)
    band(m, DAIS, [(TRIM, [(-0.6, -2.4), (0.1, -2.2), (0.3, -1.5)]), (BRASS, [(0.3, -1.5), (0.62, -1.42), (0.62, -1.0), (0.3, -0.92)]), (TRIM, [(0.3, -0.92), (0.8, -0.5), (0.8, 0.0), (0, 0)])], t)
    solid_drum(m, DAIS, -2.4, 0, boxes=6)
    # the bowl below, out of one stem that leans back into the island
    rows, k, v, f = 7, 24, [], []
    for j in range(rows + 1):
        q = j / rows
        r, y, z = 4 + (DAIS - 0.8 - 4) * q ** 1.7, 22 * (1 - q) ** 1.3, -34 + 31.7 * q ** 0.75
        v += [(math.cos(TAU * i / k) * r, y + math.sin(TAU * i / k) * r, z) for i in range(k)]
        if j:
            f += [((j - 1) * k + i, (j - 1) * k + (i + 1) % k, j * k + (i + 1) % k, j * k + i) for i in range(k)]
    m.mesh(STONE, v, f, smooth=60)
    for i in range(0, k, 2):
        g = TAU * i / k
        o, w = Vector((math.cos(g), math.sin(g), -0.6)).normalized(), Vector((-math.sin(g), math.cos(g), 0)) * 0.5
        a = [Vector(v[j * k + i]) for j in range(rows + 1)]
        q = [p + s * w + o * h for p in a for s, h in ((-1, -0.3), (-1, 1.1), (1, 1.1), (1, -0.3))]
        m.mesh(TRIM, q, [(b * 4 + e, b * 4 + 4 + e, b * 4 + 5 + e, b * 4 + 1 + e) for b in range(rows) for e in range(3)], smooth=20)
    solid_drum(m, 12, -11, -2.4, (0, 4), 2)
    # the walk to the island
    floor(m, -7, 7, -46, -22, 0)
    for s in (-1, 1):
        e = [(s * 7, 22, 0), (s * 7, 46, 0)]
        deck_edge(m, e if s > 0 else e[::-1])
        rail(m, [(s * 6.4, 25, 0), (s * 6.4, 45, 0)], every=7)
        solid(m, (s * 6.4, 35, 1.7), (1.0, 21, 3.4))
        console(m, s * 5.6, -47, -25, -1.8, 16, 0.9, line=False)
    # and its flight down to the grass
    flight(m, -7, 7, 60.5, -7.2, 7.2, 14.5, 11, back=True)
    m.solid_frame(Matrix.Translation((0, 53.25, -3.6 - 0.75)) @ Matrix.Rotation(-math.atan2(7.2, 14.5), 4, "X"), (14, math.hypot(7.2, 14.5), 1.6))
    for s in (-1, 1):
        w = [(x, y, z) for x in (s * 6.9, s * 8.0) for y, z in ((45.6, 1.0), (61.2, -6.6), (61.2, -10), (45.6, -10))]
        q = [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (3, 7, 4, 0)]
        m.mesh(TRIM, w, q if s < 0 else [t[::-1] for t in q], smooth=None)
        m.solid_frame(Matrix.Translation((s * 7.45, 53.4, -3.4)) @ Matrix.Rotation(-math.atan2(7.6, 15.6), 4, "X"), (1.1, math.hypot(7.6, 15.6), 1.8))
    # the ring above: its underside is a floor too, with a lip on both edges
    under = band(m, 0, [("MarblePaving", [(RING_IN, RING_LOW), (RING_OUT, RING_LOW)])], t, ao=False)
    band(m, 0, [("GlowTeal", [(14.9, RING_LOW - 0.05), (15.3, RING_LOW - 0.05)])], t, ao=False)
    band(m, 0, [("Paint", [(21.4, RING_LOW - 0.05), (21.8, RING_LOW - 0.05)])], t, ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, RING_OUT, [(TRIM, [(-0.9, 0.0), (-0.9, -2.2), (0.0, -2.2), (0.5, -1.6), (0.5, -0.4)]), (BRASS, [(0.5, -0.4), (0.9, -0.3), (0.9, 0.3), (0.5, 0.4)]), (STONE, [(0.5, 0.4), (0.7, 2.2), (0.0, 3.0), (-1.6, 3.0)])], t, at=(0, 0, RING_LOW))
    band(m, RING_IN, [(STONE, [(1.6, 3.0), (0.0, 3.0), (-0.7, 2.2), (-0.5, 0.4)]), (BRASS, [(-0.5, 0.4), (-0.9, 0.3), (-0.9, -0.3), (-0.5, -0.4)]), (TRIM, [(-0.5, -0.4), (-0.5, -1.6), (0.0, -2.2), (0.9, -2.2), (0.9, 0.0)])], circle(28), at=(0, 0, RING_LOW))
    band(m, 0, [("StonePaving", [(RING_OUT - 1.5, RING_HIGH), (RING_IN + 1.5, RING_HIGH)])], t)
    solid_wall(m, (RING_IN + RING_OUT) / 2, RING_OUT - RING_IN, RING_LOW, RING_HIGH, n=12)
    solid_wall(m, RING_OUT - 0.4, 1.0, RING_LOW - 2.2, RING_LOW, n=12)
    solid_wall(m, RING_IN + 0.4, 1.0, RING_LOW - 2.2, RING_LOW, n=10)
    # its eye is glazed: seen from below a rose of gold, and a floor for whoever is in the middle when the pull turns
    band(m, 0, [("Glass", [(0, RING_LOW + 0.3), (RING_IN + 0.6, RING_LOW + 0.3)])], circle(28), ao=False)
    for r in (RING_IN * 0.36, RING_IN * 0.7):
        band(m, r, [(BRASS, [(-0.3, 0.35), (-0.3, -0.1), (0.3, -0.1), (0.3, 0.35)])], circle(28), at=(0, 0, RING_LOW))
    for i in range(12):
        g = TAU * i / 12
        c, s = Vector((math.cos(g), math.sin(g), 0)), Vector((-math.sin(g), math.cos(g), 0)) * 0.24
        a, b = c * RING_IN * (0.36 if i % 2 == 0 else 0.7), c * (RING_IN + 0.4)
        z0, z1 = Vector((0, 0, RING_LOW - 0.08)), Vector((0, 0, RING_LOW + 0.35))
        m.mesh(BRASS, [a - s + z0, a + s + z0, b + s + z0, b - s + z0, a - s + z1, a + s + z1, b + s + z1, b - s + z1], [(3, 2, 1, 0), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7), (4, 5, 6, 7)], ao=False)
    solid_drum(m, RING_IN + 0.5, RING_LOW, RING_LOW + 1.2, boxes=3)
    # three great arms that carry it
    for a in (90 + 38, 270 - 0, 90 - 38):
        g = math.radians(a)
        c, s = math.cos(g), math.sin(g)
        pts, n = [], 10
        inner, low = (5, -11) if a == 270 else (15, -13)  # the bowl leans back into the island: in front its wall is further in
        for i in range(n + 1):
            u = i / n
            pts.append((inner + (31 - inner) * math.sin(math.pi / 2 * min(1.0, u * 2.2)) - (4.5 * ((u - 0.45) / 0.55) ** 1.6 if u > 0.45 else 0), low + (RING_HIGH - 1 - low) * u))
        v, f = [], []
        side = Vector((-s, c, 0))
        for i, (r, z) in enumerate(pts):
            w = 1.9 - 0.7 * i / n
            deep = 2.6 - 0.9 * i / n
            p = Vector((c * r, s * r, z))
            v += [p - side * w, p - side * w + Vector((c, s, 0)) * deep, p + side * w + Vector((c, s, 0)) * deep, p + side * w]
            if i:
                b, e = i * 4 - 4, i * 4
                f += [(b + q, b + (q + 1) % 4, e + (q + 1) % 4, e + q) for q in range(4)]
            if 0 < i < n:
                m.solid_frame(Matrix.Translation(p + Vector((c, s, 0)) * deep / 2) @ Matrix.Rotation(g, 4, "Z"), (deep, w * 2, (RING_HIGH + 12) / n + 0.4))
        m.mesh(STONE, v, f, smooth=25)
        o = [(Vector((c * (r + 2.7 - 0.9 * i / n), s * (r + 2.7 - 0.9 * i / n), z)), i) for i, (r, z) in enumerate(pts)]
        v = [p + side * e * 0.4 for p, i in o for e in (-1, 1)]
        m.mesh(BRASS, v, [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(n)], ao=False, smooth=40)
        p = Vector((c * (RING_OUT + 1.6), s * (RING_OUT + 1.6), RING_HIGH))
        m.lathe(TRIM, [(2.2, -1), (2.6, 0), (2.6, 0.8), (1.4, 1.2)], tuple(p), 8, smooth=20)
        m.lathe(BRASS, [(1.2, 1.2), (0.7, 2.2), (1.2, 3.2), (0.4, 4.4), (0, 8.4)], tuple(p), 8, smooth=50, ao=False)
        wisteria(m, tuple(p + side * 4 + Vector((c, s, 0)) * -0.8 + Vector((0, 0, -2.4))), tuple(p - side * 4 + Vector((c, s, 0)) * -0.8 + Vector((0, 0, -2.4))), 4.5, 1.8, 1.5, yaw=a + 90, seed=int(a))
    for r, a, hang in ANCHORS:
        p = polar(r, a, RING_LOW if hang else 0)
        socket(m, tuple(p), -1 if hang else 1)
    # rails, open to the walk
    arc = [polar(DAIS - 0.8, 108 + (432 - 108) * i / 18) for i in range(19)]
    rail(m, arc, every=9)
    solid_wall(m, DAIS - 0.8, 1.0, 0, 3.4, n=14, arc=(107, 433))
    m.save(ao=0.55, reach=14, ground=None, preview=[((-70, -86, 40), (0, 4, 8), 34), ((-20, -62, -20), (0, 0, 10), 40), ((3, 40, 6), (0, -6, 12), 60)])

    def simple(f):
        c = circle(16)
        f.lathe("MarblePaving", [(4, -34), (12, -12), (DAIS + 0.6, -2), (DAIS + 0.6, 0), (0, 0)], (0, 0, 0), 16)
        band(f, 0, [(STONE, [(RING_IN - 0.5, RING_HIGH), (RING_IN - 0.5, RING_LOW - 1.5), (RING_OUT + 0.6, RING_LOW - 1.5), (RING_OUT + 0.6, RING_HIGH), (RING_IN - 0.5, RING_HIGH)])], c)
        slab(f, STONE, -7, 7, 22, 46, -1.8, 0)
        for a in (128, 270, 52):
            q = around(a)
            for (r0, z0), (r1, z1) in (((24, -8), (31, 9)), ((31, 9), (27, 28))):
                f.mesh(STONE, [q @ Vector(p) for p in ((-1.6, -r0, z0), (1.6, -r0, z0), (1.4, -r1, z1), (-1.4, -r1, z1), (-1.6, -r0 - 2, z0), (1.6, -r0 - 2, z0), (1.4, -r1 - 2, z1), (-1.4, -r1 - 2, z1))], [(4, 5, 6, 7), (3, 2, 1, 0), (0, 4, 7, 3), (1, 2, 6, 5)])
    far("PulseDais", simple, ground=None)


# --- what the client shows and takes away -------------------------------------------------------------------------------------------

def orb():
    """The heart of an anchor: a ball of light in two hoops. Origin: its middle."""
    m = Model("PulseOrb")
    m.ball("GlowTeal", (0, 0, 0), 1.15, 14, 8, ao=False)
    for lean, to in ((26, 20), (74, 130)):
        orbit(m, (0, 0, 0), 2.0 if lean > 50 else 1.62, 0.2, 0.42, lean, to, 26)
    m.save(ao=0.3, reach=4, ground=None, preview=[((-5, -8, 3), (0, 0, 0), 34)])


def star_map():
    """The find of the lower gallery: an old map of the sky, a globe of teal glaze with stars of gold in a hoop. Origin: its foot."""
    m = Model("StarMap")
    m.lathe(BRASS, [(1.1, 0), (0.9, 0.3), (0.35, 0.5), (0.3, 1.0)], (0, 0, 0), 10, smooth=40, ao=False)
    o = m.ball("Paint", (0, 0, 2.6), 1.5, 18, 10, ao=False)
    m.tint(o, lambda p: mix("#0f3b4a", "#2b8b95", min(1, max(0, (p.z - 1.1) / 3))))
    rnd = random.Random(5)
    for i in range(20):
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.9, 1))).normalized()
        q = Matrix.Translation(Vector((0, 0, 2.6)) + d * 1.5) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()
        s = rnd.uniform(0.07, 0.17)
        m.mesh("LampLit", [q @ Vector(p) for p in ((s, 0, 0.02), (0, s, 0.02), (-s, 0, 0.02), (0, -s, 0.02), (0, 0, s))], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], ao=False)
    orbit(m, (0, 0, 2.6), 1.95, 0.22, 0.36, 24, 40, 30)
    orbit(m, (0, 0, 2.6), 2.25, 0.14, 0.2, 80, 120, 30)
    m.save(ao=0.3, reach=4, ground=None, preview=[((-6, -9, 5), (0, 0, 2.2), 30)])


def frame(m, points, y, wide, material=BRASS, deep=0.5):
    """A flat frame along a closed line in the plane x, z."""
    n, v, f = len(points), [], []
    c = Vector((sum(p[0] for p in points) / n, sum(p[1] for p in points) / n))
    for i, p in enumerate(points):
        a, b = Vector(points[i - 1]), Vector(points[(i + 1) % n])
        p = Vector(p)
        d0, d1 = (p - a).normalized(), (b - p).normalized()
        s0, s1 = Vector((d0.y, -d0.x)), Vector((d1.y, -d1.x))
        s = (s0 + s1).normalized()
        s = s / max(0.35, s.dot(s0)) * wide
        v += [(p.x, y, p.y), (p.x + s.x, y, p.y + s.y), (p.x + s.x, y + deep, p.y + s.y), (p.x, y + deep, p.y)]
    for i in range(n):
        j = (i + 1) % n
        f += [(i * 4 + q, i * 4 + (q + 1) % 4, j * 4 + (q + 1) % 4, j * 4 + q) for q in range(4)]
    return m.mesh(material, v, f, ao=False)


def arrow():
    """A chevron that says "this way", upwards, seen from the front (-y): gold around cyan. 7 studs wide."""
    m = Model("SessionArrow")
    for z in (0.0, -3.4):
        p = [(-3.4, z - 1.5), (0, z + 1.9), (3.4, z - 1.5), (3.4, z + 0.5 - 3.6 + 1.5), (0, z - 0.2), (-3.4, z + 0.5 - 3.6 + 1.5)]
        p = [(-3.4, z - 1.6), (-3.4, z), (0, z + 3.2), (3.4, z), (3.4, z - 1.6), (0, z + 1.6)]
        m.mesh("GlowTeal", [(x, -0.28, y) for x, y in p], [(5, 2, 1, 0)[::-1], (4, 3, 2, 5)[::-1]], ao=False)
        frame(m, p, -0.5, 0.24, deep=0.5)
        frame(m, [(-3.4, z - 1.6), (-3.4, z), (0, z + 3.2), (3.4, z), (3.4, z - 1.6), (0, z + 1.6)], 0.0, 0.24, STONE, 0.12)
    m.save(ao=0.0, reach=2, ground=None, preview=[((-6, -14, 3), (0, 0, 0), 34)])


def plate():
    """An anchor of the hook trial: a plate on the wall, gold hoop, cyan eye, three claws. Looks along -y. Radius 3.4."""
    m = Model("SessionPlate")
    q = Matrix.Rotation(math.pi / 2, 4, "X")
    first = len(m.objects)
    m.lathe(STONE, [(3.4, 0), (3.4, 0.35), (2.9, 0.6), (2.2, 0.6)], (0, 0, 0), 20, smooth=20, ao=False)
    m.lathe(BRASS, [(2.2, 0.6), (2.1, 0.95), (1.75, 0.95), (1.7, 0.45), (0, 0.45)], (0, 0, 0), 20, smooth=20, ao=False)
    m.lathe("GlowTeal", [(1.35, 0.5), (1.1, 1.0), (0.6, 1.3), (0, 1.4)], (0, 0, 0), 14, smooth=60, ao=False)
    m.lathe("GlowTeal", [(2.75, 0.68), (2.45, 0.68)], (0, 0, 0), 20, ao=False)
    for i in range(3):
        g = Matrix.Rotation(math.radians(90 + 120 * i), 4, "Z")
        m.mesh(BRASS, [g @ Vector(p) for p in ((3.0, -0.6, 0.5), (3.9, -0.4, 0.3), (3.9, 0.4, 0.3), (3.0, 0.6, 0.5), (2.6, 0, 1.5), (4.4, 0, 1.1))], [(0, 1, 5, 4), (4, 5, 2, 3), (1, 2, 5)], ao=False)
    grouped(m, q, first)
    m.save(ao=0.0, reach=2, ground=None, preview=[((-6, -12, 3), (0, 0, 0), 34)])


def roof_mark():
    """The pennant of the walk over the roofs: a pole with the orbit and two streamers of teal. Origin: its foot."""
    m = Model("RoofMark")
    m.lathe(TRIM, [(0.8, 0), (0.7, 0.5), (0.3, 0.7)], (0, 0, 0), 8, smooth=20)
    m.cylinder(BRASS, (0, 0, 0.6), (0, 0, 8.4), 0.13, 0.09, 6, False, ao=False)
    orbit(m, (0, 0, 8.6), 0.95, 0.12, 0.24, 62, 20, 20)
    m.ball("GlowTeal", (0, 0, 8.6), 0.45, 8, 6, ao=False)
    for z, long_, w in ((7.4, 5.2, 1.1), (6.1, 3.8, 0.8)):
        v, n = [], 6
        for i in range(n + 1):
            t = i / n
            y = 0.35 * math.sin(t * 5.2) * t
            v += [(0.1 + long_ * t, y, z + w * 0.5 * (1 - 0.75 * t) - 0.5 * t), (0.1 + long_ * t, y, z - w * 0.5 * (1 - 0.75 * t) - 0.5 * t)]
        f = [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(n)]
        for k in (f, [q[::-1] for q in f]):
            o = m.mesh("Paint", v, k, ao=False, smooth=60)
            m.tint(o, lambda p: "#c4964c" if p.x > long_ * 0.86 else "#2a7f8a")
    m.save(ao=0.2, reach=3, ground=0.0, preview=[((-6, -14, 7), (1, 0, 4.4), 36)])


if __name__ == "__main__":
    main({"LowerGallery": gallery, "PulseDais": dais, "PulseOrb": orb, "StarMap": star_map, "SessionArrow": arrow, "SessionPlate": plate, "RoofMark": roof_mark})
