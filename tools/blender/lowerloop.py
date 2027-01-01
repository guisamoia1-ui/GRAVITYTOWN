"""lowerloop: the walk under the capital (GT-M03-S06.1). Opened for it: boards V05 (arches with rings of cyan under the island, a
landing and a curved stair back to the Orbit) and V01 (aqueducts between the masses), the plan T02 with its anchors L01 to L05.

    LowerHall      the storey under the LowerGallery: an arcade along the cliff from x -112 to 112, whose ceiling is a second floor, a
                   rotunda under the round front, two stairs down from the gallery and the consoles that carry it all out of the rock.
                   Origin: its floor, on the line of the rim (18 studs under the floor of the gallery)
    LowerArch      a covered bridge over the mouth of a rift: a floor, a ceiling that is a floor too, one great bow. Origin: its middle
    WellTowerWest, WellTowerEast   a round of stairs beside the cliff from the lower walk up to the town, around an open shaft.
                   Origin: the middle of its floor below; the bridge comes from -x, the town lies towards +x
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from landmarks_common import *
from living import deck_edge, floor, console, bay, wall_lamp, IN, OUT, R

UPPER, CEIL = 18.0, 16.2  # the floor of the gallery above this one, and its underside
END = 112.0


def up_sign(m, at, yaw=0, size=1.0, flip=False):
    """Two arrows of cyan in a frame of brass: here the ceiling is a way."""
    f = place(at, yaw) @ Matrix.Scale(size, 4) @ (Matrix.Rotation(math.pi, 4, "Y") if flip else Matrix())
    for z in (-0.5, 0.45):
        m.mesh("GlowTeal", [f @ Vector(p) for p in ((-0.75, -0.22, z), (0, -0.22, z + 0.75), (0.75, -0.22, z), (0.75, -0.22, z - 0.34), (0, -0.22, z + 0.38), (-0.75, -0.22, z - 0.34))], [(5, 4, 1, 0), (4, 3, 2, 1)], ao=False)
    first = len(m.objects)
    m.lathe(BRASS, [(1.5, -0.1), (1.5, 0.12), (1.22, 0.12), (1.22, 0.0)], (0, 0, 0), 18, smooth=30, ao=False)
    m.lathe("Paint", [(1.22, 0.02), (0, 0.02)], (0, 0, 0), 18, ao=False)["gt_hex"] = "#173f4d"
    grouped(m, f @ Matrix.Rotation(math.pi / 2, 4, "X"), first)


def inlay(m, at, r, down=False):
    """The orbit let into a floor, or into a ceiling that is one."""
    first, g = len(m.objects), 0.05
    band(m, 0, [("Paint", [(r, g), (r * 0.94, g)])], circle(28), ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, 0, [("GlowTeal", [(r * 0.56, g), (r * 0.52, g)])], circle(22), ao=False)
    for a in (0, 90, 180, 270):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        m.mesh("Paint", [(c * r * 0.5 - s * 0.0, s * r * 0.5, g), (c * r * 0.2 - s * r * 0.09, s * r * 0.2 + c * r * 0.09, g), (0, 0, g), (c * r * 0.2 + s * r * 0.09, s * r * 0.2 - c * r * 0.09, g)], [(0, 1, 2, 3)], ao=False)["gt_hex"] = "#c4964c"
    grouped(m, Matrix.Translation(at) @ (Matrix.Rotation(math.pi, 4, "X") if down else Matrix()), first)


def lantern(m, at, down=False):
    """A lamp that stands on a floor, or on the ceiling that is one."""
    first = len(m.objects)
    m.lathe(TRIM, [(0.8, 0), (0.8, 0.4), (0.4, 0.7)], (0, 0, 0), 6, smooth=20, ao=False)
    m.lathe(BRASS, [(0.28, 0.6), (0.2, 2.6), (0.55, 2.9)], (0, 0, 0), 6, smooth=40, ao=False)
    m.lathe("LampLit", [(0.5, 2.9), (0.75, 4.1)], (0, 0, 0), 6, smooth=20, ao=False)
    m.lathe("RoofTeal", [(0.95, 4.1), (0.4, 4.7), (0, 5.3)], (0, 0, 0), 6, smooth=20, ao=False)
    grouped(m, Matrix.Translation(at) @ (Matrix.Rotation(math.pi, 4, "X") if down else Matrix()), first)


def ring_anchor(m, at, r=2.3, yaw=0):
    """A hoop of brass with a light of cyan: what the hook is thrown at, and what shows a way from afar."""
    first = len(m.objects)
    band(m, r, [(BRASS, [(0.3, -0.35), (0.3, 0.35), (-0.3, 0.35), (-0.3, -0.35), (0.3, -0.35)])], circle(20), ao=False, smooth=20)
    band(m, r, [("GlowTeal", [(-0.31, -0.16), (-0.31, 0.16)][::-1])], circle(20), ao=False)
    grouped(m, place(at, yaw) @ Matrix.Rotation(math.pi / 2, 4, "X"), first)


def descent(m, s, x0, x1, d, wide, z0, z1, steps):
    """A flight along the cliff from (x0, z0) down to (x1, z1), on the side s."""
    run, rise = x1 - x0, z0 - z1
    for i in range(steps):
        m.box(TRIM, (s * (x0 + run * (i + 0.5) / steps), -d, z0 - (i + 0.5) * rise / steps), (run / steps + 0.06, wide, rise / steps), skip="d")
    turn_ = Matrix.Translation((s * (x0 + run / 2), -d, (z0 + z1) / 2 + 0.42)) @ Matrix.Rotation(math.atan2(rise, run) * s, 4, "Y")
    m.solid_frame(turn_ @ Matrix.Translation((0, 0, -0.8)), (math.hypot(run, rise), wide + 0.2, 1.6))
    v = []
    for q in (-wide / 2 - 0.3, wide / 2 + 0.3):
        v += [(s * x0, -d + q, z0 + 0.7), (s * x1, -d + q, z1 + 0.7), (s * x1, -d + q, z1 - 0.1), (s * (x1 - 3), -d + q, z1 - 0.1), (s * x0, -d + q, z0 - 2.6)]
    f = [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5), (3, 8, 9, 4)]
    m.mesh(STONE, v, f if s > 0 else [t[::-1] for t in f])
    m.mesh(STONE, v, [t[::-1] for t in f[:2]] if s > 0 else f[:2])


def hall():
    m = Model("LowerHall")
    # --- floors: along the cliff, and the round front
    for a, b in ((-END, -R), (-R, R), (R, END)):
        floor(m, a, b, IN, OUT, 0)
    pts = bay(m, R, 0, 180, 360, 14)
    m.mesh("MarblePaving", [(0, -OUT, 0)] + pts, [(0, i, i + 1) for i in range(1, len(pts))])
    for d, w, e in ((OUT + 4.4, 23.6, 8.8), (OUT + 10, 14.8, 4.8)):
        solid(m, (0, -d, -0.9), (w, e, 1.8))
    deck_edge(m, [(-END, -IN, 0), (-END, -OUT, 0), (-R, -OUT, 0)] + pts[1:-1] + [(R, -OUT, 0), (END, -OUT, 0), (END, -IN, 0)])
    inlay(m, (0, -OUT + 1, 0), 9.4)
    inlay(m, (0, -OUT + 1, CEIL), 9.4, True)
    # --- the wall before the rock
    slab(m, ASHLAR, -END, END, -IN, -IN + 1.5, -2.0, CEIL, skip="bd")
    solid(m, (0, -IN + 1.2, CEIL / 2 - 1), (2 * END, 2.4, CEIL + 2))
    for x in (-22, 22, -42, 42, -60, 60):
        opening(m, (x, -IN, 1.4), 3.0, 6.0, 0, "round", n=6, bars=2, cross=2, tone=("#2f7f86", "#123c46"))
    opening(m, (0, -IN, 0.2), 4.2, 7.4, 0, "round", n=8, bars=1, cross=0, tone=("#2f7f86", "#0e2f3a"), sill=False)
    for s in (-1, 1):
        for x in (11, 32, 51, 68):
            wall_lamp(m, s * x, -IN, 9.6)
        # --- the ceiling where the gallery has none: under its stairs, and the vault over the last bays
        a, b = (33.4, 60) if s > 0 else (-60, -33.4)
        slab(m, STONE, a, b, -OUT, -16.4, CEIL, CEIL + 1.2)
        solid(m, ((a + b) / 2, -(16.4 + OUT) / 2, CEIL + 0.6), (b - a, OUT - 16.4, 1.2))
        # the arcade towards the clouds: the same bay all along, so that it reads as one great bridge against the rock
        w, n = (END - R - 0.6) / 9, 9
        for i in range(n):
            x = s * (R + 0.6 + w * (i + 0.5))
            arch(m, (x, -OUT + 0.9, 0), w, CEIL, w / 2 - 1.15, 7.6, 1.5, "round", 0, 9, mould=0.5)
            rail(m, [(x - w / 2 + 1.1, -OUT + 0.9, 0), (x + w / 2 - 1.1, -OUT + 0.9, 0)], every=12, lamps=False)
            solid(m, (x, -OUT + 0.9, 1.7), (w - 2, 0.8, 3.4))
        for i in range(n + 1):
            x = s * (R + 0.6 + w * i)
            solid(m, (x, -OUT + 0.9, CEIL / 2), (2.3, 1.7, CEIL))
            solid(m, (x, -OUT + 0.9, CEIL - 1.3), (w if 0 < i < n else w / 2, 1.5, 2.6))
            m.box(STONE, (x, -OUT - 0.1, CEIL / 2 - 0.2), (1.9, 0.9, CEIL - 0.4), skip="btd")
            m.box(BRASS, (x, -OUT - 0.1, 10.2), (2.1, 1.15, 0.4), skip="b", ao=False)
            if i % 2:
                up_sign(m, (x, -OUT + 1.75, 6.2), 180, 0.8)
            if i:
                console(m, x - s * 0.6, IN, OUT, -1.8, 21 + (4 if i % 3 == 0 else 0), 1.0)
        line = [(s * (R + 0.6), -OUT, CEIL - 0.2), (s * END, -OUT, CEIL - 0.2), (s * END, -IN, CEIL - 0.2)]
        crownline(m, line if s > 0 else line[::-1], 1.5, closed=False)
        # --- the stair from the gallery, beside a terrace level with it
        x0, x1 = 71.0, 100.4
        descent(m, s, x0, x1, 12.2, 7.6, UPPER, 0.0, 20)
        for c, e, d0, d1 in ((71, 92, 16.4, OUT), (92, END, IN, OUT)):
            a, b = (c, e) if s > 0 else (-e, -c)
            floor(m, a, b, d0, d1, UPPER)
        rail(m, [(s * 71.4, -OUT + 0.5, UPPER), (s * (END - 0.5), -OUT + 0.5, UPPER), (s * (END - 0.5), -IN, UPPER)], every=10)
        solid(m, (s * 91.7, -OUT + 0.5, UPPER + 1.7), (41, 0.9, 3.4))
        solid(m, (s * (END - 0.5), -16.5, UPPER + 1.7), (0.9, 17, 3.4))
        rail(m, [(s * 72.6, -16.8, UPPER), (s * 92.4, -16.8, UPPER), (s * 92.4, -IN, UPPER)], every=10, lamps=False)
        solid(m, (s * 82.5, -16.8, UPPER + 1.7), (20, 0.9, 3.4))
        solid(m, (s * 92.4, -12.4, UPPER + 1.7), (0.9, 8.8, 3.4))
        # its pavilion: a roof on columns, so that nobody is thrown into the sky from the stair
        top = UPPER + 15.0
        a, b = (71, 97) if s > 0 else (-97, -71)
        slab(m, STONE, a, b, -OUT, -IN + 1, top, top + 1.6)
        solid(m, ((a + b) / 2, -16, top + 0.8), (26, 18, 1.6))
        slab(m, ASHLAR, a, b, -IN, -IN + 1.5, CEIL, top, skip="bd")
        solid(m, ((a + b) / 2, -IN + 1.2, (CEIL + top) / 2), (26, 2.4, top - CEIL))
        edge = [(s * 71, -OUT, top + 0.1), (s * 97, -OUT, top + 0.1), (s * 97, -IN, top + 0.1)]
        crownline(m, edge if s > 0 else edge[::-1], 1.5, closed=False)
        for i in range(2):
            arch(m, (s * (77.4 + 12.8 * i), -OUT + 1.3, UPPER), 12.8, 15, 4.9, 7.6, 1.2, "round", 0, 10, mould=0.5)
        for x in (71.9, 83.8, 96.4):
            solid(m, (s * x, -OUT + 1.3, UPPER + 7.5), (1.8, 1.4, 15))
        arch(m, (s * 96.2, -16.5, UPPER), 15.6, 15, 6.2, 6.8, 1.2, "round", 90, 12, mould=0.5)
        solid(m, (s * 96.2, -9.4, UPPER + 7.5), (1.4, 2.0, 15))
        solid(m, (s * 96.2, -23.6, UPPER + 7.5), (1.4, 1.8, 15))
        o = m.lathe("RoofTeal", [(9.6, 0), (9.0, 1.6), (6.6, 4.0), (3.0, 5.6), (1.0, 6.2)], (s * 84, -16, top + 1.6), 12, smooth=50)
        m.lathe(BRASS, [(9.9, -0.1), (9.9, 0.4), (9.5, 0.5)], (s * 84, -16, top + 1.6), 12, smooth=20, ao=False)
        m.lathe(BRASS, [(0.9, 6.0), (1.2, 6.8), (0.5, 7.4), (0.25, 9.6), (0, 10.2)], (s * 84, -16, top + 1.6), 8, smooth=40, ao=False)
        for x in (77, 90):  # lamps on the ceiling of the walk, for whoever stands on it
            lantern(m, (s * x, -IN - 1.6 if x < 80 else -OUT + 3.2, CEIL if x > 80 else top), True)
        planter(m, (s * 104, -11, UPPER), 9, 3, 1.7, seed=31 + s)
        solid(m, (s * 104, -11, UPPER + 0.9), (9, 3, 1.8))
        vines(m, (s * 74, -OUT - 0.5, CEIL + 1.2), (s * 110, -OUT - 0.5, CEIL + 1.2), 6.5, 2.3, 3.0, seed=12 + s, flowers=WHITES[0])
        wisteria(m, (s * 16, -OUT - 0.9, CEIL - 0.4), (s * 58, -OUT - 0.9, CEIL - 0.4), 4.6, 2.3, 1.5, seed=15 + s, green=0.45)
        vines(m, (s * 20, -OUT - 0.4, -0.6), (s * 108, -OUT - 0.4, -0.6), 8.5, 2.6, 4.4, seed=18 + s)
        # --- the door to the bridge
        arch(m, (s * (END - 0.6), -16.5, 0), 17, CEIL, 6.0, 7.2, 1.4, "round", 90, 12, mould=0.7)
        solid(m, (s * (END - 0.6), -9.2, CEIL / 2), (1.6, 2.4, CEIL))
        solid(m, (s * (END - 0.6), -23.8, CEIL / 2), (1.6, 2.4, CEIL))
        solid(m, (s * (END - 0.6), -16.5, CEIL - 1.1), (1.6, 13, 2.2))
        inlay(m, (s * 104, -16.5, 0), 5.4)
        inlay(m, (s * 104, -16.5, CEIL), 5.4, True)
        up_sign(m, (s * (END - 1.4), -9.1, 6.0), 90 * s + 180, 0.8)
        up_sign(m, (s * (END - 1.4), -23.9, 6.0), 90 * s + 180, 0.8)
        for x in (24, 66):
            lantern(m, (s * x, -IN - 1.8, CEIL if x > 30 else 0), x > 30)
    # --- the rotunda under the round front
    for a in (180, 216, 252, 288, 324, 360):
        x, y, _ = bay(m, R - 1.1, 0, a, a, 1)[0]
        column_lite(m, x, y, 0, CEIL, 0.9)
        solid(m, (x, y, CEIL / 2), (1.8, 1.8, CEIL), a)
    for a in range(180, 360, 36):
        g = a + 18
        x, y, _ = bay(m, (R - 1.1) * math.cos(math.radians(18)), 0, g, g, 1)[0]
        w = 2 * (R - 1.1) * math.sin(math.radians(18))
        arch(m, (x, y, 7.8), w, CEIL - 7.8, w / 2 - 1.0, 1.9, 1.0, "round", g + 90, 8, w / 2 - 1.2, mould=0.45)
        rail(m, bay(m, R - 0.9, 0, a + 4, a + 32, 1), every=12, lamps=False)
        solid(m, (x, y, 1.7), (w - 2, 0.8, 3.4), g + 90)
    # the cone that carries it, out of the rock, and the drop of brass it ends in: an upside-down tower
    rows, k, v, f = 8, 16, [], []
    for j in range(rows + 1):
        t = j / rows
        r, d, z = 2.6 + (R + 0.1 - 2.6) * (t ** 0.62), IN + 4 + (OUT - IN - 4) * t, -40 + 38.2 * (t ** 1.3)
        v += [(math.cos(math.radians(170 + 200 * i / k)) * r, -d + math.sin(math.radians(170 + 200 * i / k)) * r, z) for i in range(k + 1)]
        if j:
            f += [((j - 1) * (k + 1) + i, (j - 1) * (k + 1) + i + 1, j * (k + 1) + i + 1, j * (k + 1) + i) for i in range(k)]
    m.mesh(STONE, v, f, smooth=60)
    for i in range(0, k + 1, 2):
        a = [Vector(v[j * (k + 1) + i]) for j in range(rows + 1)]
        g = math.radians(170 + 200 * i / k)
        o, w = Vector((math.cos(g), math.sin(g), -0.5)).normalized(), Vector((-math.sin(g), math.cos(g), 0)) * 0.42
        q = [p + s * w + o * h for p in a for s, h in ((-1, -0.2), (-1, 0.75), (1, 0.75), (1, -0.2))]
        m.mesh(TRIM, q, [(b * 4 + e, b * 4 + 4 + e, b * 4 + 5 + e, b * 4 + 1 + e) for b in range(rows) for e in range(3)], smooth=20)
    m.lathe(BRASS, [(0, -50), (0.5, -48), (0.4, -45), (1.5, -43.6), (0.8, -42.4), (2.1, -41), (2.9, -40), (2.6, -39.4)], (0, -IN - 4, 0), 12, smooth=50, ao=False)
    solid(m, (0, -20, -7), (15, 16, 10.4))
    m.fold({"CopperMetal": BRASS, "EnamelTeal": "#2f7577"})
    m.save(ao=0.55, reach=14, ground=None, preview=[((-120, -120, 20), (-30, -14, 2), 40), ((62, -66, 12), (88, -14, 14), 52), ((30, -14, 6), (74, -19, 7), 60)])

    def simple(q):
        for z in (0, CEIL + 1.5):
            slab(q, STONE, -END, END, -OUT, -IN, z - 1.8, z)
        slab(q, STONE, -END, END, -IN, -IN + 1.5, -2, CEIL)
        for s in (-1, 1):
            for i in range(0, 10, 1):
                x = s * (R + 0.6 + (END - R - 0.6) / 9 * i)
                slab(q, STONE, x - 1.2, x + 1.2, -OUT, -OUT + 1.8, 0, CEIL, skip="td")
                if i % 2:
                    q.mesh(STONE, [(x - 1, -IN, -23), (x - 1, -OUT, -1.8), (x - 1, -IN, -1.8), (x + 1, -IN, -23), (x + 1, -OUT, -1.8), (x + 1, -IN, -1.8)], [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1)])
            a, b = (71, 97) if s > 0 else (-97, -71)
            slab(q, STONE, a, b, -OUT, -IN, UPPER + 14, UPPER + 16.6)
            for x in (72, 84, 96.4):
                slab(q, STONE, s * x - 1, s * x + 1, -OUT + 0.5, -OUT + 2, UPPER, UPPER + 14, skip="td")
            q.lathe("RoofTeal", [(9.6, 0), (6.6, 4.0), (0, 6.2)], (s * 84, -16, UPPER + 16.6), 8)
        q.lathe(STONE, [(2.6, -40), (6.5, -24), (R, -1.8), (R + 0.6, 0), (0, 0)], (0, -OUT + 4, 0), 10)
        for a in (198, 234, 270, 306, 342):
            x, y, _ = bay(q, R - 1.1, 0, a, a, 1)[0]
            q.lathe(STONE, [(1.1, 0), (1.1, CEIL)], (x, y, 0), 4)
    far("LowerHall", simple, ground=None)


SPAN, HALF = 24.5, 7.4  # half of the bridge: along, across


def bridge():
    m = Model("LowerArch")
    top = CEIL + 1.4
    slab(m, "MarblePaving", -SPAN, SPAN, -HALF, HALF, -0.4, 0, skip="dlrfb")
    solid(m, (0, 0, -0.9), (2 * SPAN, 2 * HALF, 1.8))
    slab(m, "MarblePaving", -SPAN, SPAN, -HALF + 1, HALF - 1, CEIL, CEIL + 0.2, skip="tlrfb")
    solid(m, (0, 0, CEIL + 1.0), (2 * SPAN, 2 * HALF, 2.0))
    slab(m, "StonePaving", -SPAN, SPAN, -HALF, HALF, top, top + 0.6, skip="dlr")
    for a, b in ((-SPAN, -HALF), (SPAN, -HALF)):
        pass
    for s in (-1, 1):
        edge = [(-SPAN, s * HALF, 0), (SPAN, s * HALF, 0)]
        deck_edge(m, edge if s < 0 else edge[::-1])
        crownline(m, [(p[0], p[1], CEIL - 0.1) for p in (edge if s < 0 else edge[::-1])], 1.6, closed=False)
        w = 2 * SPAN / 4
        for i in range(4):
            x = -SPAN + w * (i + 0.5)
            arch(m, (x, s * (HALF - 0.8), 0), w, CEIL, w / 2 - 1.2, 7.4, 1.5, "round", 0, 10, mould=0.55)
            rail(m, [(x - w / 2 + 1.2, s * (HALF - 0.8), 0), (x + w / 2 - 1.2, s * (HALF - 0.8), 0)], every=12, lamps=False)
            ring_anchor(m, (x, s * (HALF - 0.8), 13.0), 1.25)
        solid(m, (0, s * (HALF - 0.8), 1.7), (2 * SPAN, 0.9, 3.4))
        solid(m, (0, s * (HALF - 0.8), CEIL - 1.7), (2 * SPAN, 1.5, 3.4))
        for i in range(5):
            x = max(-SPAN + 1.1, min(SPAN - 1.1, -SPAN + w * i))
            solid(m, (x, s * (HALF - 0.8), CEIL / 2), (2.3, 1.6, CEIL))
            if 0 < i < 4:
                up_sign(m, (x, s * (HALF - 1.65), 6.2), 0 if s > 0 else 180, 0.8)
                m.box(STONE, (x, s * HALF, CEIL / 2 - 1), (2.0, 1.0, CEIL + 2), skip="td")
                m.box(BRASS, (x, s * HALF, 10.0), (2.2, 1.25, 0.4), ao=False)
        # the great bow below: a wall that is thin in the middle and thick at the rock, its ring of stone and a line of brass
        n, v, ring = 16, [], []
        for i in range(n + 1):
            t = 2 * i / n - 1
            z = -4.6 - 21 * (1 - math.sqrt(max(0, 1 - 0.97 * t * t)))
            v += [(t * SPAN, s * (HALF - 0.9), z), (t * SPAN, s * (HALF - 0.9), -1.7)]
            ring.append((t * SPAN, z))
        f = [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(n)]
        m.mesh(ASHLAR, v, f if s < 0 else [q[::-1] for q in f])
        v = []
        for x, z in ring:
            v += [(x, s * (HALF - 0.9), z + 2.0), (x, s * (HALF - 0.35), z + 1.9), (x, s * (HALF - 0.35), z - 0.3), (x, s * (HALF - 1.6), z - 0.3)]
        f = [(i * 4 + e, i * 4 + 4 + e, i * 4 + 5 + e, i * 4 + 1 + e) for i in range(n) for e in range(3)]
        m.mesh(STONE, v, [q[::-1] for q in f] if s < 0 else f, smooth=25)
        vines(m, (-SPAN + 2, s * (HALF + 0.2), top), (SPAN - 2, s * (HALF + 0.2), top), 5.5, 2.3, 3.0, 0 if s < 0 else 180, seed=5 + s, flowers=WHITES[1])
        vines(m, (-SPAN + 1, s * (HALF + 0.1), -0.9), (SPAN - 1, s * (HALF + 0.1), -0.9), 7.0, 2.3, 4.0, 0 if s < 0 else 180, seed=8 + s)
        for x in (-16, 0, 16):  # a garden on its back
            bloom(m, (x, s * (HALF - 2.2), top + 0.5), (5.5, 1.3, 1.9), 16, 9, 1.1, 0.8, HYDRANGEA if x else WHITES, seed=int(x) + 40 + s)
    under = []
    for x, z in ring:
        under += [(x, -HALF + 1.5, z - 0.1), (x, HALF - 1.5, z - 0.1)]
    m.mesh(STONE, under, [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(n)], smooth=40)
    for x in (-12, 12):
        lantern(m, (x, 0, CEIL), True)
    inlay(m, (0, 0, CEIL), 5.0, True)
    inlay(m, (0, 0, 0), 5.0)
    ring_anchor(m, (0, 0, -9.4), 3.6)
    m.cylinder(BRASS, (0, 0, -5.0), (0, 0, -5.9), 0.3, sides=6, ao=False)
    m.fold()
    m.save(ao=0.5, reach=10, ground=None, preview=[((-50, -70, 10), (0, 0, 2), 40), ((-22, 0, 6), (20, 0, 8), 60)])

    def simple(q):
        slab(q, STONE, -SPAN, SPAN, -HALF, HALF, -1.8, 0)
        slab(q, STONE, -SPAN, SPAN, -HALF, HALF, CEIL - 3, CEIL + 2)
        for i in range(5):
            x = -SPAN + SPAN / 2 * i
            for s in (-1, 1):
                slab(q, STONE, x - 1.2, x + 1.2, s * HALF - 0.8, s * HALF + 0.8, 0, CEIL, skip="td")
        for s in (-1, 1):
            k = 8
            v = []
            for i in range(k + 1):
                t = 2 * i / k - 1
                v += [(t * SPAN, s * (HALF - 0.8), -4.6 - 21 * (1 - math.sqrt(max(0, 1 - 0.97 * t * t)))), (t * SPAN, s * (HALF - 0.8), -1.7)]
            f = [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(k)]
            q.mesh(STONE, v, f)
            q.mesh(STONE, v, [t[::-1] for t in f])
    far("LowerArch", simple, ground=None)


A, B = 12.5, 6.6  # half of the tower outside, half of its shaft
CORNERS = ((-1, -1), (1, -1), (1, 1), (-1, 1))


def well(name, flights, rise, open_sides, mirror=1):
    """flights: of `rise` studs, a quarter turn each, from the corner (-x, -y); open_sides: which walls look at the clouds (degrees of
    their outside, 0: -y, 90: +x, 180: +y, 270: -x). mirror -1: the stair turns the other way round."""
    m = Model(name)
    high, mid = flights * rise, (A + B) / 2
    q = lambda x, y, z: (x, y * mirror, z)
    # --- the floor below, its edge and the drop it ends in
    slab(m, "MarblePaving", -A, A, -A, A, -0.4, 0, skip="dlrfb")
    solid(m, (0, 0, -1), (2 * A, 2 * A, 2))
    square = [(-A, -A, 0), (A, -A, 0), (A, A, 0), (-A, A, 0)]
    strip(m, TRIM, [(x, y, z - 2.0) for x, y, z in square], [(0, 0), (0.3, 0.3), (0.8, 0.8), (0.9, 2.0), (0, 2.0)], True, smooth=20)
    m.lathe(STONE, [(1.2, -30), (2.6, -25), (5.6, -18), (10.6, -9), (15.6, -3), (A * 1.414, -2)], (0, 0, 0), 4, smooth=None, turn=45) if False else None
    rows = ((A, -2.0), (A * 0.92, -5), (A * 0.66, -13), (A * 0.36, -21), (A * 0.16, -28), (A * 0.1, -32))
    for (r0, z0), (r1, z1) in zip(rows, rows[1:]):
        m.mesh(ASHLAR if z0 > -6 else STONE, [(x * r0, y * r0, z0) for x, y in CORNERS] + [(x * r1, y * r1, z1) for x, y in CORNERS], [(4 + i, 4 + (i + 1) % 4, (i + 1) % 4, i) for i in range(4)])
    for r, z in ((A * 0.93, -5), (A * 0.67, -13), (A * 0.37, -21)):
        m.box(BRASS, (0, 0, z), (2 * r + 0.3, 2 * r + 0.3, 0.5), ao=False)
    m.lathe(BRASS, [(0, -44), (0.4, -41), (0.5, -36), (1.7, -34.4), (1.3, -32.6), (1.7, -31.6)], (0, 0, 0), 8, smooth=50, ao=False)
    solid(m, (0, 0, -7), (18, 18, 10))
    inlay(m, (0, 0, 0), 6.0)
    # --- the flights and their landings
    lean, long_ = math.atan2(rise, 2 * B), math.hypot(rise, 2 * B)
    for k in range(flights):
        (x0, y0), (x1, y1) = CORNERS[k % 4], CORNERS[(k + 1) % 4]
        d = Vector(((x1 - x0) / 2, (y1 - y0) / 2, 0))
        side = Vector((d.y, -d.x, 0))  # outwards
        z0, n = k * rise, 9
        if k:
            m.box("MarblePaving", q(x0 * mid, y0 * mid, z0 - 0.5), (A - B, A - B, 1.0))
            solid(m, q(x0 * mid, y0 * mid, z0 - 0.7), (A - B, A - B, 1.4))
        for i in range(n):
            c = side * mid + d * (-B + 2 * B * (i + 0.5) / n)
            size = (2 * B / n + 0.05, A - B) if abs(d.x) > 0.5 else (A - B, 2 * B / n + 0.05)
            m.box(TRIM, q(c.x, c.y, z0 + rise * (i + 0.5) / n - 0.35), (*size, rise / n + 0.7))
        frame = Matrix((d, side, Vector((0, 0, 1)))).transposed().to_4x4()
        if mirror < 0:
            frame = Matrix.Scale(-1, 4, (0, 1, 0)) @ frame @ Matrix.Scale(-1, 4, (0, 1, 0))
        f = Matrix.Translation(q(*(side * mid + Vector((0, 0, z0 + rise / 2 + 0.42))))) @ frame @ Matrix.Rotation(-lean, 4, "Y")
        m.solid_frame(f @ Matrix.Translation((0, 0, -0.8)), (long_, A - B, 1.6))
        # the rail on the shaft, and its string
        a, b = side * (B + 0.3) - d * B, side * (B + 0.3) + d * B
        rail(m, [q(a.x, a.y, z0 + 0.5), q(b.x, b.y, z0 + rise + 0.2)], every=14, high=3.0, lamps=k % 2 == 0, w=0.9)
        m.solid_frame(Matrix.Translation(q(*(side * (B + 0.3) + Vector((0, 0, z0 + rise / 2 + 1.9))))) @ frame @ Matrix.Rotation(-lean, 4, "Y"), (long_, 0.7, 3.0))
        v = []
        for e in (B - 0.05, B + 0.65):
            v += [q(*(side * e - d * B + Vector((0, 0, z0 + 0.9)))), q(*(side * e + d * B + Vector((0, 0, z0 + rise + 0.9)))), q(*(side * e + d * B + Vector((0, 0, z0 + rise - 1.3)))), q(*(side * e - d * B + Vector((0, 0, z0 - 1.3))))]
        t = [(0, 1, 2, 3), (7, 6, 5, 4), (3, 2, 6, 7), (0, 4, 5, 1)]
        m.mesh(STONE, v, t if mirror > 0 else [c[::-1] for c in t])
    # --- the floor above: around the shaft, but for the last flight
    last = (flights - 1) % 4
    for k in range(4):
        (x0, y0), (x1, y1) = CORNERS[k], CORNERS[(k + 1) % 4]
        d = Vector(((x1 - x0) / 2, (y1 - y0) / 2, 0))
        side = Vector((d.y, -d.x, 0))
        if k != (last if k == last else -1) or True:
            m.box("MarblePaving", q(x1 * mid, y1 * mid, high - 0.5), (A - B, A - B, 1.0))
            solid(m, q(x1 * mid, y1 * mid, high - 0.7), (A - B, A - B, 1.4))
        if k == last:
            a, b = side * (A - 0.5) - d * B, side * (A - 0.5) + d * B
            continue
        c = side * mid
        size = (2 * B, A - B) if abs(d.x) > 0.5 else (A - B, 2 * B)
        m.box("MarblePaving", q(c.x, c.y, high - 0.5), (*size, 1.0))
        solid(m, q(c.x, c.y, high - 0.7), (*size, 1.4))
        a, b = side * (B + 0.3) - d * B, side * (B + 0.3) + d * B
        rail(m, [q(a.x, a.y, high), q(b.x, b.y, high)], every=14, lamps=False)
        size = (2 * B, 0.7) if abs(d.x) > 0.5 else (0.7, 2 * B)
        solid(m, q(a.x / 2 + b.x / 2, a.y / 2 + b.y / 2, high + 1.7), (*size, 3.4))
    (x0, y0), (x1, y1) = CORNERS[last], CORNERS[(last + 1) % 4]  # a rail across the head of the last flight's void
    d = Vector(((x1 - x0) / 2, (y1 - y0) / 2, 0))
    side = Vector((d.y, -d.x, 0))
    a, b = side * B - d * (B - 0.2), side * A - d * (B - 0.2)
    rail(m, [q(a.x, a.y, high), q(b.x, b.y, high)], every=14, lamps=False)
    c = (a + b) / 2
    solid(m, q(c.x, c.y, high + 1.7), (0.8, A - B, 3.4) if abs(d.x) > 0.5 else (A - B, 0.8, 3.4))
    # --- the walls: four great piers, belts, and between them arches or stone with windows
    roof = high + 14.0
    for x, y in CORNERS:
        m.box(STONE, (x * (A + 0.2), y * (A + 0.2), roof / 2 - 1), (3.0, 3.0, roof + 2), skip="td")
        solid(m, (x * (A + 0.2), y * (A + 0.2), roof / 2), (3.0, 3.0, roof))
        for z in range(6, int(roof), 16):
            m.box(BRASS, (x * (A + 0.2), y * (A + 0.2), z), (3.3, 3.3, 0.45), ao=False)
        m.lathe(TRIM, [(1.9, 0), (1.9, 0.8), (1.0, 1.4)], (x * (A + 0.2), y * (A + 0.2), roof + 2), 8, smooth=20)
        m.ball(BRASS, (x * (A + 0.2), y * (A + 0.2), roof + 4.2), 1.1, 10, 7, ao=False)
    levels, step = max(1, round(high / 32)), high / max(1, round(high / 32))
    for yaw in (0, 90, 180, 270):
        g = math.radians(yaw)
        o = Vector((math.sin(g), -math.cos(g), 0))
        free = yaw in open_sides
        door_below, door_above = yaw == 270, yaw == 90
        for l in range(levels):
            z = l * step
            at = (o.x * (A - 0.6), o.y * (A - 0.6), z)
            if free:
                arch(m, at, 2 * A - 2.4, step, 8.0 if not (door_below and l == 0) else 7.0, step - 12 if not (door_below and l == 0) else 8.0, 1.2, "round", yaw, 14, mould=0.8)
                if not (door_below and l == 0):
                    rail(m, [Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((-8.0, 0, 0)), Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((8.0, 0, 0))], every=9, lamps=True)
                    for z1 in range(0, int(step) - 6, 4):  # the glass rail of every level would cost much: bars of brass across the opening
                        pass
                    solid(m, (at[0], at[1], z + 1.7), (16, 0.9, 3.4), yaw)
            else:
                t = place(at, yaw)
                cube(m, ASHLAR, t @ Matrix.Translation((0, 0, step / 2)), (2 * A - 2.4, 1.2, step), skip="td")
                for x in (-5, 5):
                    opening(m, (*(Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((x, -0.6, 0)))[:2], z + step * 0.3), 1.7, step * 0.34, yaw, "pointed", n=5, tone=("#8fd0d6", "#2f7f86"))
            for x in (-9.4, 9.4):
                solid(m, tuple(Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((x, 0, step / 2))), (4.0, 1.4, step), yaw)
            if not free:
                solid(m, (at[0], at[1], z + step / 2), (2 * A, 1.4, step), yaw)
            elif door_below and l == 0:
                solid(m, (at[0], at[1], 15.0 + (step - 15.0) / 2 + 0.6), (16, 1.4, step - 15.0), yaw)
            strip_ = [(-A, -A, 0), (A, -A, 0)]
            m.box(TRIM, (o.x * (A + 0.1), o.y * (A + 0.1), z + step - 0.5), (2 * A - 1.4, 1.6, 1.0) if yaw % 180 == 0 else (1.6, 2 * A - 1.4, 1.0))
        # the storey in the town: open arches all around, a way out towards +x
        at = (o.x * (A - 0.4), o.y * (A - 0.4), high)
        arch(m, at, 2 * A - 2.4, 14.0, 8.2, 4.4, 1.2, "round", yaw, 14, 7.4, mould=0.7)
        if not door_above:
            solid(m, (at[0], at[1], high + 1.7), (17, 0.9, 3.4), yaw)
            rail(m, [Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((-8.2, 0, 0)), Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((8.2, 0, 0))], every=9, lamps=False)
        for x in (-9.8, 9.8):
            solid(m, tuple(Vector(at) + Matrix.Rotation(g, 3, "Z") @ Vector((x, 0, 7))), (3.2, 1.4, 14), yaw)
    for z in (4.4, high + 6.0):
        up_sign(m, (-A + 0.1 if z < 9 else A - 0.9, mirror * (-10.4 if z < 9 else 10.4), z + 2), 90 if z < 9 else 270, 0.9)
    # --- its roof: a vault with a light in its crown, a dome of teal, a pennant
    slab(m, STONE, -A, A, -A, A, roof, roof + 2, skip="")
    solid(m, (0, 0, roof + 1), (2 * A, 2 * A, 2))
    crownline(m, [(x * (A + 1.0), y * (A + 1.0), roof + 0.1) for x, y in CORNERS], 1.9)
    inlay(m, (0, 0, roof), 7.5, True)
    for x, y in ((-9.5, 0), (9.5, 0)):
        lantern(m, (x, y, roof), True)
    m.lathe(IVORY, [(11.0, 2), (11.0, 5.2), (11.6, 5.6)], (0, 0, roof), 16, smooth=30)
    m.lathe("RoofTeal", [(11.8, 5.6), (11.2, 8.2), (9.0, 11.6), (5.6, 14.2), (2.4, 15.4)], (0, 0, roof), 16, smooth=50)
    for i in range(8):
        c, s = math.cos(math.radians(i * 45)), math.sin(math.radians(i * 45))
        m.sweep(BRASS, [Vector((c * r, s * r, roof + z)) for r, z in ((11.9, 5.7), (11.3, 8.2), (9.1, 11.7), (5.7, 14.3), (2.4, 15.5))], [(-0.2, -0.1), (0.2, -0.1), (0.2, 0.2), (-0.2, 0.2)], up=Vector((0, 0, 1)), caps=False, ao=False)
    m.lathe(BRASS, [(2.5, 15.3), (2.5, 16.0), (1.0, 16.4), (1.5, 17.6), (0.6, 18.4), (0.3, 22), (0, 23)], (0, 0, roof), 10, smooth=40, ao=False)
    for i in range(3):  # hoops in the shaft: what the hook takes on the way up, and what one sees from below
        ring_anchor(m, (0, 0, high * (i + 1) / 4 + 1), 0.0001) if False else None
    band(m, B - 0.4, [("GlowTeal", [(0.06, 0), (0.06, 0.3), (-0.06, 0.3), (-0.06, 0)])], circle(24), at=(0, 0, high - 1.4), ao=False)
    for yaw in open_sides:
        g = math.radians(yaw)
        o = Vector((math.sin(g), -math.cos(g), 0))
        banner(m, (o.x * (A + 0.2), o.y * (A + 0.2), high - 0.6), 4.6, 12.0, yaw, wave=0.15)
        p = Matrix.Rotation(g, 3, "Z") @ Vector((1, 0, 0))
        e = o * (A + 0.6)
        vines(m, e - p * 10 + Vector((0, 0, roof + 2.2)), e + p * 10 + Vector((0, 0, roof + 2.2)), 6.5, 2.3, 3.2, yaw, seed=yaw + 3, flowers=WHITES[2])
        vines(m, e - p * 11 + Vector((0, 0, -0.5)), e + p * 11 + Vector((0, 0, -0.5)), 9.0, 2.6, 4.4, yaw, seed=yaw + 9)
    m.fold()
    m.save(ao=0.5, reach=14, ground=None, preview=[((-70, -80 * mirror, high * 0.8), (0, 0, high * 0.45), 50), ((3, 3 * mirror, 5), (-3, -5 * mirror, high * 0.6), 80)])

    def simple(f):
        for x, y in CORNERS:
            f.box(STONE, (x * (A + 0.2), y * (A + 0.2), roof / 2), (3, 3, roof), skip="td")
        for yaw in (0, 90, 180, 270):
            g = math.radians(yaw)
            o = Vector((math.sin(g), -math.cos(g), 0))
            size = (2 * A, 1.4) if yaw % 180 == 0 else (1.4, 2 * A)
            if yaw in open_sides:
                for l in range(levels):
                    f.box(STONE, (o.x * (A - 0.6), o.y * (A - 0.6), (l + 1) * step - 2), (*size, 6))
            else:
                f.box(ASHLAR, (o.x * (A - 0.6), o.y * (A - 0.6), high / 2), (*size, high), skip="td")
        for k in range(flights):
            (x0, y0), (x1, y1) = CORNERS[k % 4], CORNERS[(k + 1) % 4]
            a, b = Vector((x0 * mid, y0 * mid * mirror, k * rise)), Vector((x1 * mid, y1 * mid * mirror, (k + 1) * rise))
            w = Vector((abs(y1 - y0) / 2, abs(x1 - x0) / 2, 0)) * 3
            v = [a - w, a + w, b + w, b - w]
            f.mesh(STONE, v, [(0, 1, 2, 3), (3, 2, 1, 0)])
        f.box(STONE, (0, 0, -1), (2 * A, 2 * A, 2))
        f.mesh(STONE, [(x * A, y * A, -2) for x, y in CORNERS] + [(0, 0, -32)], [(4, (i + 1) % 4, i) for i in range(4)])
        f.box(STONE, (0, 0, roof + 1), (2 * A + 3, 2 * A + 3, 2.6))
        f.lathe("RoofTeal", [(11.8, 4), (9.0, 11.6), (2.4, 15.4), (0, 16)], (0, 0, roof), 10)
    far(name, simple, ground=None)


if __name__ == "__main__":
    main({"LowerHall": hall, "LowerArch": bridge, "WellTowerWest": lambda: well("WellTowerWest", 8, 8.5, (0, 270)), "WellTowerEast": lambda: well("WellTowerEast", 6, 8.0, (180, 270))})
