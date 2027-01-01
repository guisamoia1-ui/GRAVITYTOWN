"""landmarks_palace: the White Palace on the high north-west tip (the white temple with spires of boards 01-MASTER and 04-LANDMARKS).
112 wide, 50 deep, steps and an eight-column porch to the south, a passage 14 wide and 16 high from front to back, a teal dome of 34
and six slender spires. `blend.sh landmarks_palace`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

FLOOR, PORCH, ROOF, WING = 4.0, 24.0, 31.0, 18.5  # heights: podium, terrace over the porch, roof of the hall, roof of the wings
CY = 5.0  # the dome stands over the middle of the hall
SPIRES = ((27.5, 13.5, 3.6, 62, 95), (36.9, -9.6, 3.2, 44, 72), (52.0, -4.5, 2.8, 30, 51))  # x, y, r, gallery, tip


RIBBON = ((0, CY, 60.0), 40.6, 21.0, 102.0)  # middle, radius, lean and where it leans to: one sees into it from the city below


def ribbon_at(x, y):
    """The point of the ribbon over this place of the plan."""
    q = tilt(RIBBON[0], RIBBON[2], RIBBON[3])
    return min((q @ polar(RIBBON[1], a) for a in range(0, 360, 2)), key=lambda p: (p.x - x) ** 2 + (p.y - y) ** 2)


def palace():
    m = Model("WhitePalace")
    # the podium and its steps
    slab(m, STONE, -55.4, 55.4, -17.4, 24.4, 0, FLOOR - 0.6, skip="tdb")
    for x0, x1 in ((-55.4, -8), (8, 55.4)):
        slab(m, STONE, x0, x1, 24.3, 24.4, 0, FLOOR - 0.6, skip="tdflr")
    out = [(-8, 24.4, FLOOR - 0.6), (-55.4, 24.4, FLOOR - 0.6), (-55.4, -17.4, FLOOR - 0.6), (-24.6, -17.4, FLOOR - 0.6)]
    for s in (1, -1):
        way = out if s > 0 else [(-x, y, z) for x, y, z in out[::-1]]
        strip(m, TRIM, way, [(0, 0), (0.5, 0.15), (0.5, 0.6), (-1.2, 0.6)])
        strip(m, TRIM, [(x, y, 0) for x, y, z in way], [(0.6, 0), (0.6, 0.9), (0, 1.2)])
    slab(m, "MarblePaving", -24.6, 24.6, -17.4, -16.6, FLOOR - 0.2, FLOOR, skip="dlrfb")
    wall(m, "MarblePaving", -54.4, 54.4, -16.6, 20, FLOOR - 0.2, FLOOR, skip="dlrfb")
    for x0, x1 in ((-54.4, -8), (8, 54.4)):
        slab(m, "MarblePaving", x0, x1, 20, 23.4, FLOOR - 0.2, FLOOR, skip="dlrfb")
    flight(m, -23, 23, -25, 0, FLOOR, 7.6, 8)
    for s in (-1, 1):  # stone cheeks with a lamp post and a planter
        slab(m, STONE, s * 23 - (0 if s > 0 else 2.6), s * 23 + (2.6 if s > 0 else 0), -25, -17.3, 0, FLOOR + 0.2, skip="db")
        slab(m, TRIM, s * 23 - (0.3 if s > 0 else 2.9), s * 23 + (2.9 if s > 0 else 0.3), -25.0, -17.2, FLOOR + 0.2, FLOOR + 0.7, skip="d")
        planter(m, (s * 24.3, -19, FLOOR + 0.7), 2.3, 3.2, 1.6, flowers=None, green=False)
        bloom(m, (s * 24.3, -19, FLOOR + 2.4), (1.3, 1.8, 1.3), 10, 7, 0.95, 0.8, HYDRANGEA, seed=4)
        lantern(m, (s * 24.3, -23.4, FLOOR + 0.7), 7.5)
    flight(m, -8, 8, 24.98, 0, FLOOR, 4.98, 8, back=True)  # steps to the north, in the podium
    for s in (-1, 1):
        slab(m, STONE, s * 8 - 0.05, s * 8 + 0.05, 20, 24.4, 0, FLOOR, skip="tdfb")
    # the hall: two blocks with the passage between them, an arched front and back
    for s in (-1, 1):
        a, b = sorted((s * 12, s * 36))
        for z0, z1 in ((FLOOR + 1.7, PORCH - 0.8), (PORCH + 0.35, ROOF - 0.4)):
            wall(m, IVORY, a, b, -10, 20, z0, z1, "td" + ("l" if s > 0 else "r"), 6)
        for x in (s * 14.2, s * 21.2, s * 28.2, s * 35.0):  # pilasters behind the columns of the porch
            for y, k in ((-10, -1), (20, 1)):
                m.box(STONE, (x, y + k * 0.35, (FLOOR + PORCH) / 2), (1.7, 0.9, PORCH - FLOOR - 1.4), skip="td" + ("b" if k < 0 else "f"))
                m.box(TRIM, (x, y + k * 0.5, PORCH - 1.4), (2.4, 1.3, 1.2), skip="t" + ("b" if k < 0 else "f"))
                m.box(BRASS, (x, y + k * 0.42, PORCH - 2.3), (1.9, 1.1, 0.4), skip="td" + ("b" if k < 0 else "f"), ao=False)
    for y, yaw in ((-10, 0), (20, 180)):
        arch(m, (0, y + (0.6 if yaw == 0 else -0.6), FLOOR), 24, ROOF - FLOOR, 7, 9, 1.2, "round", yaw, 16, wall=IVORY, mould=1.1, back=False)
    # the passage: walls with niches of light, a vault with ribs
    pts = m.arch_points(7, 9, "round", 12)
    v = [(x, y, FLOOR + z) for x, z in pts for y in (-9, 19)]
    m.mesh(IVORY, v, [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(len(pts) - 1)], smooth=30)
    for y in (-3.2, 5, 13.2):
        m.sweep_arch(TRIM, (0, y, FLOOR), 6.4, 9, [(0, -0.7), (0, 0.7), (0.65, 0.7), (0.65, -0.7)], "round", 0, 12, 6.4, caps=False)
        m.sweep_arch(BRASS, (0, y, FLOOR), 6.3, 9, [(0, -0.18), (0, 0.18), (0.14, 0.18), (0.14, -0.18)], "round", 0, 12, 6.3, caps=False, ao=False)
    for y in (0.9, 9.1):
        for s, yaw in ((-1, 90), (1, -90)):
            opening(m, (s * 6.98, y, FLOOR + 2.2), 1.3, 4.4, yaw, bars=2, cross=2, lit=True)
    m.cylinder(BRASS, (0, 5, FLOOR + 13), (0, 5, FLOOR + 15.6), 0.1, sides=4, caps=False, ao=False)
    m.ball("LampLit", (0, 5, FLOOR + 12.2), 0.95, 12, 8, ao=False)
    for lean, to in ((25, 30), (65, 160)):
        band(m, 1.7, [(BRASS, [(0.12, -0.14), (0.12, 0.14), (-0.12, 0.14), (-0.12, -0.14), (0.12, -0.14)])], circle(18), matrix=tilt((0, 5, FLOOR + 12.2), lean, to), ao=False)
    # the porch: eight columns, a beam, a terrace with a railing
    for s in (-1, 1):
        for x in (9.6, 17.7, 24.7, 31.6):
            column_lite(m, s * x, -15.2, FLOOR, PORCH - 3.6, 1.15, 8)
    wall(m, STONE, -33.4, 33.4, -16.9, -10, PORCH - 3.6, PORCH - 0.9, "tb")
    way = [(-33.4, -10, 0), (-33.4, -16.9, 0), (33.4, -16.9, 0), (33.4, -10, 0)]
    crownline(m, [(x, y, PORCH - 1.0) for x, y, _ in way], 1.15, False)
    strip(m, BRASS, [(x, y, PORCH - 3.1) for x, y, _ in way], [(0, 0), (0.12, 0), (0.12, 0.3), (0, 0.3)], ao=False)
    wall(m, "MarblePaving", -33.4, 33.4, -16.9, -10, PORCH, PORCH + 0.15, "dlrfb")
    for i in range(-3, 4):  # discs of brass on the beam, the orbit in the middle
        if i:
            m.lathe(BRASS, [(0.85, 0), (0.75, 0.22), (0.35, 0.16), (0, 0.4)], (i * 8.1 + (0.4 if i > 0 else -0.4), -16.9, PORCH - 2.0), 10, axis=(0, -1, 0), smooth=30, ao=False)
    m.lathe(STONE, [(4.3, 0), (4.3, 1.1), (3.7, 1.1), (3.5, 0.9), (0, 0.9)], (0, -16.0, PORCH + 0.1), 20, (0, 180), axis=(0, -1, 0), smooth=20)  # a round gable carries the sign
    m.lathe(STONE, [(0, 0), (4.3, 0)][::-1], (0, -16.0, PORCH + 0.1), 20, (0, 180), axis=(0, -1, 0))
    sign(m, (0, -17.0, PORCH + 2.0), 1.75, thick=0.13, n=14)
    rail(m, [(-32.6, -10.6, PORCH + 0.15), (-32.6, -16.2, PORCH + 0.15), (-5, -16.2, PORCH + 0.15)], every=7.2)
    rail(m, [(5, -16.2, PORCH + 0.15), (32.6, -16.2, PORCH + 0.15), (32.6, -10.6, PORCH + 0.15)], every=7.2)
    for s in (-1, 1):
        for x in (17.7, 24.7, 31.6):
            opening(m, (s * x, -10.05, FLOOR + 3.2), 1.7, 7.4, 0, bars=2, cross=3)
        for x in (17.7, 24.7, 31.6):
            opening(m, (s * x, 20.05, FLOOR + 3.2), 1.7, 7.4, 180, bars=2, cross=3)
        for x in (4.4, 11.4, 18.4, 25.0):
            opening(m, (s * x, -10.05, PORCH + 0.6), 1.35, 2.9, 0, bars=2, cross=1, sill=False)
        pennant(m, (s * 11.8, -10.1, FLOOR + 17.0), 2.7, 9.5)
    foot(m, [(x, y, FLOOR) for x, y, _ in ((-7.1, 20, 0), (-36, 20, 0), (-36, -10, 0), (-7.1, -10, 0))], 1.8, 0.5, False)
    foot(m, [(x, y, FLOOR) for x, y, _ in ((7.1, -10, 0), (36, -10, 0), (36, 20, 0), (7.1, 20, 0))], 1.8, 0.5, False)
    crownline(m, ring_of(-36, 36, -10, 20, ROOF - 0.4), 1.6)
    crownline(m, [(36, -10, PORCH - 0.8), (36, 20, PORCH - 0.8), (-36, 20, PORCH - 0.8), (-36, -10, PORCH - 0.8)], 1.1, False)
    for x in (4.4, 11.4, 18.4, 25.0):
        for s in (-1, 1):
            opening(m, (s * x, 20.05, PORCH + 1.6), 1.35, 2.2, 180, n=6, bars=2, cross=1, sill=False)
    wall(m, STONE, -36, 36, -10, 20, ROOF + 1.1, ROOF + 1.2, "dlrfb")
    # an attic, the drum with its windows, the great dome, a lantern on top
    base = ROOF + 1.2
    oct_ = ngon(17.6, 8, base, at=(0, CY))
    strip(m, STONE, oct_, [(0, 0), (0, 2.2)], True)
    strip(m, TRIM, [(x, y, base + 2.2) for x, y, _ in oct_], [(0.4, 0), (0.4, 0.5), (-2.6, 0.5)], True)
    z = base + 2.6
    m.lathe(IVORY, [(15.2, 0), (15.2, 8.2)], (0, CY, z), 32, smooth=60)
    for i in range(16):
        a = i * 22.5
        f = around(a + 11.25, 15.15, z)
        f = Matrix.Translation((0, CY, 0)) @ f
        cube(m, TRIM, f @ Matrix.Translation((0, -0.4, 3.9)), (1.25, 1.0, 7.8), skip="tdb")
        cube(m, BRASS, f @ Matrix.Translation((0, -0.45, 7.0)), (1.5, 1.2, 0.35), skip="tdb", ao=False)
        p = polar(15.1, a)
        opening(m, (p.x, CY + p.y, z + 1.2), 1.35, 3.6, a + 90, n=6, bars=2, cross=1, sill=False)
    m.lathe(TRIM, [(15.2, 7.8), (16.1, 8.1), (16.5, 8.7), (17.0, 8.9), (17.0, 9.6), (15.6, 9.8)], (0, CY, z), 32, smooth=25)
    m.lathe(BRASS, [(16.2, 7.5), (16.4, 7.5), (16.4, 7.8), (16.1, 7.8)], (0, CY, z), 32, smooth=25, ao=False)
    d = z + 9.6
    dome_lite(m, (0, CY, d), 15.6, 16.4, 16, 7, 32, finial=0, rib=0.95)
    kiosk(m, (0, CY, d + 17.0), 3.1, 5.0, 6, 0.3, sides=4, rise=1.0, finial=1.2, base=0.6)
    for lean, to, r in ((20, 60, 6.2), (20, 240, 5.0)):
        orbit(m, (0, CY, d + 24.5), r, 0.55, 0.7, lean, to, 24, stone=IVORY)
    for i in range(8):  # eight little finials at the corners of the attic
        x, y, _ = oct_[i]
        m.lathe(TRIM, [(0.9, 0), (0.9, 0.5), (0.45, 0.9), (0.75, 1.7), (0.5, 2.4), (0, 3.6)], (x * 0.97, CY + (y - CY) * 0.97, base + 2.6), 5, smooth=50)
    # the wings: an arcade of windows, a garden on the roof with a little temple
    for s in (-1, 1):
        a, b = sorted((s * 35.9, s * 53.6))
        wall(m, IVORY, a, b, -8, 18, FLOOR + 1.5, WING - 1.2, "td" + ("l" if s > 0 else "r"), 6)
        path = [(a, 18), (a, -8), (b, -8), (b, 18)]
        ways = [path[1:] + [path[0]]] if s > 0 else [path[2:] + path[:2]]
        w = [(x, y, 0) for x, y in ([(a, -8), (b, -8), (b, 18), (a, 18)] if s > 0 else [(b, 18), (a, 18), (a, -8), (b, -8)])]
        foot(m, [(x, y, FLOOR) for x, y, _ in w], 1.6, 0.45, False)
        crownline(m, [(x, y, WING - 1.2) for x, y, _ in w], 1.25, False)
        wall(m, "MarblePaving", a, b, -8, 18, WING - 0.1, WING, "dlrfb")
        rail(m, [(x, y, WING) for x, y in ([(a + 1.4, -7.4), (b - 0.6, -7.4), (b - 0.6, 17.4), (a + 0.8, 17.4)] if s > 0 else [(b - 0.8, 17.4), (a + 0.6, 17.4), (a + 0.6, -7.4), (b - 1.4, -7.4)])], every=8.5)
        for x in (41.2, 46.2):
            opening(m, (s * x, -8.05, FLOOR + 2.6), 1.6, 6.0, 0, bars=2, cross=2)
        for x in (40.2, 44.8, 49.4):
            opening(m, (s * x, 18.05, FLOOR + 2.6), 1.6, 6.0, 180, bars=2, cross=2)
        for y in (3.0, 8.4, 13.8):
            opening(m, (s * 53.65, y, FLOOR + 2.6), 1.6, 6.0, 90 * s, bars=2, cross=2)
        kiosk(m, (s * 45.5, 9.5, WING), 4.0, 7.2, 6, 0.42, sides=5, finial=1.5, rise=0.9)
        for x, y, i in ((41, -5.4, 1), (46.6, -5.4, 2), (50.9, 2.0, 3)):
            m.box(TRIM, (s * x, y, WING + 0.6), (3.6, 1.9, 1.2), skip="d")
            bloom(m, (s * x, y, WING + 1.1), (1.9, 1.1, 1.5), 9, 7, 1.0, 0.85, HYDRANGEA if i % 2 else BLUES, seed=i * 3)
        wisteria(m, (s * 45 - 5, -9.3, WING), (s * 45 + 4, -9.3, WING), 5.5, 1.5, 1.4, seed=6, green=0.55)
        wisteria(m, (s * 38 - 3, -9.5 - 8.2, FLOOR), (s * 38 + 9, -17.9, FLOOR), 3.2, 1.6, 1.4, seed=8, green=0.7)
        cypress(m, (s * 41.8, -14, FLOOR), 13, 1.5, seed=3, count=34)
        cypress(m, (s * 47.6, -14, FLOOR), 10.5, 1.35, seed=5, count=30)
        for x in (38.4, 44.7):
            m.box(TRIM, (s * x, -14.6, FLOOR + 0.6), (3.6, 2.4, 1.2), skip="d")
            bloom(m, (s * x, -14.6, FLOOR + 1.1), (1.9, 1.3, 1.5), 9, 7, 1.0, 0.85, HYDRANGEA, seed=9)
        for x, y, r, up, tip in SPIRES:
            z0 = ROOF + 1.1 if x < 30 else FLOOR
            needle(m, (s * x, y, z0), r, up, tip, 8 if x < 40 else 6, bands=(z0 + 6,) if x < 30 else (WING + 1.8,), slits=((up - 11, 0.62),) if x < 40 else ())
            fins(m, (s * x, y, 0), r, max(WING if x > 30 else ROOF, up - 24) + 2, tip + 1.5, 4, 45 if x > 50 else 0, 1.95, n=10)
    # the ribbon: a ring of ivory and light that hangs around the dome, threaded on the two spires of the front
    orbit(m, RIBBON[0], RIBBON[1], 2.2, 3.4, RIBBON[2], RIBBON[3], 56, stone=IVORY)
    band(m, RIBBON[1] - 1.12, [("GlowTeal", [(-0.02, 0.22), (-0.02, -0.22)])], circle(56), matrix=tilt(*(RIBBON[0], RIBBON[2], RIBBON[3])), ao=False)
    for s in (-1, 1):  # the collars that hold it
        p = ribbon_at(s * 36.9, -9.6)
        m.lathe(BRASS, [(1.5, -1.4), (2.5, -1.0), (2.5, 1.0), (1.5, 1.4)], p, 10, smooth=40, ao=False)
        solid(m, p, (4.6, 4.6, 3.4))
    for a in (62, 205, 300):  # three small moons ride on it
        q = tilt(RIBBON[0], RIBBON[2], RIBBON[3]) @ polar(RIBBON[1], a)
        m.ball(BRASS, q, 2.1, 12, 8, ao=False)
        m.lathe("GlowTeal", [(2.35, -0.3), (2.35, 0.3)], tuple(q), 14, smooth=40, ao=False)
    # the star window: a pointed gable before the drum, with a round window of turquoise light
    for s in (-1, 1):
        slab(m, IVORY, *sorted((s * 6.6, s * 9.4)), -13.9, -9.9, PORCH + 0.15, 42, skip="db")
        slab(m, TRIM, *sorted((s * 6.2, s * 9.9)), -14.4, -9.9, 41.6, 43.0, skip="b")
        needle(m, (s * 8.0, -12.0, 43.0), 1.25, 47.5, 58 if s else 0, 6, gallery=False)
    gable = [(-8.2, 0), (8.2, 0), (8.2, 10.5), (6.4, 16.2), (3.3, 21.5), (0, 27.5), (-3.3, 21.5), (-6.4, 16.2), (-8.2, 10.5)]
    hole = [(math.cos(math.radians(a)) * 5.6, 9.6 + math.sin(math.radians(a)) * 5.6) for a in range(-90, 270, 15)]
    face = lambda y: [(x, y, 30.6 + z) for x, z in gable]
    ring = lambda y, k=1.0: [(x * k, y, 30.6 + 9.6 + (z - 9.6) * k) for x, z in hole]
    near_ = lambda i: min(range(len(gable)), key=lambda j: (gable[j][0] - hole[i][0] * 1.9) ** 2 + (gable[j][1] - 9.6 - (hole[i][1] - 9.6) * 1.9) ** 2)
    v, f, g, h = face(-13.2) + ring(-13.2), [], len(gable), len(hole)
    for i in range(h):
        a, b = near_(i), near_((i + 1) % h)
        f.append((g + (i + 1) % h, g + i, a) if True else ())
        k = a
        while k != b:
            f.append((g + (i + 1) % h, k, (k + 1) % g))
            k = (k + 1) % g
    m.mesh(IVORY, v, [t[::-1] for t in f])
    m.mesh(STONE, ring(-13.2) + ring(-11.6), [(i, (i + 1) % h, h + (i + 1) % h, h + i) for i in range(h)], smooth=40)
    m.mesh("GlowTeal", ring(-11.6), [tuple(range(h))[::-1]], ao=False)
    edge = [(x, -13.2, 30.6 + z) for x, z in gable[2:]]
    m.mesh(TRIM, [(x * k, y, 30.6 + 10.5 + (z - 41.1) * k) for (x, _, z) in edge for k, y in ((1.0, -13.9), (1.13, -13.9), (1.13, -9.9), (1.0, -9.9))], [t for i in range(len(edge) - 1) for t in ((i * 4, i * 4 + 4, i * 4 + 5, i * 4 + 1), (i * 4 + 1, i * 4 + 5, i * 4 + 6, i * 4 + 2))][::1], smooth=20)
    m.lathe(BRASS, [(5.5, 0.55), (5.9, 0.75), (6.3, 0.6), (6.4, 0.1)], (0, -13.2, 40.2), 28, axis=(0, -1, 0), smooth=40, ao=False)
    star = [(math.cos(math.radians(90 + i * 22.5)) * (5.5 if i % 4 == 0 else 3.6 if i % 2 == 0 else 1.25), math.sin(math.radians(90 + i * 22.5)) * (5.5 if i % 4 == 0 else 3.6 if i % 2 == 0 else 1.25)) for i in range(16)]
    m.mesh(BRASS, [(x, -12.5, 40.2 + z) for x, z in star] + [(0, -13.4, 40.2)], [(i, (i + 1) % 16, 16) for i in range(16)], ao=False)
    solid(m, (0, -11.9, 42.0), (17.6, 4.0, 23.6))
    # what holds a player, a hook and the camera
    solid(m, (0, 1.3, FLOOR / 2), (110.8, 37.4, FLOOR))
    for s in (-1, 1):
        solid(m, (s * 31.7, 22.2, FLOOR / 2), (47.4, 4.4, FLOOR))
        solid(m, (s * 24.3, -21.2, (FLOOR + 0.7) / 2), (2.6, 7.8, FLOOR + 0.7))
        solid(m, (s * 21.5, 5, (FLOOR + ROOF + 1.2) / 2), (29, 30, ROOF + 1.2 - FLOOR))
        solid(m, (s * 44.8, 5, (FLOOR + WING) / 2), (17.7, 26, WING - FLOOR))
        for x in (9.6, 17.7, 24.7, 31.6):
            solid(m, (s * x, -15.2, (FLOOR + PORCH - 3.6) / 2), (2.6, 2.6, PORCH - 3.6 - FLOOR))
        for x, y, r, up, tip in SPIRES:
            solid(m, (s * x, y, ((ROOF if x < 30 else 0) + up) / 2), (r * 2, r * 2, up - (ROOF if x < 30 else 0)))
        solid(m, (s * 53.0, 5.5, WING + 1.7), (1.1, 24.8, 3.4))
        solid(m, (s * 45.5, 9.5, WING + 7.6), (9.4, 9.4, 2.0))
    solid(m, (0, 5, (FLOOR + 16 + ROOF + 1.2) / 2), (14, 30, ROOF + 1.2 - FLOOR - 16))
    solid(m, (0, -13.45, (PORCH - 3.6 + PORCH + 0.15) / 2), (66.8, 6.9, 3.75))
    for i in range(4):
        solid(m, (0, -21.2 + i * 0.95, 0.5 + i), (46, 7.6 - i * 1.9, 1.0)) if i < 3 else None
        solid(m, (0, 22.5 - i * 0.62, 0.5 + i), (16, 5.0 - i * 1.24, 1.0)) if i < 3 else None
    solid(m, (0, CY, ROOF + 7.0), (24, 32, 11.6))
    solid(m, (0, CY, ROOF + 7.0), (32, 24, 11.6))
    solid(m, (0, CY, ROOF + 19), (21, 21, 13))
    m.fold()
    m.save(ao=0.6, reach=13, preview=[((-70, -120, 26), (0, 0, 33), 28), ((-13, -48, 8.8), (4, 0, 19), 24), ((62, 92, 50), (0, 5, 28), 28)])

    def simple(f):
        slab(f, STONE, -55.4, 55.4, -17.4, 24.8, 0, FLOOR, skip="d")
        f.mesh(TRIM, [(-23, -25, 0), (23, -25, 0), (23, -17.4, FLOOR), (-23, -17.4, FLOOR)], [(0, 1, 2, 3)])
        for s in (-1, 1):
            a, b = sorted((s * 7, s * 36))
            slab(f, IVORY, a, b, -10, 20, FLOOR, ROOF, skip="td")
            for x in (9.6, 17.7, 24.7, 31.6):
                f.box(STONE, (s * x, -15.2, (FLOOR + PORCH) / 2), (2.0, 2.0, PORCH - FLOOR), skip="tdb")
            a, b = sorted((s * 36, s * 53.6))
            slab(f, IVORY, a, b, -8, 18, FLOOR, WING, skip="td" + ("l" if s > 0 else "r"))
            slab(f, TRIM, a - 0.5, b + 0.5, -9, 19, WING - 1.2, WING + 0.2, skip="d")
            f.lathe("RoofTeal", [(4.4, 8), (3.6, 10), (1.8, 11.6), (0, 13)], (s * 45.5, 9.5, WING), 7, smooth=60)
            f.lathe(TRIM, [(4.0, 0), (4.0, 7), (4.8, 7.4), (4.4, 8)], (s * 45.5, 9.5, WING), 7)
            for x in (41.2, 46.2):
                f.tint(slab(f, "Paint", s * x - 1.6, s * x + 1.6, -8.1, -8.05, FLOOR + 2.6, FLOOR + 9.8, skip="lrtdb"), lambda p: "#4a8f98")
            for x in (17.7, 24.7, 31.6):
                f.tint(slab(f, "Paint", s * x - 1.7, s * x + 1.7, -10.1, -10.05, FLOOR + 3.2, FLOOR + 12.3, skip="lrtdb"), lambda p: "#4a8f98")
            for x, y, r, up, tip in SPIRES:
                z0 = ROOF if x < 30 else FLOOR
                f.lathe(IVORY, [(r, 0), (r * 0.9, up - z0 - 2), (r * 1.2, up - z0), (r * 0.75, up - z0 + 0.8), (r * 0.7, up - z0 + (tip - up) * 0.16), (r * 0.12, up - z0 + (tip - up) * 0.82)], (s * x, y, z0), 6, smooth=20)
                f.lathe(BRASS, [(r * 0.16, 0), (0, (tip - up) * 0.19)], (s * x, y, up + (tip - up) * 0.81), 4, smooth=40)
                fins(f, (s * x, y, 0), r, max(WING if x > 30 else ROOF, up - 24) + 2, tip + 1.5, 4, 45 if x > 50 else 0, 1.95, 1.1, False, 5)
        band(f, RIBBON[1], [(BRASS, [(1.1, -1.7), (1.1, 1.7)]), (IVORY, [(1.1, 1.7), (-1.1, 1.7), (-1.1, -1.7), (1.1, -1.7)])], circle(24), matrix=tilt(RIBBON[0], RIBBON[2], RIBBON[3]))
        f.mesh(IVORY, [(x, y, z) for y in (-13.4, -9.9) for x, z in ((-9.2, 24), (9.2, 24), (9.2, 41.5), (0, 59), (-9.2, 41.5))], [(0, 1, 2, 3, 4), (1, 6, 7, 2), (2, 7, 8, 3), (3, 8, 9, 4), (4, 9, 5, 0)])
        f.lathe("GlowTeal", [(5.4, 0.1), (0, 0.1)], (0, -13.4, 40.2), 10, axis=(0, -1, 0), ao=False)
        for y, flip in ((-10, 0), (20, 1)):
            q = [(-7, 20.1), (7, 20.1), (7, ROOF), (-7, ROOF)]
            f.mesh(IVORY, [(x, y, z_) for x, z_ in q], [(0, 1, 2, 3)[::-1 if flip else 1]])
        slab(f, IVORY, -7, 7, -10, 20, 19.9, 20, skip="tlrfb")
        slab(f, TRIM, -33.6, 33.6, -17.2, -10, PORCH - 3.6, PORCH + 0.2, skip="b")
        slab(f, TRIM, -37.4, 37.4, -11.4, 21.4, ROOF - 0.4, ROOF + 1.2, skip="d")
        f.lathe(IVORY, [(17.6, 1), (17.6, 3), (15.2, 3.4), (15.2, 11.4), (17.0, 12.4), (15.6, 13.4)], (0, CY, ROOF), 16, smooth=25)
        f.lathe("RoofTeal", [(15.6, 13.4), (14.4, 19.5), (11.0, 25), (6.0, 28.6), (3.2, 29.6)], (0, CY, ROOF), 16, smooth=70)
        f.lathe(TRIM, [(3.2, 29.6), (2.9, 34.4), (3.7, 35)], (0, CY, ROOF), 8)
        f.lathe("RoofTeal", [(3.7, 35), (2.2, 37.4), (0.5, 38.4)], (0, CY, ROOF), 8, smooth=60)
        f.lathe(BRASS, [(0.5, 38.4), (0, 42.5)], (0, CY, ROOF), 4, smooth=60)
    far("WhitePalace", simple, reach=13, preview=[((-70, -120, 26), (0, 0, 33), 28)])


if __name__ == "__main__":
    main({"WhitePalace": palace})
