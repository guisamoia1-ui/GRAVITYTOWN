"""landmarks_works: BeaconPillar lines the great avenue (board GT-S061-V01 HERO: pillars with banners and a lamp of turquoise light),
InstitutePortal is the pointed gate of glass and rings of light before the Institute (V04 ACADEMY), GravityCrane is the crane of the
Bonded Stores, which lifts with a field instead of a rope (V04 MARKET & WORKS). `blend.sh landmarks_works`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *


def beacon():
    m = Model("BeaconPillar")
    for w, z0, z1, mat in ((4.4, -1.5, 0.9, STONE), (4.0, 0.9, 1.3, TRIM), (3.3, 1.3, 2.2, STONE), (2.7, 2.2, 10.6, IVORY), (3.2, 10.6, 11.0, BRASS), (3.5, 11.0, 11.8, TRIM)):
        m.box(mat, (0, 0, (z0 + z1) / 2), (w, w, z1 - z0), skip="d", ao=mat != BRASS)
    for s in (-1, 1):  # sunk panels with a thin frame
        for yaw in (0, 90):
            q = Matrix.Rotation(math.radians(yaw), 4, "Z")
            cube(m, TRIM, q @ Matrix.Translation((0, s * 1.38, 6.3)), (1.7, 0.1, 7.0), ao=False)
    # the lamp: a drum of light between brass rings, under a broad hat
    m.lathe("GlowTeal", [(1.15, 12.2), (1.25, 13.4), (1.15, 14.6)], (0, 0, 0), 12, smooth=60, ao=False)
    for z, r in ((11.8, 1.6), (13.3, 1.5), (14.6, 1.6)):
        m.lathe(BRASS, [(r - 0.45, z), (r, z + 0.05), (r, z + 0.35), (r - 0.45, z + 0.4)], (0, 0, 0), 12, smooth=30, ao=False)
    for i in range(4):
        p = polar(1.4, i * 90 + 45)
        m.box(BRASS, (p.x, p.y, 13.3), (0.22, 0.22, 3.0), skip="td", ao=False)
    m.lathe(TRIM, [(1.2, 14.9), (2.9, 15.2), (2.9, 15.6), (1.2, 16.5)], (0, 0, 0), 12, smooth=30)
    m.lathe(BRASS, [(1.2, 16.5), (0.7, 16.9), (0.35, 17.6), (0, 18.6)], (0, 0, 0), 8, smooth=50, ao=False)
    pennant(m, (0, -1.9, 10.3), 2.9, 8.2, 0, off=0.25)
    bloom(m, (0, -2.1, 0.9), (1.9, 0.7, 0.9), 6, 5, 0.9, 0.7, HYDRANGEA, seed=3)
    solid(m, (0, 0, 5.3), (3.6, 3.6, 13))
    m.save(ao=0.5, reach=5, preview=[((-9, -16, 10), (0, 0, 8.5), 30)])

    def simple(f):
        f.box(IVORY, (0, 0, 5.2), (3.2, 3.2, 13), skip="d")
        f.box("GlowTeal", (0, 0, 13.3), (2.2, 2.2, 2.8), skip="td", ao=False)
        f.lathe(TRIM, [(2.9, 14.9), (2.4, 15.6), (0, 18)], (0, 0, 0), 6, smooth=30)
        f.tint(f.mesh("Paint", [(-1.4, -2.0, 10), (1.4, -2.0, 10), (1.4, -2.0, 3.6), (0, -2.0, 2.2), (-1.4, -2.0, 3.6)], [(4, 3, 2, 1, 0)]), lambda p: "#1f6f74")
    far("BeaconPillar", simple)


def ogive(half, spring, rise, n=9):
    """A pointed arch: from the left foot over the tip to the right foot."""
    c = (rise * rise - half * half) / (2 * half)  # two arcs, each around a point on the other side
    end = math.acos(c / (half + c))
    left = [(c - (half + c) * math.cos(end * i / n), spring + (half + c) * math.sin(end * i / n)) for i in range(n + 1)]
    left[-1] = (0.0, spring + rise)
    return [(-half, 0)] + left + [(-x, z) for x, z in left[-2::-1]] + [(half, 0)]


def frame_of(m, material, inner, outer, y0, y1, smooth=25, ao=True):
    """A frame between two pointed lines, with its front, its soffit and its back."""
    k, v, f = len(inner), [], []
    for (a, b), (c, d) in zip(inner, outer):
        v += [(a, y0, b), (c, y0, d), (c, y1, d), (a, y1, b)]
    for i in range(k - 1):
        a, b = i * 4, i * 4 + 4
        f += [(a, a + 1, b + 1, b)[::-1], (a + 1, a + 2, b + 2, b + 1)[::-1], (a + 2, a + 3, b + 3, b + 2)[::-1], (a + 3, a, b, b + 3)[::-1]]
    return m.mesh(material, v, f, smooth=smooth, ao=ao)


def portal():
    """Stands before the block of the gate: 30 wide and 13 high stay open below its glass."""
    m = Model("InstitutePortal")
    lines = {h: ogive(h, 24 + (24 - h) * 0.0, 40 * h / 24, 10) for h in (15.5, 18.2, 20.9, 24.0, 27.2)}
    frame_of(m, STONE, lines[24.0], lines[27.2], -2.6, 1.6)
    frame_of(m, BRASS, [(x * 0.985, z * 0.992) for x, z in lines[24.0]], lines[24.0], -2.9, -0.4, ao=False)
    out = ogive(28.4, 24, 47.3, 10)
    frame_of(m, TRIM, lines[27.2][1:-1], out[1:-1], -3.2, 2.0)
    for h in (20.9, 18.2, 15.5):  # slim ribs, each with a line of light
        a = ogive(h, 24, 40 * h / 24, 10)
        frame_of(m, TRIM, [(x * (1 - 0.55 / h), z - 0.3 if 0 < i < len(a) - 1 else z) for i, (x, z) in enumerate(a)], a, -1.0, 0.2)
        frame_of(m, "GlowTeal", [(x * (1 - 0.3 / h), z - 0.12 if 0 < i < len(a) - 1 else z) for i, (x, z) in enumerate(a)], a, -1.25, -1.05, ao=False)
    top = [(x, z) for x, z in lines[15.5] if z > 23]  # the glass starts at the height of a balcony
    m.mesh("Glass", [(x, -0.35, z) for x, z in top], [tuple(range(len(top)))[::-1], tuple(range(len(top)))])
    m.box(TRIM, (0, -0.4, 23.6), (31, 1.8, 1.1))
    m.box(BRASS, (0, -0.4, 22.9), (31, 2.0, 0.35), ao=False)
    for x in (-10, -5, 0, 5, 10):
        h = next(z0 + (z1 - z0) * (x - x0) / (x1 - x0) for (x0, z0), (x1, z1) in zip(top, top[1:]) if x0 <= x <= x1)
        m.box(BRASS, (x, -0.4, (24 + h) / 2), (0.28, 0.35, h - 24), skip="td", ao=False)
    sign(m, (0, -1.3, 34.5), 5.6, thick=0.32, n=28)
    for a, r in ((24, 7.4), (200, 8.6)):  # two rings of light around the sign
        band(m, r, [("GlowTeal", [(0.1, -0.1), (0.1, 0.1), (-0.1, 0.1), (-0.1, -0.1), (0.1, -0.1)])], circle(36), matrix=Matrix.Translation((0, -1.3, 34.5)) @ Matrix.Rotation(math.radians(a), 4, "Z") @ Matrix.Rotation(math.radians(78), 4, "X"), ao=False)
    m.lathe(BRASS, [(1.0, 71.0), (0.7, 73.5), (1.3, 74.6), (0.5, 76), (0, 80)], (0, -0.6, 0), 8, smooth=50, ao=False)
    for s in (-1, 1):
        m.box(STONE, (s * 25.6, -0.6, 1.2), (5.4, 6.0, 2.4), skip="d")
        m.box(TRIM, (s * 25.6, -0.6, 2.7), (5.9, 6.5, 0.6))
        bloom(m, (s * 25.6, -4.0, 0.2), (2.6, 1.1, 1.6), 9, 7, 1.0, 0.85, HYDRANGEA if s > 0 else BLUES, seed=5)
        solid(m, (s * 25.6, -0.6, 13), (5.2, 5.0, 26))
        solid(m, (s * 23.0, -0.6, 36), (6.0, 4.2, 20), 0)
        solid(m, (s * 13.5, -0.6, 55), (15, 4.2, 18), 0)
        for k, x in enumerate((33.0, 41.0)):  # four tall banners on masts
            z1 = 37 - k * 5
            m.lathe(TRIM, [(1.6, 0), (1.6, 1.4), (0.9, 2.0)], (s * x, 1.0, 0), 8, smooth=25)
            m.cylinder(BRASS, (s * x, 1.0, 1.8), (s * x, 1.0, z1), 0.34, sides=7, caps=False, ao=False)
            m.lathe(BRASS, [(0.34, 0), (0.95, 0.9), (0.3, 1.9), (0, 4.2)], (s * x, 1.0, z1), 8, smooth=50, ao=False)
            pennant(m, (s * x, 0.9, z1 - 1.0), 5.4, 25 - k * 3, 0, off=0.5)
            solid(m, (s * x, 1.0, z1 / 2), (1.4, 1.4, z1))
    m.fold()
    m.save(ao=0.55, reach=8, preview=[((-44, -74, 20), (0, 0, 33), 26)])

    def simple(f):
        a, b = ogive(23.6, 24, 40, 4), ogive(28.4, 24, 47.3, 4)
        frame_of(f, STONE, a, b, -3, 2)
        t = [(x, z) for x, z in ogive(20, 24, 33, 4) if z > 22]
        f.mesh("GlowTeal", [(x, -0.4, z) for x, z in t], [(i, i + 1, 0) for i in range(0)], ao=False) if False else None
        frame_of(f, "GlowTeal", ogive(18.4, 24, 31, 4), ogive(19.2, 24, 32.4, 4), -1.2, -1.0, ao=False)
        for s in (-1, 1):
            for k, x in enumerate((33.0, 41.0)):
                z = 36 - k * 5
                f.tint(f.mesh("Paint", [(s * x - 2.7, 0.4, z), (s * x + 2.7, 0.4, z), (s * x + 2.7, 0.4, z - 20), (s * x, 0.4, z - 24), (s * x - 2.7, 0.4, z - 20)], [(4, 3, 2, 1, 0)]), lambda p: "#1f6f74")
    far("InstitutePortal", simple, preview=[((-44, -74, 20), (0, 0, 33), 26)])


def crate(m, at, size=5.0, lean=(0, 0)):
    """A case of the Bonded Stores: boards, corners of brass, a seal on each side."""
    q = Matrix.Translation(at) @ Matrix.Rotation(math.radians(lean[1]), 4, "Z") @ Matrix.Rotation(math.radians(lean[0]), 4, "X")
    a = size / 2
    cube(m, "WoodLight", q, (size * 0.94, size * 0.94, size * 0.94))
    for i in range(3):
        for s in (-1, 1):
            for t in (-1, 1):
                c, d = [0, 0, 0], [0.16 * size] * 3
                c[(i + 1) % 3], c[(i + 2) % 3], d[i] = s * (a - 0.08 * size), t * (a - 0.08 * size), size * 1.0
                cube(m, "WoodDark", q @ Matrix.Translation(c), d, ao=False)
    for yaw in (0, 90, 180, 270):
        sign(m, tuple(q @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Vector((0, -a * 0.97, 0))), size * 0.24, yaw=yaw + lean[1], thick=0.1, n=10)


def crane():
    m = Model("GravityCrane")
    m.lathe(STONE, [(8.6, -4), (8.6, 0.6), (8.0, 1.0), (8.0, 1.9)], (0, 0, 0), 20, smooth=25)
    m.lathe(TRIM, [(8.0, 1.9), (8.3, 2.0), (8.3, 2.5), (7.9, 2.7), (0, 2.7)], (0, 0, 0), 20, smooth=20)
    for i in range(3):  # three steps to the south
        m.box(TRIM, (0, -8.3 - (2 - i) * 1.0, 0.45 + i * 0.9 - 0.45), (6, 2.2, 0.9 * (1 if i else 1)), skip="d")
    # the mast: a braided column of three shafts
    for k in range(3):
        v = [polar(2.3 - 0.9 * t, 120 * k + 150 * t, 2.6 + 25.4 * t) for t in (i / 12 for i in range(13))]
        for a, b in zip(v, v[1:]):
            m.cylinder(IVORY, tuple(a), tuple(b), 0.95, sides=7, caps=False)
    for z, r in ((3.2, 3.9), (11, 3.0), (19, 2.6), (27.4, 2.6)):
        m.lathe(BRASS, [(r - 0.6, z - 0.5), (r, z - 0.3), (r, z + 0.3), (r - 0.6, z + 0.5)], (0, 0, 0), 14, smooth=40, ao=False)
    m.lathe("GlowTeal", [(0.55, 3.5), (0.55, 27)], (0, 0, 0), 8, smooth=60, ao=False)
    # the head turns on a brass ring: a cabin with a teal cap, a jib towards the front and a stone that balances it
    m.lathe(TRIM, [(2.6, 27.8), (4.2, 28.4), (4.4, 29.0), (4.4, 29.6), (0, 29.6)], (0, 0, 0), 16, smooth=25)
    m.lathe(IVORY, [(3.0, 29.6), (3.0, 33.6)], (0, 0, 0), 12, smooth=40)
    for i in range(6):
        p = polar(2.98, i * 60 + 30)
        opening(m, (p.x, p.y, 30.5), 0.75, 1.6, i * 60 + 120, n=4, bars=1, cross=0, sill=False, lit=i % 2 == 0)
    m.lathe(TRIM, [(3.0, 33.4), (3.7, 33.8), (3.7, 34.3), (3.2, 34.5)], (0, 0, 0), 12, smooth=25)
    m.lathe("RoofTeal", [(3.5, 34.3), (2.9, 35.9), (1.6, 37.1), (0.5, 37.6)], (0, 0, 0), 12, smooth=60)
    m.lathe(BRASS, [(0.5, 37.5), (0.7, 38.1), (0.2, 39), (0, 41)], (0, 0, 0), 6, smooth=50, ao=False)
    rise = lambda t: 28.6 + 9.0 * math.sin(t * math.pi * 0.62) - 1.5 * t
    for s in (-1, 1):
        line = [(s * (1.7 - 0.7 * t), -2.6 - 27 * t, rise(t)) for t in (i / 10 for i in range(11))]
        m.sweep(IVORY, line, [(-0.45, -0.7), (0.45, -0.7), (0.45, 0.7), (-0.45, 0.7)])
        m.sweep(BRASS, [(x, y, z + 0.72) for x, y, z in line], [(-0.5, -0.1), (0.5, -0.1), (0.5, 0.12), (-0.5, 0.12)], ao=False)
    for i in range(1, 10):
        t = i / 10
        m.box(BRASS, (0, -2.6 - 27 * t, rise(t)), (3.0 - 1.4 * t, 0.35, 0.5), skip="lr", ao=False)
    solid(m, (0, 0, 15), (4.6, 4.6, 26))
    solid(m, (0, 0, 31), (7.0, 7.0, 7.2))
    for i in range(4):
        t0, t1 = i / 4, (i + 1) / 4
        a, b = Vector((0, -2.6 - 27 * t0, rise(t0))), Vector((0, -2.6 - 27 * t1, rise(t1)))
        d = b - a
        m.solid_frame(Matrix.Translation((a + b) / 2) @ Matrix.Rotation(math.atan2(d.z, -d.y) * -1, 4, "X"), (3.6, d.length + 0.3, 1.4))
    # the stone behind: a globe in two rings
    m.sweep(IVORY, [(0, 2.4, 30.2), (0, 6.5, 31.2), (0, 9.4, 31.0)], [(-0.7, -0.6), (0.7, -0.6), (0.7, 0.6), (-0.7, 0.6)])
    m.ball(STONE, (0, 11.6, 30.4), 2.6, 14, 9)
    orbit(m, (0, 11.6, 30.4), 3.4, 0.5, 0.7, 20, 60, 22, stone=IVORY)
    solid(m, (0, 9, 30.6), (4.4, 9, 4.4))
    # the eye of the jib throws the field: rings of light, and in it the case
    y, z = -30.6, rise(1.0)
    orbit(m, (0, y, z - 0.6), 3.3, 0.9, 1.2, 0, 0, 24, stone=IVORY)
    m.lathe("GlowTeal", [(2.6, z - 1.15), (0, z - 1.15)][::-1], (0, y, 0), 18, ao=False)
    solid(m, (0, y, z - 0.6), (6.6, 6.6, 1.6))
    for k, r in enumerate((2.5, 3.0, 3.5)):
        band(m, r, [("GlowTeal", [(0.08, -0.08), (0.08, 0.08), (-0.08, 0.08), (-0.08, -0.08), (0.08, -0.08)])], circle(24), at=(0, y, z - 3.6 - k * 2.6), ao=False)
    crate(m, (0, y, z - 13.5), 5.0, (8, 24))
    solid(m, (0, y, z - 13.5), (5.4, 5.4, 5.2), 24)
    solid_drum(m, 8.0, -3.5, 2.7)
    for i in range(3):
        solid(m, (0, -8.3 - (2 - i) * 1.0, 0.45 + i * 0.9 - 0.45), (6, 2.2, 0.9))
    up = ((-5.4, 2.6), (5.2, 3.2), (4.6, -4.4))  # cases that wait on the base
    for i, (x, y_) in enumerate(up[:2]):
        crate(m, (x, y_, 4.4), 3.4, (0, 15 + i * 40))
        solid(m, (x, y_, 4.4), (3.4, 3.4, 3.4), 15 + i * 40)
    m.fold()
    m.save(ao=0.55, reach=8, preview=[((40, -52, 20), (0, -8, 20), 28), ((10, -22, 6), (0, 0, 16), 20)])

    def simple(f):
        f.lathe(STONE, [(8.4, -3), (8.0, 2.6), (0, 2.6)], (0, 0, 0), 10, smooth=20)
        f.lathe(IVORY, [(2.8, 2.6), (1.9, 28), (4.3, 29), (3.0, 29.8), (3.0, 34)], (0, 0, 0), 8, smooth=40)
        f.lathe("RoofTeal", [(3.7, 34), (2.9, 36), (0, 38)], (0, 0, 0), 8, smooth=60)
        for a, b in ((0, 0.34), (0.34, 0.67), (0.67, 1)):
            p, q = (0, -2.6 - 27 * a, rise(a)), (0, -2.6 - 27 * b, rise(b))
            f.sweep(IVORY, [p, q], [(-1.5, -0.7), (1.5, -0.7), (1.5, 0.7), (-1.5, 0.7)])
        f.lathe(BRASS, [(3.7, -1), (3.7, 1), (2.4, 1)], (0, -30.6, rise(1.0) - 0.6), 10)
        f.ball(STONE, (0, 11, 30.5), 3, 8, 5)
        f.tint(f.box("Paint", (0, -30.6, rise(1.0) - 13.5), (5, 5, 5), 24), lambda p: "#a9713f")
    far("GravityCrane", simple, preview=[((40, -52, 20), (0, -8, 20), 28)])


if __name__ == "__main__":
    main({"BeaconPillar": beacon, "InstitutePortal": portal, "GravityCrane": crane})
