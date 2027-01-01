"""landmarks_sky: the towers that make the skyline of GT-M03-S06.1. GlobeTower (board GT-S061-V04, OBSERVATORY): a white ribbon that winds
up around an open shaft, two slim turrets, a round balcony and, over its roof, a globe of light in tilted rings of brass. One walks up
the spiral, or lets the turn of gravity carry one up the shaft to the roof of the balcony. `blend.sh landmarks_sky`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *
from lowerloop import up_sign, inlay

IN_, OUT, RISE, TURNS, START = 5.6, 12.0, 14.0, 4, 300.0   # stair ring, studs a turn, turns, the angle where it begins
TOP, ROOF_, BALC = RISE * TURNS, RISE * TURNS + 12.0, 18.0


def high(a):
    """The height of the stair at angle a (degrees, counted on from START)."""
    return RISE * (a - START) / 360


def helix(m, material, a0, a1, n, line, smooth=40, flip=False, **kw):
    """A band that climbs with the stair. line: [(radius, above the stair), ...], counter-clockwise around its section."""
    k, v, f = len(line), [], []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        c, s, z = math.cos(math.radians(a)), math.sin(math.radians(a)), high(a)
        v += [(c * r, s * r, max(0, z + u) if u < -50 else z + u) for r, u in line]
    for i in range(n):
        for q in range(k - 1):
            t = (i * k + q, (i + 1) * k + q, (i + 1) * k + q + 1, i * k + q + 1)
            f.append(t[::-1] if flip else t)
    return m.mesh(material, v, f, smooth=smooth, **kw)


def ring_solids(m, r0, r1, z0, z1, a0, a1, n):
    step = (a1 - a0) / n
    for i in range(n):
        a = a0 + step * (i + 0.5)
        p = polar((r0 + r1) / 2, a, (z0 + z1) / 2)
        solid(m, p, (r1 - r0, 2 * r1 * math.tan(math.radians(step / 2)), z1 - z0), a)


def climb_solids(m, r0, r1, low, up, a0, a1, n):
    """Boxes that lean with the stair: from `low` to `up` above it, between two radii."""
    step, mid = (a1 - a0) / n, (r0 + r1) / 2
    rise = RISE * step / 360
    chord = 2 * mid * math.sin(math.radians(step / 2))
    lean = math.atan2(rise, chord)
    for i in range(n):
        a = a0 + step * (i + 0.5)
        f = Matrix.Translation(polar(mid * math.cos(math.radians(step / 2)) if r1 - r0 < 2 else mid, a, high(a))) @ Matrix.Rotation(math.radians(a), 4, "Z") @ Matrix.Rotation(lean, 4, "X") @ Matrix.Translation((0, 0, (low + up) / 2))
        m.solid_frame(f, (r1 - r0, 2 * r1 * math.tan(math.radians(step / 2)) / math.cos(lean), (up - low) * math.cos(lean)))


def globe(m, z, r=5.4, lite=False):
    m.ball("GlowTeal" if not lite else "Paint", (0, 0, z), r * 0.8, 16 if not lite else 9, 10 if not lite else 6, ao=False)
    if lite:
        return
    for a in (0, 60, 120):  # meridians of brass around the light
        band(m, r, [(BRASS, [(0.16, -0.2), (0.16, 0.2), (-0.16, 0.2), (-0.16, -0.2), (0.16, -0.2)])], circle(22), matrix=Matrix.Translation((0, 0, z)) @ Matrix.Rotation(math.radians(a), 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "X"), ao=False)
    band(m, r + 0.1, [(BRASS, [(0.25, -0.3), (0.25, 0.3), (-0.25, 0.3), (-0.25, -0.3), (0.25, -0.3)])], circle(24), matrix=Matrix.Translation((0, 0, z)), ao=False)
    orbit(m, (0, 0, z), r * 1.55, 0.9, 1.0, 28, 35, 32, stone=IVORY)
    orbit(m, (0, 0, z), r * 2.05, 0.7, 0.9, 20, 210, 36, stone=IVORY)
    for radius, lean, to, a in ((r * 1.55, 28, 35, 70), (r * 2.05, 20, 210, 190)):  # a small moon on each
        q = tilt((0, 0, z), lean, to) @ polar(radius, a)
        m.ball(BRASS, q, 0.95, 10, 7, ao=False)


def globe_tower():
    m = Model("GlobeTower")
    end = START + 360 * TURNS
    # --- the ground: a round podium with a step all around, the orbit in the floor of the shaft
    m.lathe(TRIM, [(16.4, -4), (16.4, 0.35), (15.4, 0.35), (15.4, 0.8), (14.6, 0.8), (0, 0.8)], (0, 0, -0.8), 32, smooth=20)
    solid_drum(m, 15.6, -3.0, 0.0)
    inlay(m, (0, 0, 0.02), 4.9)
    # --- the spiral: steps, its underside, the white ribbon outside, a string and a rail of brass inside
    n = 26 * TURNS
    v, f = [], []
    for i in range(n):
        a, b = START + 360 * TURNS * i / n, START + 360 * TURNS * (i + 1) / n
        z, d, q = TOP * i / n, TOP / n, len(v)
        for g, h in ((a, z), (a, z + d), (b, z + d)):
            v += [tuple(polar(IN_ - 0.1, g, h)), tuple(polar(OUT, g, h))]
        f += [(q, q + 1, q + 3, q + 2), (q + 2, q + 3, q + 5, q + 4)]
    m.mesh(TRIM, v, [t[::-1] for t in f], ao=True)
    helix(m, STONE, START, end, 18 * TURNS, [(IN_ - 0.1, -1.5), (OUT, -1.5)], flip=True)
    helix(m, IVORY, START, end, 22 * TURNS, [(12.0, -3.6), (12.9, -3.3), (12.9, 2.9), (12.5, 3.3), (12.0, 3.3), (12.0, -3.6)], smooth=35)
    helix(m, BRASS, START, end, 22 * TURNS, [(12.88, -2.9), (13.05, -2.9), (13.05, -2.5), (12.88, -2.5)], ao=False)
    helix(m, BRASS, START, end, 22 * TURNS, [(12.88, 2.2), (13.05, 2.2), (13.05, 2.6), (12.88, 2.6)], ao=False)
    helix(m, TRIM, START, end, 18 * TURNS, [(5.3, 0.55), (5.3, -1.6), (5.75, -1.6), (5.75, 0.55), (5.3, 0.55)][::-1], smooth=30)
    helix(m, BRASS, START, end, 20 * TURNS, [(5.4, 2.9), (5.7, 2.9), (5.7, 3.2), (5.4, 3.2), (5.4, 2.9)], ao=False)
    for i in range(12 * TURNS):
        a = START + 30 * i + 15
        p = polar(5.55, a, high(a))
        m.cylinder(BRASS, p + Vector((0, 0, 0.5)), p + Vector((0, 0, 3.0)), 0.1, sides=4, caps=False, ao=False)
    # slim columns carry the ribbon through the open band; behind every third a lamp
    for i in range(12 * (TURNS - 1) + 10):
        a = START + 30 * i + 62
        z0, z1 = high(a) + 3.2, min(high(a) + RISE - 3.5, TOP - 0.4)
        if z1 - z0 < 2 or 245 < a % 360 < 295 and i < 12 and z0 < 5:
            continue
        p = polar(12.45, a)
        m.cylinder(TRIM, (p.x, p.y, z0), (p.x, p.y, z1), 0.42, sides=7, caps=False, ao=False)
        if i % 3 == 0:
            q = around(a, 11.95, high(a) - 2.0 + RISE)
            if high(a) + RISE < TOP - 2:
                cube(m, "LampLit", q @ Matrix.Rotation(math.pi, 4, "Z") @ Matrix.Translation((0, -0.1, 0)), (0.9, 0.2, 1.6), skip="b", ao=False)
    # the foot of the first turn is closed, but for the door towards the road
    k, w0, w1 = 20, START, START + 302
    v = []
    for i in range(k + 1):
        a = w0 + (w1 - w0) * i / k
        for r in (12.9, 12.0):
            v += [tuple(polar(r, a, -0.8)), tuple(polar(r, a, max(0.1, high(a) - 3.3)))]
    m.mesh(IVORY, v, [(i * 4, i * 4 + 4, i * 4 + 5, i * 4 + 1) for i in range(k)] + [(i * 4 + 3, i * 4 + 7, i * 4 + 6, i * 4 + 2) for i in range(k)], smooth=40)
    for a in (START - 0.5, w1 + 0.5):  # the two jambs of the door
        g = around(a, 12.45)
        cube(m, TRIM, g @ Matrix.Translation((0, 0, 4.4)), (1.7, 1.9, 10.4), skip="d")
        cube(m, BRASS, g @ Matrix.Translation((0, 0, 8.6)), (1.9, 2.1, 0.5), skip="d", ao=False)
        pennant(m, tuple(g @ Vector((0, -1.0, 9.2))), 1.5, 6.0, a + 90, off=0.15, bar=False)
    sign(m, (0, -13.2, 11.6), 1.6, n=14)
    up_sign(m, tuple(polar(5.0, 40, 3.2)), 130, 0.9)
    up_sign(m, tuple(polar(5.0, 140, 5.6)), 230, 0.9)
    # --- two slim turrets beside it, higher than the balcony
    for s, top, tip in ((-1, TOP + 21, TOP + 36), (1, TOP + 15, TOP + 29)):
        x, y = s * 16.0, 3.0
        m.lathe(IVORY, [(3.4, -3), (3.3, 2), (2.9, 4), (2.7, TOP * 0.5), (2.6, top - 2.4)], (x, y, 0), 12, smooth=40)
        m.lathe(TRIM, [(2.6, top - 2.6), (3.3, top - 1.6), (3.6, top - 0.6), (3.6, top), (2.8, top)], (x, y, 0), 12, smooth=25)
        spire(m, (x, y, top), 3.3, tip - top, 10, tip=2.2)
        for z in range(10, int(top) - 8, 12):
            opening(m, (x, y - 2.72, z), 0.62, 3.0, 0, n=4, bars=1, cross=1, sill=False, lit=z % 24 < 12)
            m.lathe(BRASS, [(2.75, z - 2.2), (3.0, z - 2.1), (3.0, z - 1.7), (2.75, z - 1.6)], (x, y, 0), 12, smooth=30, ao=False)
        solid(m, (x, y, (top + tip - 6) / 2 - 1), (5.2, 5.2, tip - 6 + 2))
    # --- the balcony on a flare of stone; where the stair comes up its floor stays open
    m.lathe(TRIM, [(12.8, TOP - 6.5), (13.4, TOP - 4.5), (15.0, TOP - 2.4), (17.6, TOP - 1.2), (BALC, TOP - 1.0), (BALC, TOP - 0.1)], (0, 0, 0), 36, smooth=35)
    m.lathe(BRASS, [(BALC, TOP - 0.85), (BALC + 0.15, TOP - 0.85), (BALC + 0.15, TOP - 0.45), (BALC, TOP - 0.45)], (0, 0, 0), 36, smooth=35, ao=False)
    free0, free1 = START - 222, START  # the open part of the ring
    whole, shut = circle(36), [free1 + (free0 + 360 - free1) * i / 12 for i in range(13)]
    m.lathe("MarblePaving", [(BALC, 0), (OUT, 0)], (0, 0, TOP), 36, smooth=None)
    o = [tuple(polar(r, a, TOP)) for a in shut for r in (IN_ - 0.1, OUT)]
    m.mesh("MarblePaving", o, [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(12)])
    o = [tuple(polar(r, a, TOP - 1.2)) for a in shut for r in (IN_ - 0.1, OUT)]
    m.mesh(STONE, o, [(i * 2 + 2, i * 2 + 3, i * 2 + 1, i * 2) for i in range(12)])
    m.lathe(TRIM, [(IN_ + 0.15, -1.2), (IN_ + 0.15, 0.55), (IN_ - 0.3, 0.55), (IN_ - 0.3, -1.2)], (0, 0, TOP), 24, smooth=None)
    for r, a0, a1, c in ((IN_, 0, 360, 10), (OUT + 0.2, free0, free1 - 26, 8)):
        rail(m, [tuple(polar(r, a0 + (a1 - a0) * i / c, TOP)) for i in range(c)] + ([] if a1 - a0 == 360 else [tuple(polar(r, a1, TOP))]), a1 - a0 == 360, every=20, lamps=False, w=0.8)
        ring_solids(m, r - 0.35, r + 0.35, TOP, TOP + 3.4, a0, a1, c)
    rail(m, [tuple(polar(IN_ + 0.4, free0 - 2, TOP)), tuple(polar(OUT, free0 - 2, TOP))], every=20, lamps=False, w=0.8)
    p = polar((IN_ + OUT) / 2, free0 - 2, TOP + 1.7)
    solid(m, p, (OUT - IN_, 0.7, 3.4), free0 - 2)
    rail(m, [tuple(polar(BALC - 0.7, i * 22.5, TOP)) for i in range(16)], True, every=14, lamps=True)
    ring_solids(m, BALC - 1.1, BALC - 0.3, TOP, TOP + 3.6, 0, 360, 16)
    ring_solids(m, OUT - 0.1, BALC, TOP - 1.4, TOP, 0, 360, 16)
    ring_solids(m, IN_, OUT + 0.2, TOP - 1.2, TOP, free1, free0 + 360, 6)
    # --- its roof on eight columns: below it the floor of those who fell up
    for i in range(8):
        p = polar(14.2, i * 45 + 22.5)
        column_lite(m, p.x, p.y, TOP, ROOF_ - 0.9, 0.62, 8)
        solid(m, (p.x, p.y, (TOP + ROOF_) / 2), (1.5, 1.5, ROOF_ - TOP))
    m.lathe(STONE, [(0, ROOF_), (13.0, ROOF_)][::-1], (0, 0, 0), 32, smooth=None)
    inlay(m, (0, 0, ROOF_ - 0.03), 5.0, True)
    for i in range(4):  # arrows that lead from over the shaft to over the floor
        g = math.radians(i * 90 + 45)
        d, e = Vector((math.cos(g), math.sin(g), 0)), Vector((-math.sin(g), math.cos(g), 0))
        for r in (6.6, 8.4):
            q = [d * r - e * 1.1, d * (r + 1.1), d * r + e * 1.1, d * (r + 0.55) + e * 1.1, d * (r + 1.65), d * (r + 0.55) - e * 1.1]
            m.mesh("GlowTeal", [(t.x, t.y, ROOF_ - 0.05) for t in q], [(0, 5, 4, 1), (1, 4, 3, 2)], ao=False)
            m.mesh("GlowTeal", [(t.x, t.y, ROOF_ - 0.05) for t in q], [(1, 4, 5, 0), (2, 3, 4, 1)], ao=False)
    m.lathe(TRIM, [(13.0, ROOF_), (15.2, ROOF_ - 0.2), (15.8, ROOF_ + 0.6), (16.6, ROOF_ + 1.0), (16.6, ROOF_ + 1.9), (15.0, ROOF_ + 2.1)], (0, 0, 0), 32, smooth=25)
    m.lathe(BRASS, [(15.7, ROOF_ + 0.2), (15.95, ROOF_ + 0.2), (15.95, ROOF_ + 0.55), (15.7, ROOF_ + 0.55)], (0, 0, 0), 32, smooth=25, ao=False)
    m.lathe("RoofTeal", [(15.2, ROOF_ + 2.0), (13.6, ROOF_ + 4.2), (10.2, ROOF_ + 6.2), (6.0, ROOF_ + 7.4), (3.4, ROOF_ + 8.0)], (0, 0, 0), 32, smooth=60)
    for i in range(16):
        a = i * 22.5
        d = [polar(r * 1.005, a, ROOF_ + h) for r, h in ((15.2, 2.0), (13.6, 4.2), (10.2, 6.2), (6.0, 7.4), (3.4, 8.0))]
        m.sweep(BRASS, d, [(-0.16, 0), (0.16, 0), (0.16, 0.22), (-0.16, 0.22)], caps=False, ao=False)
    solid_drum(m, 15.4, ROOF_, ROOF_ + 2.0)
    solid_drum(m, 10.5, ROOF_ + 2, ROOF_ + 6.4, boxes=2)
    # --- and on it the globe
    m.lathe(TRIM, [(3.6, ROOF_ + 7.6), (3.6, ROOF_ + 8.6), (2.2, ROOF_ + 9.4), (1.6, ROOF_ + 11.4), (2.4, ROOF_ + 12.8)], (0, 0, 0), 14, smooth=45)
    m.lathe(BRASS, [(2.4, ROOF_ + 12.8), (2.7, ROOF_ + 13.1), (2.4, ROOF_ + 13.6), (0, ROOF_ + 13.6)], (0, 0, 0), 14, smooth=45, ao=False)
    globe(m, ROOF_ + 18.6)
    solid(m, (0, 0, ROOF_ + 13), (8, 8, 22))
    # --- the stair as it is walked on, its ribbon, its rail
    climb_solids(m, IN_ - 0.2, OUT + 0.3, -1.5, 0.28, START, end, 11 * TURNS)
    climb_solids(m, OUT, OUT + 0.9, -3.5, 3.2, START, end - 4, 11 * TURNS)
    climb_solids(m, IN_ - 0.3, IN_ + 0.1, 0.2, 3.1, START, end, 9 * TURNS)
    for i in range(9):
        a = w0 + (w1 - w0) * (i + 0.5) / 9
        h = max(0.5, high(a) - 1)
        solid(m, polar(12.45, a, h / 2 - 0.4), (0.9, 2 * 12.9 * math.tan(math.radians((w1 - w0) / 18)), h + 0.8), a)
    # green at its foot and over the edge of the balcony
    for i, a in enumerate((318, 345, 15, 60, 100, 140, 175, 205, 222)):
        bloom(m, tuple(polar(14.6, a, -0.1)), (1.9, 1.9, 2.1), 9, 6, 1.15, 0.95, (HYDRANGEA, WHITES, BLUES)[i % 3], seed=i + 2)
    for i in range(6):
        a = i * 60 + 12
        p, q = polar(BALC + 0.1, a, TOP - 0.1), polar(BALC + 0.1, a + 24, TOP - 0.1)
        wisteria(m, p, q, 5.5, 1.6, 1.5, yaw=a + 12 + 90, seed=i + 3, green=0.45)
    m.fold()
    m.save(ao=0.55, reach=10, preview=[((46, -70, 30), (0, 0, 44), 24), ((7, -34, 7), (0, 0, 9), 22), ((30, -34, TOP + 12), (0, 0, TOP + 8), 24), ((0.5, -3, 2), (0, 0, 40), 16)])

    def simple(f):
        f.lathe(TRIM, [(16.0, -3), (16.0, 0), (12.9, 0)], (0, 0, 0), 12, smooth=20)
        f.lathe("Paint", [(11.9, 0), (11.9, TOP)], (0, 0, 0), 14, smooth=50)["gt_hex"] = "#8d8474"
        helix(f, IVORY, START, end, 12 * TURNS, [(12.9, -3.4), (12.9, 3.3)], ao=False)
        f.lathe(TRIM, [(12.8, TOP - 6), (18, TOP - 1), (18, TOP + 3.2), (17, TOP + 3.2)], (0, 0, 0), 14, smooth=30)
        for i in range(8):
            p = polar(14.2, i * 45 + 22.5)
            f.box(STONE, (p.x, p.y, TOP + 6), (1.5, 1.5, 12), i * 45, skip="td")
        f.lathe(TRIM, [(0, ROOF_), (16.6, ROOF_), (16.6, ROOF_ + 2)], (0, 0, 0), 14, smooth=None)
        f.lathe("RoofTeal", [(16.6, ROOF_ + 2), (11, ROOF_ + 5.8), (3, ROOF_ + 8), (1.6, ROOF_ + 13.6)], (0, 0, 0), 14, smooth=50)
        globe(f, ROOF_ + 18.6, lite=True)
        f.objects[-1]["gt_hex"] = "#7fe3ea"
        for r, lean, to in ((8.4, 28, 35), (11, 20, 210)):
            band(f, r, [(BRASS, [(0.6, -0.6), (0.6, 0.6), (-0.6, 0), (0.6, -0.6)])], circle(16), matrix=tilt((0, 0, ROOF_ + 18.6), lean, to), ao=False)
        for s, top, tip in ((-1, TOP + 21, TOP + 36), (1, TOP + 15, TOP + 29)):
            f.lathe(IVORY, [(3.2, -3), (2.6, top - 2), (3.5, top)], (s * 16, 3, 0), 7, smooth=40)
            f.lathe("RoofTeal", [(3.6, top), (1.6, top + (tip - top) * 0.5), (0, tip)], (s * 16, 3, 0), 7, smooth=40)
    far("GlobeTower", simple, preview=[((46, -70, 30), (0, 0, 44), 24)])


if __name__ == "__main__":
    main({"GlobeTower": globe_tower})
