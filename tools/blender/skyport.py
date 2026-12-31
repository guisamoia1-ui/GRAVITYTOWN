"""skyport: the north-east tip (boards 03-KIT F and G, 02-VIEWS REVERSE, 04-LANDMARKS DEPARTURE): the round landing deck, the orbital
ring gate, the white and gold airship, the hangar, the station and the wind vane. `blend.sh skyport [SkyShip ...] [PortSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

HULL, SHADE, DEEPTEAL = "#efe6d3", "#d8cdb8", "#1c5f68"


# --- the airship: nose to +x, the origin in the middle of its keel -----------------------------------------------------------------

def hull_at(t):
    """Half width, keel, chine, sheer of the hull; t from 0 (stern) to 1 (bow)."""
    w = 6.4 * min(1, (t + 0.06) / 0.3) ** 0.55 * (1 - max(0, (t - 0.5) / 0.5) ** 2.3) ** 0.75
    keel = 3.4 * max(0, (0.16 - t) / 0.16) ** 1.6 + 7.5 * max(0, (t - 0.66) / 0.34) ** 2.1
    sheer = 8.2 + 2.0 * max(0, (0.3 - t) / 0.3) ** 1.6 + 3.2 * max(0, (t - 0.6) / 0.4) ** 1.8
    return max(0.05, w), keel, sheer


def ship():
    m = Model("SkyShip")
    x0, x1, n = -27.0, 29.0, 24
    rows = []
    for i in range(n + 1):
        t = i / n
        w, k, s = hull_at(t)
        h = s - k
        x = x0 + (x1 - x0) * t
        half = [(0.0, k), (w * 0.46, k + h * 0.04), (w * 0.84, k + h * 0.25), (w, k + h * 0.56), (w * 1.04, k + h * 0.66), (w * 0.99, s - 0.35), (w * 1.05, s), (w * 0.9, s + 0.2)]
        rows.append([(x, y, z) for y, z in half[::-1]] + [(x, -y, z) for y, z in half[1:]])

    def look(i, j):
        j = min(j, 13 - j)  # from the gunwale to the keel
        if j in (0, 1):
            return BRASS
        if j == 2:
            return DEEPTEAL if 3 <= i <= 19 else HULL
        if j == 3:
            return BRASS
        if j == 4:
            return HULL
        return SHADE if j == 5 else BRASS if i > 19 else "#b9ab93"
    skin(m, rows, look, smooth=58, flip=True)
    # deck and stern plate
    deck = [[(x0 + (x1 - x0) * i / n, s * hull_at(i / n)[0] * 0.9, hull_at(i / n)[2] - 0.5) for s in (1, 0, -1)] for i in range(n + 1)]
    skin(m, deck, lambda i, j: "WoodLight", flip=True)
    a = rows[0]
    m.mesh("Paint", a, [tuple(range(len(a)))[::-1]], colour=HULL)
    for s in (-1, 1):  # two jets in the stern, a lamp under the bow
        m.lathe(BRASS, [(1.15, 0.0), (1.5, 0.3), (1.35, 1.4), (1.05, 1.5), (0.9, 0.6)], (x0 + 0.2, s * 1.9, 6.6), 12, axis=(-1, 0, 0), ao=False)
        m.lathe("GlowTeal", [(0.95, 0.7), (0, 0.9)], (x0 + 0.2, s * 1.9, 6.6), 12, axis=(-1, 0, 0), ao=False)
    # ribs of brass around the hull
    for i in (4, 8, 12, 16, 20):
        row = [Vector(p) for p in rows[i][2:-2]]
        c = Vector((row[0].x, 0, (row[0].z + row[7 - 2].z) / 2))
        v, f = [], []
        for q, p in enumerate(row):
            o = (p - c).normalized() * 0.28
            v += [p + Vector((-0.3, 0, 0)), p + o + Vector((-0.3, 0, 0)), p + o + Vector((0.3, 0, 0)), p + Vector((0.3, 0, 0))]
            if q:
                f += [((q - 1) * 4 + e, (q - 1) * 4 + e + 1, q * 4 + e + 1, q * 4 + e) for e in range(3)]
        m.mesh(BRASS, v, f, smooth=30, ao=False)
    # portholes in the teal belt
    for s in (-1, 1):
        for i in range(5):
            t = 0.24 + i * 0.105
            w, k, z = hull_at(t)
            p = (x0 + (x1 - x0) * t, s * (w * 1.02 + 0.02), k + (z - k) * 0.82)
            m.lathe(BRASS, [(0.78, 0), (0.78, 0.16), (0.55, 0.2)], p, 10, axis=(0, s, 0), ao=False)
            m.lathe("LampLit", [(0.56, 0.12), (0, 0.12)], p, 10, axis=(0, s, 0), ao=False)
    # the glazed cabin: a long bubble of teal glass between ribs of brass, an ivory roof line
    cab = []
    for i in range(9):
        t = i / 8
        x = -13 + 27 * t
        w = 4.1 * math.sin(math.pi * min(1, 0.16 + t * 0.92)) ** 0.5
        h = 7.6 * math.sin(math.pi * min(1, 0.2 + t * 0.86)) ** 0.7
        z = hull_at((x - x0) / (x1 - x0))[2] - 0.5
        cab.append([(x, y * w, z + q * h) for y, q in ((1.0, 0), (1.03, 0.28), (0.95, 0.62), (0.62, 0.9), (0.22, 1.0), (-0.22, 1.0), (-0.62, 0.9), (-0.95, 0.62), (-1.03, 0.28), (-1.0, 0))])
    glass = lambda i, j: HULL if j in (0, 8, 4) else "#6fc0c8" if j in (3, 5) else "#3f9099" if j in (2, 6) else "#2f7680"
    skin(m, cab, glass, smooth=50, flip=True)
    for p, flip in ((cab[0], False), (cab[-1], True)):
        m.mesh("Paint", p, [tuple(range(10)) if flip else tuple(range(10))[::-1]], colour="#3f9099")
    for i in range(0, 9):
        for q in range(9):
            rod(m, Vector(cab[i][q]) * 1.0, cab[i][q + 1], 0.13, 3)
    for j in (1, 3, 6, 8):
        for i in range(8):
            rod(m, cab[i][j], cab[i + 1][j], 0.13, 3)
    # the balloon: long, white, with bands of teal and seams of brass
    cz, long_, r = 31.5, 39.0, 11.0
    seg, ring_ = 28, 20
    shape = []
    for i in range(ring_ + 1):
        t = -1 + 2 * i / ring_
        x = long_ * math.sin(t * math.pi / 2)
        q = r * max(0.0, math.cos(t * math.pi / 2)) ** (0.72 if t > 0 else 0.86)
        shape.append((x, q))
    rows = [[(x, math.cos(TAU * j / seg) * q, cz + math.sin(TAU * j / seg) * q) for j in range(seg)] for x, q in shape]
    skin(m, rows, lambda i, j: BRASS if i in (0, ring_ - 1) else DEEPTEAL if i in (4, 15) else TEAL_LIGHT if i in (5, 14) and j % 2 == 0 else HULL if j % 4 < 2 else "#efe7d6", closed=True, smooth=80, flip=True)
    for i, wide in ((4, 0.5), (5, 0.5), (15, 0.5), (16, 0.5)):
        x, q = shape[i]
        m.lathe(BRASS, [(q - 0.05, -wide), (q + 0.3, -wide * 0.6), (q + 0.3, wide * 0.6), (q - 0.05, wide)], (x, 0, cz), seg, axis=(1, 0, 0), ao=False)
    for j in (0, 7, 14, 21):
        a = TAU * j / seg
        out = Vector((0, math.cos(a), math.sin(a)))
        pts = [Vector((x, 0, cz)) + out * (q + 0.02) for x, q in shape[1:-1]]
        m.sweep(BRASS, pts, [(-0.28, 0), (0.28, 0), (0.28, 0.26), (-0.28, 0.26)], up=out, caps=False, ao=False)
    m.lathe(BRASS, [(1.6, 0), (1.1, 1.4), (0.35, 2.2), (0, 4.8)], (long_ - 1.0, 0, cz), 10, axis=(1, 0, 0), smooth=50, ao=False)
    for s in (-1, 1):  # the sign of the city on both flanks
        sign(m, (0, 0, 0), 5.0, thick=0.34, n=22, matrix=Matrix.Translation((1.5, s * (r - 0.05), cz + 0.4)) @ Matrix.Rotation(math.pi if s > 0 else 0, 4, "Z"))
    # fins: teal sails between edges of brass
    for a in (90, 0, 180, 270):
        out = Vector((0, math.cos(math.radians(a)), math.sin(math.radians(a))))
        side = Vector((1, 0, 0)).cross(out) * 0.32
        c = Vector((0, 0, cz))
        p = [c + Vector((-22, 0, 0)) + out * 7.6, c + Vector((-32.5, 0, 0)) + out * 3.4, c + Vector((-41, 0, 0)) + out * 9.5, c + Vector((-38.5, 0, 0)) + out * 16.0, c + Vector((-32, 0, 0)) + out * 14.6]
        for s in (1, -1):
            o = m.mesh("Paint", [q + side * s * 0.8 for q in p], [(0, 1, 2, 3, 4)[::-s]], colour=DEEPTEAL)
        for q in range(5):
            if q:
                m.cylinder(BRASS, p[q], p[(q + 1) % 5], 0.42, sides=5, caps=False, ao=False)
        for q in (0.35, 0.68):
            m.cylinder(BRASS, p[0].lerp(p[1], q), p[4].lerp(p[2 if q > 0.5 else 3], 0.35 + q * 0.4), 0.26, sides=4, caps=False, ao=False)
    # struts from the gunwale to the belly
    for x, dx in ((-17, -5), (-6, -2), (6, 2), (17, 6)):
        w, k, z = hull_at((x - x0) / (x1 - x0))
        t = (x + dx) / long_
        for s in (-1, 1):
            q = r * math.cos(math.asin(t)) ** 0.8 * 0.72
            pts = [Vector((x, s * w * 1.02, z)), Vector((x + dx * 0.35, s * (w + 1.6), z + 6.0)), Vector((x + dx, s * q, cz - q * 0.94))]
            for a, b in zip(pts, pts[1:]):
                m.cylinder(BRASS, a, b, 0.3, sides=5, caps=False, ao=False)
            m.ball(BRASS, tuple(pts[1]), 0.5, 6, 4, ao=False)
    # two propeller rings on outriggers
    for s in (-1, 1):
        c = Vector((-19.5, s * 12.6, 9.0))
        w = hull_at((c.x - x0) / (x1 - x0))[0]
        m.sweep("Paint", [Vector((-19.5, s * w * 0.9, 7.6)), Vector((-19.5, s * 8.2, 8.3)), Vector((-19.5, s * 9.0, 8.9))], [(-1.3, -0.35), (1.3, -0.35), (1.3, 0.35), (-1.3, 0.35)], colour=HULL)
        band(m, 4.6, [("Paint", [(0.45, -1.1), (0.45, 1.1)]), (BRASS, [(0.45, 1.1), (0.2, 1.5), (-0.3, 1.5), (-0.35, 1.1)]), ("Paint", [(-0.35, 1.1), (-0.35, -1.1)]), (BRASS, [(-0.35, -1.1), (-0.3, -1.5), (0.2, -1.5), (0.45, -1.1)])], circle(22), matrix=Matrix.Translation(c) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
        for o in m.objects[-4::2]:
            o["gt_hex"] = HULL
        m.lathe(BRASS, [(0.0, -1.6), (0.8, -1.2), (0.95, 0), (0.6, 1.2), (0, 2.2)], tuple(c), 10, axis=(1, 0, 0), smooth=60, ao=False)
        for i in range(4):
            q = Matrix.Translation(c) @ Matrix.Rotation(math.radians(i * 90 + 25), 4, "X")
            v = [q @ Vector(p) for p in ((0.35, -0.3, 0.7), (-0.35, 0.3, 0.7), (-0.55, 0.75, 4.1), (0.45, -0.55, 4.1))]
            m.mesh("Paint", v, [(0, 1, 2, 3)], colour=TEAL_LIGHT, ao=False)
            m.mesh("Paint", v, [(3, 2, 1, 0)], colour=TEAL_LIGHT, ao=False)
        for i in range(3):
            q = Matrix.Translation(c) @ Matrix.Rotation(math.radians(i * 120 + 90), 4, "X")
            rod(m, q @ Vector((-0.9, 0, 0.5)), q @ Vector((-0.9, 0, 4.4)), 0.12, 4)
    # a railing around the open deck at the bow, the figure of the bow
    for s in (-1, 1):
        line = [Vector((x, s * hull_at((x - x0) / (x1 - x0))[0] * 0.95, hull_at((x - x0) / (x1 - x0))[2] + 0.2)) for x in (15, 18.5, 22, 25)]
        for a, b in zip(line, line[1:]):
            rod(m, a + Vector((0, 0, 1.9)), b + Vector((0, 0, 1.9)), 0.13, 4)
        for a in line:
            rod(m, a, a + Vector((0, 0, 1.9)), 0.12, 4)
    w, k, z = hull_at(1.0)
    m.lathe(BRASS, [(0.9, -1.0), (0.7, 0.6), (0.3, 1.4), (0.6, 2.2), (0.25, 3.0), (0, 6.5)], (x1 - 0.4, 0, (k + z) / 2 + 0.3), 8, axis=(1, 0, 0.35), smooth=50, ao=False)
    m.save(ao=0.5, reach=8, ground=None, preview=[((36, -66, 30), (0, 0, 21), 30), ((30, -30, 12), (2, 0, 12), 28), ((-60, -40, 14), (-10, 0, 22), 32)])

    def simple(f):
        rows = [[(x, math.cos(TAU * j / 10) * q, cz + math.sin(TAU * j / 10) * q) for j in range(10)] for x, q in shape[::2]]
        skin(f, rows, lambda i, j: DEEPTEAL if i in (1, 6) else BRASS if i in (0,) else HULL, closed=True, smooth=80, flip=True)
        rows = []
        for i in range(8):
            t = i / 7
            w, k, z = hull_at(t)
            rows.append([(x0 + (x1 - x0) * t, y * w, k + (z - k) * q) for y, q in ((0.6, 1.0), (1, 1), (1.03, 0.66), (0.8, 0.25), (0, 0), (-0.8, 0.25), (-1.03, 0.66), (-1, 1), (-0.6, 1.0))])
        skin(f, rows, lambda i, j: BRASS if j in (0, 7) else DEEPTEAL if j in (1, 6) else HULL, closed=True, flip=True)
        skin(f, [c[::2] + [c[-1]] for c in cab[::4]], lambda i, j: "#4a9aa3", flip=True)
        for a in (90, 0, 180, 270):
            out = Vector((0, math.cos(math.radians(a)), math.sin(math.radians(a))))
            side = Vector((1, 0, 0)).cross(out) * 0.5
            c = Vector((0, 0, cz))
            p = [c + Vector((-22, 0, 0)) + out * 7.6, c + Vector((-32.5, 0, 0)) + out * 3.4, c + Vector((-41, 0, 0)) + out * 9.5, c + Vector((-38.5, 0, 0)) + out * 16.0, c + Vector((-32, 0, 0)) + out * 14.6]
            for s in (1, -1):
                f.mesh("Paint", [q + side * s for q in p], [(0, 1, 2, 3, 4)[::-s]], colour=DEEPTEAL)
        for s in (-1, 1):
            band(f, 4.6, [("Paint", [(0.5, -1.4), (0.5, 1.4), (-0.4, 1.4), (-0.4, -1.4), (0.5, -1.4)])], circle(10), matrix=Matrix.Translation((-19.5, s * 12.6, 9)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
            f.objects[-1]["gt_hex"] = HULL
            for x, dx in ((-17, -5), (17, 6)):
                f.cylinder(BRASS, (x, s * 5.5, 8.6), (x + dx, s * 6.6, cz - 8), 0.4, sides=3, caps=False)
    far("SkyShip", simple, ground=None, preview=[((36, -66, 30), (0, 0, 21), 30)])


# --- the round deck ----------------------------------------------------------------------------------------------------------------

def deck():
    m = Model("SkyDeck")
    R, n = 36.0, 48
    turns = circle(n)
    # the floor: marble, a sea of teal with the golden orbit, the ring of light that guides the ships
    band(m, 0, [("MarblePaving", [(R - 0.2, 0), (30, 0), (24.6, 0)])], turns, ao=False)
    band(m, 0, [("Paint", [(24.0, 0.0), (18.4, 0.0)])], turns, ao=False)
    m.tint(m.objects[-1], lambda p: "#2a7f8a" if math.hypot(p.x, p.y) > 20 else "#3d9aa2")
    band(m, 0, [("MarblePaving", [(17.6, 0), (9.6, 0)])], turns, ao=False)
    band(m, 0, [("Paint", [(9.0, 0.0), (0.0, 0.0)])], circle(24), ao=False)
    m.tint(m.objects[-1], lambda p: "#2a7f8a" if math.hypot(p.x, p.y) > 5 else "#63bcc2")
    for a, b in ((24.6, 24.0), (18.4, 17.6), (9.6, 9.0), (31.6, 31.1)):
        band(m, 0, [("Paint", [(a, 0.03), (b, 0.03)])], turns, ao=False)[0]["gt_hex"] = GOLD
    band(m, 0, [("GlowTeal", [(27.6, 0.05), (27.1, 0.05)])], turns, ao=False)
    band(m, 0, [("GlowTeal", [(4.3, 0.05), (3.9, 0.05)])], circle(24), ao=False)
    for i in range(8):  # rays of light point to the middle
        q = Matrix.Rotation(math.radians(i * 45 + 22.5), 4, "Z")
        m.mesh("GlowTeal", [q @ Vector(p) for p in ((10.4, -0.5, 0.05), (12.6, 0, 0.05), (10.4, 0.5, 0.05), (11.0, 0, 0.05))], [(0, 1, 2, 3)], ao=False)
    for turn_ in (28, -62):  # the two orbits of the sign, inlaid in brass
        q = Matrix.Rotation(math.radians(turn_), 4, "Z") @ Matrix.Diagonal((1, 0.42, 1, 1))
        o = band(m, 0, [("Paint", [(17.0, 0.045), (16.2, 0.045)])], circle(40), ao=False)[0]
        o["gt_hex"] = GOLD
        o.data.transform(q)
        p = q @ Vector((16.6, 0, 0))
        m.lathe("Paint", [(1.3, 0.06), (0, 0.06)], (p.x, p.y, 0), 12, ao=False)["gt_hex"] = GOLD
    # the edge: a bold moulding with lamps
    band(m, R, [(TRIM, [(-0.9, -3.0), (-0.3, -2.8), (-0.3, -2.2)]), (BRASS, [(-0.3, -2.2), (0.1, -2.1), (0.1, -1.6), (-0.3, -1.5)]), (TRIM, [(-0.3, -1.5), (0.2, -1.2), (0.45, -0.6), (0.3, 0.0), (-0.6, 0.0)])], turns)
    for i in range(24):
        cube(m, "LampLit", around(i * 15 + 7.5, R - 0.34, -1.87) , (1.3, 0.5, 0.42) if i % 2 else (2.4, 0.5, 0.42), skip="b", ao=False)
    # below: a bowl that narrows to a stem, with sixteen ribs like a fan
    bowl = [(8.2, -26), (7.2, -24), (6.8, -18), (8.4, -13), (13.5, -8.6), (22, -5.4), (35.3, -2.9)]
    m.lathe(STONE, bowl, (0, 0, 0), 32, smooth=60)
    m.lathe(TRIM, [(0, -26), (8.6, -26), (8.6, -24.8), (7.4, -24)], (0, 0, 0), 16, smooth=30)
    ridge(m, 6.9, -18, 0.7, sides=16, out=0.4)
    line = [(7.0, -17.4), (9.2, -11.6), (14.2, -7.4), (22, -4.6), (34.6, -3.0)]
    for i in range(16):
        a = i * 22.5
        q = Matrix.Rotation(math.radians(a), 4, "Z")
        v, f = [], []
        for k, (r, z) in enumerate(line):
            deep, w = (1.9, 2.6, 2.9, 2.3, 0.4)[k], (0.5, 0.55, 0.65, 0.75, 0.8)[k]
            v += [q @ Vector(p) for p in ((r, w, z + 0.6), (r, w, z - deep), (r, -w, z - deep), (r, -w, z + 0.6))]
            if k:
                f += [((k - 1) * 4 + e, k * 4 + e, k * 4 + e + 1, (k - 1) * 4 + e + 1) for e in range(3)]
        m.mesh(TRIM, v, f, smooth=20)
        if i % 2 == 0:
            cube(m, BRASS, q @ Matrix.Translation((27.6, 0, -6.4)), (3.0, 1.9, 0.7), ao=False)
            m.lathe("LampLit", [(0, -7.7), (0.5, -7.3), (0.62, -6.75)], tuple(q @ Vector((27.6, 0, 0))), 6, ao=False)
    for i in range(6):
        a = i * 60 + 12
        f = around(a, R + 0.35)
        o = wisteria(m, (-3, 0, 0), (3, 0, 0), 7, 1.7, 1.5, seed=i, green=0.6)
        o.data.transform(f @ Matrix.Translation((0, 0, -0.1)))
    # four rails with gaps of 14 at the axes, masts with streamers at their ends
    g = math.degrees(math.asin(7.6 / 34.4))
    for i in range(4):
        a0, a1 = i * 90 + g, i * 90 + 90 - g
        rail(m, [polar(34.4, a0 + (a1 - a0) * k / 4) for k in range(5)], every=12)
        for a in (a0, a1):
            p = polar(34.4, a)
            m.lathe(BRASS, [(0.45, 3.5), (0.5, 3.9), (0.2, 4.4), (0.16, 7.6)], tuple(p), 6, smooth=50, ao=False)
            m.lathe("LampLit", [(0.3, 7.6), (0.62, 8.1), (0.62, 8.5), (0.3, 9.0)], tuple(p), 7, smooth=60, ao=False)
            m.lathe(BRASS, [(0.7, 8.9), (0.5, 9.3), (0, 10.4)], tuple(p), 7, smooth=40, ao=False)
    solid_drum(m, 35.8, -2.8, 0, boxes=8)
    solid_drum(m, 20, -9, -2.8)
    solid_drum(m, 8, -26, -9, boxes=2)
    for i in range(4):
        a0, a1 = i * 90 + g, i * 90 + 90 - g
        solid_wall(m, 34.4, 1.1, 0, 3.4, n=4, arc=(a0, a1))
    m.save(ao=0.55, reach=12, ground=None, preview=[((-38, -62, 24), (0, 0, -4), 30), ((-30, -62, -28), (0, 0, -8), 30)])

    def simple(f):
        t = circle(20)
        band(f, 0, [("MarblePaving", [(R + 0.3, 0), (24.4, 0)]), ("Paint", [(24.4, 0), (18, 0)]), ("MarblePaving", [(18, 0), (9.4, 0)])], t, ao=False)
        f.objects[-2]["gt_hex"] = "#2f8790"
        f.tint(f.lathe("Paint", [(9.4, 0), (0, 0)], (0, 0, 0), 12, ao=False), lambda p: "#3d9aa2")
        band(f, R, [(TRIM, [(-0.8, -3), (0.3, -1.2), (0.3, 0)])], t)
        f.lathe(STONE, [(8.4, -26), (7.2, -18), (10.5, -11), (22, -6), (35.2, -3)], (0, 0, 0), 16, smooth=60)
        for i in range(4):
            line_ = [polar(34.4, i * 90 + g + (90 - 2 * g) * k / 3) for k in range(4)]
            for a, b in zip(line_, line_[1:]):
                f.mesh(BRASS, [a + Vector((0, 0, 2.6)), b + Vector((0, 0, 2.6)), b + Vector((0, 0, 3.2)), a + Vector((0, 0, 3.2))], [(0, 1, 2, 3), (3, 2, 1, 0)], ao=False)
    far("SkyDeck", simple, ground=None)


# --- the ring gate -------------------------------------------------------------------------------------------------------------------

def gate():
    m = Model("RingGate")
    r, cz = 26.0, 24.0
    up = Matrix.Translation((0, 0, cz)) @ Matrix.Rotation(math.pi / 2, 4, "X")  # its axis lies along y; angle 90 is the top
    n = 60
    a0, a1 = -47.0, 227.0
    turns = [a0 + (a1 - a0) * i / n for i in range(n + 1)]
    sec = [("GlowTeal", [(0.5, 1.0), (0.5, -1.0)]), (BRASS, [(0.5, -1.0), (0.0, -1.3), (0.0, -2.0), (0.7, -2.6)]), (IVORY, [(0.7, -2.6), (2.2, -3.4), (4.4, -3.4)]), (BRASS, [(4.4, -3.4), (4.9, -3.7), (5.6, -3.6), (5.9, -2.9)]),
           (IVORY, [(5.9, -2.9), (5.9, 2.9)]), (BRASS, [(5.9, 2.9), (5.6, 3.6), (4.9, 3.7), (4.4, 3.4)]), (IVORY, [(4.4, 3.4), (2.2, 3.4), (0.7, 2.6)]), (BRASS, [(0.7, 2.6), (0.0, 2.0), (0.0, 1.3), (0.5, 1.0)])]
    band(m, r, sec, turns, matrix=up, tone=lambda a: 0.92 if int((a + 47) / 13.7) % 2 else 1.0, smooth=35)
    for i in range(44):  # teeth around the housing
        a = a0 + 12 + (a1 - a0 - 24) * i / 43
        if min(abs(a - k) for k in (0, 45, 90, 135, 180)) > 5:
            cube(m, BRASS, up @ around(a, r + 5.9), (1.6, 1.5, 3.2), skip="b", ao=False)
    for a in (0, 45, 90, 135, 180):  # clasps of stone and brass with a lens of light
        q = up @ around(a, r)
        big = a == 90
        cube(m, TRIM, q @ Matrix.Translation((0, -3.4, 0)), (5.4 if big else 4.2, 7.6, 8.8), bevel=0.5)
        cube(m, BRASS, q @ Matrix.Translation((0, -3.2, 0)), (6.0 if big else 4.8, 1.0, 9.2), ao=False)
        for s in (-1, 1):
            c = q @ Vector((0, -4.9, s * 4.35))
            ax = (0, -s, 0)
            m.lathe(BRASS, [(1.5, 0), (1.5, 0.5), (1.05, 0.7)], tuple(c), 12, axis=ax, ao=False)
            m.lathe("GlowTeal", [(1.05, 0.5), (0, 0.75)], tuple(c), 12, axis=ax, ao=False)
    # the crown: the sign of the city as a thing, over the top of the ring
    top = cz + r + 8.0
    m.lathe(TRIM, [(2.4, -1.2), (2.2, 0.2), (1.2, 1.2), (0.9, 2.2)], (0, 0, top), 12, smooth=40)
    m.ball("GlowTeal", (0, 0, top + 4.6), 1.5, 12, 8, ao=False)
    m.lathe(BRASS, [(0.9, 2.2), (1.3, 2.5), (0.6, 3.2), (0.3, 3.4)], (0, 0, top), 10, smooth=40, ao=False)
    for lean, to in ((24, 200), (68, 20)):
        orbit(m, (0, 0, top + 4.6), 3.3, 0.5, 0.7, lean, to, 24, stone=IVORY)
    # the stone base: two shoulders in steps that carry the ring, a sill between them
    for s in (-1, 1):
        for x0, x1, h, d in ((11.5, 38, 3.0, 9.0), (15.5, 35, 9.5, 7.2), (21.0, 34.2, 17.5, 5.8)):
            a, b = sorted((s * x0, s * x1))
            wall(m, STONE, a, b, -d, d, 0 if h == 3.0 else h - (7.2 if h < 10 else 8.6), h - 0.8, "td", 6)
            slab(m, TRIM, a - 0.5, b + 0.5, -d - 0.5, d + 0.5, h - 0.8, h, skip="d")
            slab(m, BRASS, a - 0.12, b + 0.12, -d - 0.12, d + 0.12, h - 1.5, h - 1.15, skip="td", ao=False)
        strip(m, TRIM, [(x, y, 0) for x, y in ([(11.5, -9), (38, -9), (38, 9), (11.5, 9)] if s > 0 else [(-38, -9), (-11.5, -9), (-11.5, 9), (-38, 9)])], [(0.9, 0), (0.9, 0.9), (0, 1.2)], True)
        for y, yaw in ((-9.05, 0), (9.05, 180)):
            lamp_box(m, stand_(s * 15.4, y, 1.55, yaw), 1.3, 1.0)
        for y, yaw in ((-7.25, 0), (7.25, 180)):
            lamp_box(m, stand_(s * 18.6, y, 5.6, yaw), 1.5, 3.2)
            pennant(m, (s * 28, y - 0.1 if yaw == 0 else y + 0.1, 9.2), 3.4, 5.6, yaw, off=0.35, bar=False)
        for y, yaw in ((-5.85, 0), (5.85, 180)):  # niches of warm light in the upper block, a pilaster at each corner
            for x in (24.8, 30.4):
                opening(m, (s * x, y, 10.4), 1.25, 2.6, yaw, bars=2, cross=1, lit=True, trim=0.4)
            for x in (21.9, 27.6, 33.3):
                m.box(TRIM, (s * x, y, 13.0), (1.3, 0.7, 7.2), skip="td")
        cypress(m, (s * 36.4, 0, 3.0), 13, 1.5, seed=4, count=34)
        for y in (-1, 1):
            m.box(TRIM, (s * 13.6, y * 6.2, 3.5), (2.6, 4.4, 1.0), skip="d")
            bloom(m, (s * 13.6, y * 6.2, 3.9), (1.4, 2.3, 1.5), 10, 7, 0.95, 0.85, BLUES + WHITES[:2] if s > 0 else HYDRANGEA, seed=6 + y)
        a, b = sorted((s * 11.5, s * 38))
        solid(m, ((a + b) / 2, 0, 1.5), (26.5, 18, 3.0))
        solid(m, (s * 25.25, 0, 6.2), (19.5, 14.4, 6.6))
        solid(m, (s * 27.6, 0, 13.5), (13.2, 11.6, 8.0))
        solid(m, (s * 29, 0, 24), (5.9, 6.8, 13))
    slab(m, "MarblePaving", -11.5, 11.5, -9, 9, 0, 0.12, skip="dlr")
    for y in (-7.6, 7.6):
        slab(m, BRASS, -11.4, 11.4, y - 0.25, y + 0.25, 0.1, 0.16, skip="dlr", ao=False)
    slab(m, "GlowTeal", -10.6, 10.6, -0.35, 0.35, 0.1, 0.17, skip="dlr", ao=False)
    m.fold()
    m.save(ao=0.5, reach=10, preview=[((-50, -86, 18), (0, 0, 28), 28), ((-13, -28, 6), (6, 0, 16), 24)])

    def simple(f):
        t = [a0 + (a1 - a0) * i / 28 for i in range(29)]
        band(f, r, [("GlowTeal", [(0.2, 1.4), (0.2, -1.4)]), (BRASS, [(0.2, -1.4), (1.2, -3.0)]), (IVORY, [(1.2, -3.0), (4.6, -3.4)]), (BRASS, [(4.6, -3.4), (6.4, -2.6)]), (IVORY, [(6.4, -2.6), (6.4, 2.6)]), (BRASS, [(6.4, 2.6), (4.6, 3.4)]), (IVORY, [(4.6, 3.4), (1.2, 3.0)]), (BRASS, [(1.2, 3.0), (0.2, 1.4)])], t, matrix=up)
        for a in (0, 90, 180):
            cube(f, TRIM, up @ around(a, r) @ Matrix.Translation((0, -3.4, 0)), (5, 7.6, 8.8))
        f.lathe(TRIM, [(2.2, 0), (0.9, 3)], (0, 0, top), 5)
        orbit(f, (0, 0, top + 4.6), 3.3, 0.7, 0.9, 24, 200, 8)
        for s in (-1, 1):
            for x0, x1, h, d in ((11.5, 38, 3.0, 9.0), (15.5, 35, 9.5, 7.2), (21.0, 34.2, 17.5, 5.8)):
                a, b = sorted((s * x0, s * x1))
                slab(f, STONE, a, b, -d, d, 0 if h == 3.0 else h - 7, h, skip="d")
    far("RingGate", simple)


# --- halls ---------------------------------------------------------------------------------------------------------------------------

def hangar():
    """62 wide, 60 deep, 36 high; open to the south, a door 12 wide in the back; free in the middle: 52 wide."""
    m = Model("Hangar")
    half, rise, ys = hall(m, 62, 60, 36, 13.5, 5, back=True, door=6, fans=(False, True), n=14, purlins=(2, 4, 6, 7, 8, 10, 12), rib=(1.6, 1.9), hub=0.42)
    for s in (-1, 1):  # the back wall: two blind windows with light on each side of the door, a banner between them
        for x in (11.6, 22.2):
            for y, yaw in ((28.8, 0), (29.8, 180)):
                opening(m, (s * x, y, 2.6), 2.1, 5.2, yaw, bars=2, cross=2, lit=True, trim=0.5)
        pennant(m, (s * 16.9, 28.7, 11.6), 3.2, 8.2, 0, off=0.3)
    for y in ys[1:-1]:  # lamps on the ribs
        for s in (-1, 1):
            a = math.radians(52)
            p = (s * (half - 1.4) * math.cos(a), y, 13.5 + (rise - 1.6) * math.sin(a))
            rod(m, p, (p[0], y, p[2] - 3.0), 0.09, 3)
            m.lathe(BRASS, [(1.0, -3.6), (0.7, -3.1), (0.1, -2.7)], p, 7, smooth=40, ao=False)
            m.lathe("LampLit", [(0, -4.6), (0.6, -4.2), (0.72, -3.6)], p, 7, smooth=60, ao=False)
    for s in (-1, 1):
        pennant(m, (s * 28.8, -30.9, 11.8), 2.9, 7.6, off=0.45)
        for i, y in enumerate((-20, -8, 4, 16)):  # crates, drums and planters along the walls
            if i % 2 == 0:
                for dx, dy, z, a in ((0, 0, 1.5, 6), (0.2, 3.3, 1.5, -10), (0.1, 1.5, 4.4, 14)):
                    m.box("WoodLight", (s * (25.4 + dx), y + dy, z), (3, 3, 2.9), a, skip="d")
                    m.box(BRASS, (s * (25.4 + dx), y + dy, z), (3.12, 3.12, 0.3), a, skip="td", ao=False)
            else:
                planter(m, (s * 25.6, y, 0), 2.6, 7, 1.9, green=False)
                for k in (-2, 0, 2):
                    bloom(m, (s * 25.6, y + k, 2.0), (1.4, 1.3, 1.5), 8, 5, 1.0, 0.85, HYDRANGEA if s > 0 else BLUES, seed=i + k + 9)
    solid(m, (-25.4, -18.4, 1.5), (3.2, 6.6, 3)), solid(m, (25.4, -18.4, 1.5), (3.2, 6.6, 3)), solid(m, (-25.4, 5.6, 1.5), (3.2, 6.6, 3)), solid(m, (25.4, 5.6, 1.5), (3.2, 6.6, 3))
    m.fold()
    m.save(ao=0.55, reach=10, preview=[((-44, -84, 20), (0, 0, 16), 28), ((-10, -36, 6), (4, 10, 13), 22)])
    far("Hangar", lambda f: hall_far(f, 62, 60, 36, 13.5, 5, back=True), preview=[((-44, -84, 20), (0, 0, 16), 28)])


def station():
    """45 wide, 100 deep, 33 high, open at both ends: 38 wide in the middle."""
    m = Model("RailStation")
    half, rise, ys = hall(m, 45, 100, 33, 12, 8, side="open", n=12, hub=0.46, rib=(1.4, 1.6))
    for y in ys[1:-1]:
        rod(m, (0, y, 12 + rise - 1.6), (0, y, 24.6), 0.1, 3)
        m.ball("LampLit", (0, y, 23.6), 0.95, 9, 6, ao=False)
        band(m, 1.6, [(BRASS, [(0.13, -0.16), (0.13, 0.16), (-0.13, 0.16), (-0.13, -0.16), (0.13, -0.16)])], circle(16), matrix=tilt((0, y, 23.6), 24, 40 + y), ao=False)
    for s in (-1, 1):
        for y0, y1 in zip(ys[::2], ys[2::2]):  # benches between beds of flowers
            c = (y0 + y1) / 2
            m.box(TRIM, (s * 17.6, c, 1.1), (2.2, 3.2, 2.2), skip="d")
            bloom(m, (s * 17.6, c, 2.2), (1.3, 1.8, 1.5), 9, 7, 1.0, 0.85, HYDRANGEA if s > 0 else BLUES, seed=int(c) + 60)
            for d in (-4.3, 4.3):
                m.box("WoodLight", (s * 17.8, c + d, 1.9), (1.9, 4.2, 0.3))
                m.box("WoodLight", (s * 18.6, c + d, 3.2), (0.25, 4.2, 1.5))
                for e in (-1.6, 1.6):
                    m.box(BRASS, (s * 17.9, c + d + e, 0.9), (1.7, 0.3, 1.8), skip="td", ao=False)
        for y, yaw in ((-50.8, 0), (50.8, 180)):
            pennant(m, (s * 20.6, y, 10.4), 2.7, 6.4, yaw, off=0.45)
    m.fold()
    m.save(ao=0.55, reach=10, preview=[((-46, -98, 20), (0, 0, 13), 28), ((-6, -50, 6), (3, 10, 13), 22)])
    far("RailStation", lambda f: hall_far(f, 45, 100, 33, 12, 8), preview=[((-46, -98, 20), (0, 0, 13), 28)])


def vane():
    """A mast of 30 with a wind wheel of four ivory sails, an orbit and a vane of brass."""
    m = Model("WindVane")
    m.lathe(TRIM, [(2.0, 0), (2.0, 0.7), (1.5, 0.9), (1.4, 2.2), (0.9, 2.7)], (0, 0, 0), 8, smooth=20)
    ridge(m, 1.42, 1.9, 0.25, sides=8, out=0.12)
    m.lathe(IVORY, [(0.62, 2.7), (0.5, 12), (0.34, 25.2)], (0, 0, 0), 8, smooth=50)
    for z in (9, 17):
        ridge(m, 0.5, z, 0.25, sides=8, out=0.12)
    m.lathe(BRASS, [(0.36, 25.2), (0.7, 25.5), (0.5, 26.0), (0.18, 26.4), (0.12, 29.2), (0.3, 29.4), (0, 30.2)], (0, 0, 0), 7, smooth=50, ao=False)
    orbit(m, (0, 0, 21.0), 2.5, 0.3, 0.42, 22, 30, 18, stone=IVORY)
    # the vane: an arrow with a swallow tail of teal
    m.cylinder(BRASS, (-4.6, 0, 27.6), (4.4, 0, 27.6), 0.15, sides=5, caps=False, ao=False)
    m.lathe(BRASS, [(0.65, 0), (0, 1.9)], (4.2, 0, 27.6), 4, axis=(1, 0, 0), ao=False)
    v = [(-2.0, 0, 27.6), (-3.2, 0, 29.4), (-6.6, 0, 29.6), (-5.4, 0, 27.6), (-6.6, 0, 25.6), (-3.2, 0, 25.8)]
    for d, flip in ((-0.05, 1), (0.05, -1)):
        m.tint(m.mesh("Paint", [(x, d, z) for x, _, z in v], [(0, 1, 2, 3)[::-flip], (0, 3, 4, 5)[::-flip]], ao=False), lambda p: TEAL if p.x > -6 else "#c9a24e")
    # the wheel of sails in front of the mast
    c = Vector((0, -1.5, 23.8))
    m.lathe(BRASS, [(0.0, -0.9), (0.55, -0.6), (0.6, 0.5), (0.3, 1.6)], tuple(c), 8, axis=(0, 1, 0), smooth=50, ao=False)
    for i in range(4):
        q = Matrix.Translation(c) @ Matrix.Rotation(math.radians(i * 90 + 20), 4, "Y")
        p = [q @ Vector(e) for e in ((0.1, 0, 0.5), (1.9, 0.5, 2.2), (1.3, 0.3, 6.6), (0.0, 0, 7.6), (-0.1, -0.1, 3.0))]
        for f, col in (((0, 1, 2, 3, 4), "#f1e8d6"), ((4, 3, 2, 1, 0), "#d9cdb6")):
            m.mesh("Paint", p, [f], colour=col, ao=False)
        for a, b in ((0, 3), (3, 2)):
            rod(m, p[a], p[b], 0.12, 3)
    solid(m, (0, 0, 1.3), (3.4, 3.4, 2.6))
    solid(m, (0, 0, 14), (1.0, 1.0, 23))
    m.save(ao=0.4, reach=5, preview=[((-14, -34, 12), (0, 0, 16), 28)])


def port_sheet():
    q = stand_
    show("PortSheet", [("SkyDeck", q(0, 0, 40, 0)), ("SkyShip", q(2, 2, 44, 25)), ("RingGate", q(-66, 40, 40, 20)), ("WindVane", q(-34, 48, 40, 0)), ("SkyDeck", q(70, 60, 58, 0)), ("SkyShip", q(130, -20, 90, 150))],
         [((-60, -120, 62), (0, 10, 56), 28)], [(-6, -20, 40), (8, -26, 40)], size=(1200, 750))


def stand_(x, y, z, yaw):
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")


if __name__ == "__main__":
    main({"SkyShip": ship, "SkyDeck": deck, "RingGate": gate, "Hangar": hangar, "RailStation": station, "WindVane": vane}, {"PortSheet": port_sheet})
