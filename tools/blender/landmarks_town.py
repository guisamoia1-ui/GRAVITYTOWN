"""landmarks_town: the smaller monuments of the city (boards 01-MASTER, 02-VIEWS, 05-LIFE): glasshouse, observatory, glass dome, rotunda,
bell tower, lighthouse, windmill and the statue. `blend.sh landmarks_town [Observatory ...] [TownSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

GLASS, FOLIAGE = "#8fc0bd", "#5c8a3c"


def stand(x, y=0.0, z=0.0, yaw=0.0):
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")


def bush(m, at, radii, seed=1, tones=HYDRANGEA, leaves=12, heads=5, leaf=1.5, head=0.9, greens=FRESH):
    """A green mass: a dark core and cards on it."""
    o = m.ball("Paint", (at[0], at[1], at[2] + radii[2] * 0.42), 1.0, 7, 4, (radii[0] * 0.78, radii[1] * 0.78, radii[2] * 0.42), ao=False)
    m.tint(o, lambda p: "#31561f" if p.z > at[2] + radii[2] * 0.4 else "#223c18")
    bloom(m, at, radii, leaves, heads, leaf, head, tones, seed, greens)


def small_tree(m, at, tall, r, seed=1, tones=LILAC, heads=4, greens=FRESH):
    x, y, z = at
    o = m.cylinder("Paint", (x, y, z), (x, y, z + tall), 0.45, 0.26, 6, False, colour="#6b4a30", ao=False)
    bush(m, (x, y, z + tall - r * 0.35), (r, r, r * 1.5), seed, tones, 18, heads, r * 0.62, r * 0.33, greens)


# --- the great glasshouse: 32 x 82, a pointed vault of ribs with a walk of 14 between two gardens ------------------------------------

def glasshouse():
    m = Model("GreatGlasshouse")
    half, rise, ys = hall(m, 32, 82, 34, 10, 7, kind="pointed", side="glass", n=10, hub=0.5, rib=(1.2, 1.4), purlins=(2, 4, 6, 8))
    top = 10 + rise
    # a lantern on the ridge in the middle, the sign of the garden
    m.box(TRIM, (0, 0, top - 0.4), (5.6, 5.6, 2.2), skip="d")
    kiosk(m, (0, 0, top + 0.7), 2.3, 3.6, 6, 0.26, sides=4, rise=1.0, finial=1.2, base=0.3)
    for s in (-1, 1):
        for i, (a, b) in enumerate(((-37.5, -3.5), (3.5, 37.5))):
            x0, x1 = sorted((s * 7.4, s * 12.9))
            slab(m, STONE, x0, x1, a, b, 0, 1.5, skip="td", ao=False)
            slab(m, TRIM, x0 - 0.2, x1 + 0.2, a - 0.2, b + 0.2, 1.5, 1.95, skip="t")
            slab(m, "Paint", x0, x1, a, b, 1.5, 1.8, skip="dlrfb", colour="#4a3a2c", ao=False)
            slab(m, BRASS, x0 - 0.06, x1 + 0.06, a - 0.06, b + 0.06, 1.08, 1.22, skip="td", ao=False)
            for k in range(3):
                y = a + (b - a) * (k + 0.5) / 3
                small_tree(m, (s * 10.6, y, 1.7), 7.2 + 1.6 * ((k + i) % 2), 3.1, seed=k + i * 3 + (9 if s > 0 else 0), tones=LILAC if (k + i) % 2 else HYDRANGEA, heads=6)
                bush(m, (s * (9.4 + 0.8 * (k % 2)), y + (5.2 if k < 2 else -5.2) * (1 if k else 0.98), 1.7), (2.1, 3.0, 2.2), k + 20, (HYDRANGEA, BLUES, WHITES)[(k + i) % 3], 11, 9, 1.35, 1.0)
            solid(m, (s * 10.15, (a + b) / 2, 0.95), (5.9, b - a + 0.4, 1.9))
        for y in ys[1:-1]:
            wisteria(m, (s * 12.6, y - 0.8, 11.8), (s * 12.6, y + 0.8, 11.8), 3.6, 0.9, 1.0, -90 * s, seed=int(y) + 50, green=0.6)
    for y in ys[1:-1]:
        rod(m, (0, y, top - 2.2), (0, y, 21), 0.09, 3)
        m.ball("LampLit", (0, y, 20.2), 0.8, 7, 4, ao=False)
        band(m, 1.4, [(BRASS, [(0.11, -0.14), (0.11, 0.14), (-0.11, 0.14), (-0.11, -0.14), (0.11, -0.14)])], circle(12), matrix=tilt((0, y, 20.2), 24, 40 + y), ao=False)
    m.fold({"CopperMetal": BRASS, "EnamelTeal": "#2f7577", "WoodDark": "#6b4a30"})
    m.save(ao=0.5, reach=9, preview=[((-42, -86, 22), (0, 0, 15), 28), ((-2, -40, 6), (1, 10, 11), 22)])

    def simple(f):
        hall_far(f, 32, 82, 34, 10, 7, "pointed", rise)
        f.lathe("RoofTeal", [(2.6, 0), (2.6, 4), (1.6, 6), (0, 8.5)], (0, 0, top), 5)
        for s in (-1, 1):
            f.box("Paint", (s * 9.8, 0, 4.0), (5, 72, 8), skip="dfb", colour=FOLIAGE)
    far("GreatGlasshouse", simple)


# --- the observatory: 38 across, 50 high ----------------------------------------------------------------------------------------------

def observatory():
    m = Model("Observatory")
    R, H, r2, z2 = 16.6, 14.6, 12.6, 25.0
    m.lathe(TRIM, [(19, 0), (19, 0.6), (18.3, 0.6), (18.3, 1.2), (R, 1.2)], (0, 0, 0), 32, smooth=20)
    m.lathe(IVORY, [(R, 1.2), (R, 5), (R, 9.5), (R, 13.2)], (0, 0, 0), 32, smooth=40)
    m.lathe(TRIM, [(R, 1.2), (R + 0.6, 1.3), (R + 0.6, 2.4), (R, 2.8)], (0, 0, 0), 32, smooth=20)
    m.lathe(TRIM, [(R, 12.7), (R + 0.3, 12.9), (R + 0.4, 13.4), (R + 1.2, 14.0), (R + 1.2, H), (r2, H)], (0, 0, 0), 32, smooth=22)
    m.lathe(BRASS, [(R, 11.9), (R + 0.22, 12.0), (R + 0.22, 12.35), (R, 12.45)], (0, 0, 0), 32, smooth=30, ao=False)
    for i in range(12):  # pilasters, and tall windows between them
        a = i * 30 + 15
        f = around(a, R)
        cube(m, TRIM, f @ Matrix.Translation((0, -0.2, 7.0)), (1.7, 1.1, 11.6), skip="tdb", ao=False)
        for z in (3.0, 11.2):
            cube(m, BRASS, f @ Matrix.Translation((0, -0.25, z)), (1.95, 1.2, 0.4), skip="b", ao=False)
        if i * 30 != 270:
            p = polar(R - 0.12, i * 30)
            opening(m, (p.x, p.y, 3.6), 1.9, 5.0, i * 30 + 90, n=6, bars=3, cross=2)
    # the portal to the south
    f = stand(0, -R - 0.6)
    cube(m, STONE, f @ Matrix.Translation((-3.4, 0, 5.2)), (2.0, 2.6, 8.0), skip="bd", ao=False)
    cube(m, STONE, f @ Matrix.Translation((3.4, 0, 5.2)), (2.0, 2.6, 8.0), skip="bd", ao=False)
    arch_strip(m, TRIM, (0, -R - 0.6, 1.2), 2.4, 5.4, [(0, -0.6), (0, 1.35), (1.0, 1.45), (1.4, 0.9)], n=10)
    cube(m, TRIM, f @ Matrix.Translation((0, 0, 10.6)), (9.6, 3.2, 0.9))
    cube(m, STONE, f @ Matrix.Translation((0, 0.2, 9.7)), (8.6, 2.5, 1.2), skip="td", ao=False)
    opening(m, (0, -R - 0.35, 1.2), 2.4, 5.4, 0, n=8, bars=2, cross=2, trim=0.2, sill=False, lit=True)
    sign(m, (0, -R - 1.1, 13.1), 1.9, n=16)
    m.lathe(STONE, [(2.6, 0), (2.6, 1.0), (0, 1.0)], (0, -R - 0.05, 13.1), 16, axis=(0, -1, 0), smooth=20)
    for s in (-1, 1):
        pennant(m, (s * 3.4, -R - 1.95, 9.0), 1.5, 5.2, off=0.2, bar=False)
        m.box(TRIM, (s * 5.8, -R - 0.2, 1.3), (2.2, 2.2, 1.6), skip="d")
        bloom(m, (s * 5.8, -R - 0.2, 2.0), (1.2, 1.2, 1.4), 7, 6, 0.8, 0.7, HYDRANGEA if s > 0 else BLUES, seed=5 + s)
    # terrace with rail, the upper drum
    rail(m, ngon(16.6, 12, H, 15), True, every=9.5)
    m.lathe(IVORY, [(r2, H), (r2, 19.5), (r2, z2 - 1.6)], (0, 0, 0), 32, smooth=40)
    m.lathe(TRIM, [(r2, z2 - 2.0), (r2 + 0.3, z2 - 1.8), (r2 + 1.3, z2 - 0.8), (r2 + 1.3, z2), (r2 - 0.4, z2)], (0, 0, 0), 32, smooth=22)
    m.lathe(TRIM, [(r2, H), (r2 + 0.5, H), (r2 + 0.5, H + 0.9), (r2, H + 1.2)], (0, 0, 0), 32, smooth=22)
    for i in range(16):
        a = i * 22.5
        f = around(a, r2)
        cube(m, TRIM, f @ Matrix.Translation((0, -0.12, 19.6)), (1.1, 0.7, 7.6), skip="tdb", ao=False)
        p = polar(r2 - 0.12, a + 11.25)
        opening(m, (p.x, p.y, H + 2.6), 1.15, 3.2, a + 101.25, n=4, bars=2, cross=1, sill=False)
    # the dome: open from its foot to the zenith, 5 wide, towards the front
    rd, w, rings, n = 12.8, 2.6, 8, 24
    rows = []
    for j in range(rings + 1):
        e = math.radians(77) * j / rings
        q, h = rd * math.cos(e), rd * math.sin(e) * 1.02
        cut = math.degrees(math.asin(min(1, w / q)))
        rows.append([polar(q, 270 + cut + (360 - 2 * cut) * i / n, z2 + 0.9 + h) for i in range(n + 1)])
    m.lathe(BRASS, [(rd - 0.2, z2), (rd + 0.45, z2 + 0.1), (rd + 0.45, z2 + 0.7), (rd, z2 + 1.0)], (0, 0, 0), 32, smooth=30, ao=False)
    skin(m, rows, lambda i, j: "RoofTeal", smooth=80)
    c = Vector((0, 0, z2 + 0.9))
    inner = [[c + (p - c) * 0.975 for p in r] for r in rows]
    skin(m, inner, lambda i, j: "#27485a", smooth=80, flip=True, ao=False)
    for i in range(0, n + 1, 2):  # ribs; the two at the opening are broad
        edge = i in (0, n)
        t = 0.55 if edge else 0.24
        line = [r[i] for r in rows]
        v, fc = [], []
        for k, p in enumerate(line):
            out = (p - c).normalized()
            side = Vector((-p.y, p.x, 0)).normalized() * t * (1 if edge else 1 - 0.5 * k / rings)
            up = out * (0.6 if edge else 0.3)
            v += [p - side - out * 0.4, p - side + up, p + side + up, p + side - out * 0.4]
            if k:
                fc += [((k - 1) * 4 + e, k * 4 + e, k * 4 + e + 1, (k - 1) * 4 + e + 1) for e in range(3)]
        m.mesh(TRIM if edge else BRASS, v, fc, smooth=40, ao=False)
    top = z2 + 0.9 + rd * 1.02 * math.sin(math.radians(77))
    m.lathe(TRIM, [(3.3, top - 0.5), (3.5, top + 0.2), (3.2, top + 0.7), (1.6, top + 1.4), (1.3, top + 2.2)], (0, 0, 0), 16, smooth=30)
    m.lathe("Paint", [(0, top - 0.4), (3.2, top - 0.4)], (0, 0, 0), 16, colour="#27485a", ao=False)
    m.lathe(BRASS, [(1.3, top + 2.2), (1.7, top + 2.5), (0.8, top + 3.2), (0.5, top + 3.8)], (0, 0, 0), 12, smooth=50, ao=False)
    m.ball("GlowTeal", (0, 0, top + 5.0), 1.1, 10, 7, ao=False)
    for lean, to, r in ((24, 60, 3.4), (30, 230, 2.6)):
        orbit(m, (0, 0, top + 5.0), r, 0.35, 0.5, lean, to, 24, stone=IVORY)
    m.lathe(BRASS, [(0.3, top + 6.0), (0.35, top + 6.6), (0.1, top + 7.0), (0, top + 9.8)], (0, 0, 0), 6, smooth=40, ao=False)
    # the telescope of brass looks out of the opening
    m.lathe("Paint", [(rd - 0.6, z2 + 0.5), (0, z2 + 0.5)], (0, 0, 0), 20, colour="#33525f", ao=False)
    d = Vector((0, -math.cos(math.radians(38)), math.sin(math.radians(38))))
    b = Vector((0, 1.2, z2 + 5.0))
    m.lathe(BRASS, [(0, -5.2), (0.7, -5.2), (0.8, -3.6), (1.35, -3.4), (1.35, 4.4), (1.65, 4.6), (1.65, 5.6), (1.45, 5.8), (1.45, 11.0), (1.9, 11.3), (1.9, 14.0), (1.65, 14.2), (1.6, 13.0)], tuple(b), 14, axis=tuple(d), smooth=35, ao=False)
    m.lathe("GlowTeal", [(1.65, 13.2), (0, 13.6)], tuple(b), 14, axis=tuple(d), ao=False)
    for s in (-1, 1):
        m.cylinder("Paint", (s * 2.1, 1.2, z2 + 0.5), (s * 1.5, 1.2, z2 + 5.6), 0.7, 0.45, 6, True, colour="#d8cdb8")
    m.fold()
    solid_drum(m, R + 0.6, 0, H)
    solid_drum(m, r2 + 0.3, H, z2)
    solid_drum(m, 9.8, z2, z2 + 9)
    solid_drum(m, 4.5, z2 + 9, top + 1, boxes=2)
    solid(m, (0, -R - 1.0, 5.5), (9, 3, 11))
    m.save(ao=0.5, reach=9, preview=[((-34, -72, 24), (0, 0, 23), 28), ((-10, -38, 34), (0, -4, 30), 30)])

    def simple(f):
        f.lathe(TRIM, [(19, 0), (18.4, 1.2), (R, 1.2)], (0, 0, 0), 16, smooth=20)
        f.lathe(IVORY, [(R, 1.2), (R, 12.8), (R + 1.2, 14), (R + 1.2, H), (r2, H), (r2, z2 - 1.6), (r2 + 1.3, z2 - 0.8), (r2 + 1.3, z2), (rd, z2)], (0, 0, 0), 16, smooth=20)
        for i in range(12):
            q = around(i * 30, R + 0.1)
            cube(f, "Paint", q @ Matrix.Translation((0, 0, 7.4)), (3.6, 0.3, 7.4), skip="btd")
            f.objects[-1]["gt_hex"] = "#3f8c95"
            cube(f, "Paint", around(i * 30 + 15, r2 + 0.1) @ Matrix.Translation((0, 0, 19.5)), (2.1, 0.3, 4.4), skip="btd")
            f.objects[-1]["gt_hex"] = "#3f8c95"
        few = [[r[i] for i in range(0, n + 1, 3)] for r in rows[::2]]
        skin(f, few, lambda i, j: TEAL_LIGHT, smooth=80)
        skin(f, few, lambda i, j: "#27485a", smooth=80, flip=True)
        f.lathe(TRIM, [(3.4, top - 0.4), (3.2, top + 0.7), (0.8, top + 2.4), (0, top + 9)], (0, 0, 0), 6)
        f.cylinder(BRASS, tuple(b), tuple(b + d * 14), 1.5, 1.9, 6)
        orbit(f, (0, 0, top + 5.0), 3.4, 0.5, 0.7, 24, 60, 8)
    far("Observatory", simple)


# --- the glass dome: 44 across, open at the four sides ---------------------------------------------------------------------------------

def glass_dome():
    m = Model("GlassDome")
    A, H = 19.6, 15.0  # half its width, the top of the walls
    side = 2 * A * math.tan(math.pi / 8)
    for i in range(8):
        a = i * 45
        f = around(a, A)
        yaw, at = a + 90, tuple(polar(A, a))
        open_ = i % 2 == 0
        half, spring = (5.2, 6.4) if open_ else (3.6, 6.6)
        m.arch_wall(IVORY, at, side, H - 0.6, half, spring, 1.7, "round", yaw, 10)
        for t, n in ((yaw, 10), (yaw + 180, 10)):
            arch_strip(m, TRIM, at, half, spring, [(0, 0.8), (0, 1.15), (0.75, 1.2), (1.0, 0.8)], t, n=n)
            arch_strip(m, BRASS, at, half + 1.05, spring, [(0, 0.84), (0.03, 1.02), (0.22, 1.02), (0.25, 0.84)], t, n=n, ao=False)
        if not open_:  # a glazed window over a bench of stone
            for flip in (0, 180):
                pts = m.arch_points(half, spring, "round", 8)[1:-1]
                g = m.mesh("GlassBelow", [(-half, 0, 2.2)] + [(x, 0, z) for x, z in pts] + [(half, 0, 2.2)], [tuple(range(len(pts) + 2))[::-1]], ao=False)
                g.data.transform(place(at, yaw + flip))
            cube(m, STONE, f @ Matrix.Translation((0, 0, 1.1)), (half * 2, 1.3, 2.2), skip="lrd", ao=False)
            for x in (-1.2, 1.2):
                cube(m, BRASS, f @ Matrix.Translation((x, 0, 6.0)), (0.2, 0.26, 7.6), skip="td", ao=False)
            for z in (4.4, 6.6):
                cube(m, BRASS, f @ Matrix.Translation((0, 0, z)), (half * 2, 0.26, 0.2), skip="lr", ao=False)
            f2 = around(a, A - 2.2)
            cube(m, TRIM, f2 @ Matrix.Translation((0, 0, 0.9)), (7.4, 2.0, 1.8), skip="d")
            o = bloom(m, (0, 0, 1.6), (3.5, 1.1, 1.9), 12, 9, 1.1, 0.85, HYDRANGEA if i % 4 == 1 else BLUES, seed=i)
            o.data.transform(f2)
            q = around(a, A + 1.5)
            o = bloom(m, (0, 0, 0.2), (3.2, 0.9, 2.0), 10, 8, 1.1, 0.8, WHITES, seed=i + 4)
            o.data.transform(q)
        else:
            sign(m, (0, 0, 0), 1.0, matrix=f @ Matrix.Translation((0, -1.25, 12.9)), n=12)
        # the pier at the corner with a needle on it
        p = polar(A / math.cos(math.pi / 8) - 0.3, a + 22.5)
        c = around(a + 22.5, A / math.cos(math.pi / 8) - 0.3)
        cube(m, TRIM, c @ Matrix.Translation((0, 0, 0.9)), (3.4, 3.4, 1.8), skip="d")
        cube(m, STONE, c @ Matrix.Translation((0, 0, 7.6)), (2.5, 2.5, 11.8), skip="td", ao=False)
        for z in (2.1, 12.6):
            cube(m, BRASS, c @ Matrix.Translation((0, 0, z)), (2.85, 2.85, 0.42), skip="td", ao=False)
        lamp_box(m, c @ Matrix.Translation((0, -1.25, 4.6)), 0.8, 1.7)
        cube(m, TRIM, c @ Matrix.Translation((0, 0, H + 0.9)), (2.6, 2.6, 2.2), skip="d")
        m.lathe(IVORY, [(1.0, 0), (0.85, 1.4), (0.3, 4.4)], tuple(p + Vector((0, 0, H + 2.0))), 6, smooth=20, ao=False)
        m.lathe(BRASS, [(0.45, 4.2), (0.4, 4.6), (0, 7.0)], tuple(p + Vector((0, 0, H + 2.0))), 5, smooth=40, ao=False)
    corner = ngon(A / math.cos(math.pi / 8) + 0.85, 8, 0, 22.5)
    crownline(m, [(p[0], p[1], H - 0.6) for p in corner], 1.2)
    k = 32
    rim = [polar((A + 1.6) / math.cos(math.radians((i * 360 / k + 22.5) % 45 - 22.5)), i * 360 / k, H + 0.6) for i in range(k)]
    skin(m, [rim, [polar(18.6, i * 360 / k, H + 0.6) for i in range(k)]], lambda i, j: TRIM, closed=True)
    # the dome: ribs of ivory and brass, hoops, glass
    R, z0, rise = 18.0, H + 1.8, 18.4
    m.lathe(TRIM, [(18.9, H + 0.6), (18.9, H + 1.5), (18.3, z0), (17.4, z0), (17.4, H - 0.6)], (0, 0, 0), k, smooth=25)
    ridge(m, 18.85, H + 1.1, 0.2, sides=k, out=0.15)
    line = [(R * math.cos(math.radians(80) * j / 8), z0 + rise * math.sin(math.radians(80) * j / 8)) for j in range(9)]
    glass = [[polar(q, i * 360 / 24, h) for i in range(24)] for q, h in line]
    skin(m, glass, lambda i, j: "GlassBelow", closed=True, smooth=80)
    skin(m, glass, lambda i, j: "GlassBelow", closed=True, smooth=80, flip=True)
    c = Vector((0, 0, z0))
    for i in range(24):
        big = i % 3 == 0
        t, up, dn = (0.5, 0.45, 0.6) if big else (0.13, 0.14, 0.14)
        v, fc = [], []
        for j, (q, h) in enumerate(line):
            p = polar(q, i * 15, h)
            out = (p - c).normalized()
            s = Vector((-math.sin(math.radians(i * 15)), math.cos(math.radians(i * 15)), 0)) * t * (1 - 0.35 * j / 8)
            v += [p - s - out * dn, p - s + out * up, p + s + out * up, p + s - out * dn]
            if j:
                fc += [((j - 1) * 4 + e, j * 4 + e, j * 4 + (e + 1) % 4, (j - 1) * 4 + (e + 1) % 4) for e in range(4)]
        m.mesh(IVORY if big else BRASS, v, fc, smooth=40, ao=False)
    for j in (2, 4, 6):
        q, h = line[j]
        m.lathe(BRASS, [(q - 0.12, h - 0.16), (q + 0.16, h - 0.12), (q + 0.12, h + 0.16), (q - 0.16, h + 0.12), (q - 0.12, h - 0.16)], (0, 0, 0), 24, smooth=30, ao=False)
    q, h = line[-1]
    m.lathe(TRIM, [(q - 0.3, h - 0.6), (q + 0.6, h - 0.4), (q + 0.6, h + 0.4), (q - 0.4, h + 0.9), (1.2, h + 1.4), (1.0, h + 2.0)], (0, 0, 0), 16, smooth=30)
    m.lathe(TRIM, [(0, h - 0.6), (q - 0.3, h - 0.6)], (0, 0, 0), 16, smooth=30)
    m.lathe(BRASS, [(1.0, h + 2.0), (1.5, h + 2.4), (0.6, h + 3.1), (0.4, h + 3.6)], (0, 0, 0), 10, smooth=50, ao=False)
    m.ball(BRASS, (0, 0, h + 4.4), 0.9, 8, 6, ao=False)
    orbit(m, (0, 0, h + 4.4), 2.3, 0.3, 0.42, 24, 210, 20, stone=IVORY)
    m.lathe(BRASS, [(0.2, h + 5.2), (0, h + 7.4)], (0, 0, 0), 5, ao=False)
    # inside: a round bed with a tree, a globe of light under the crown
    m.lathe(TRIM, [(5.4, 0), (5.4, 0.5), (4.9, 0.6), (4.9, 1.7), (5.3, 1.8), (5.3, 2.3), (4.6, 2.3), (4.6, 1.9), (0, 1.9)], (0, 0, 0), 20, smooth=25)
    ridge(m, 4.9, 1.2, 0.16, sides=20, out=0.14)
    small_tree(m, (0, 0, 1.9), 9.0, 4.4, seed=3, tones=LILAC, heads=12)
    for i in range(6):
        p = polar(3.4, i * 60)
        bloom(m, (p.x, p.y, 1.9), (1.5, 1.5, 1.6), 7, 6, 1.0, 0.8, (HYDRANGEA, BLUES, WHITES)[i % 3], seed=i)
    rod(m, (0, 0, h - 0.6), (0, 0, 25.4), 0.1, 4)
    m.ball("LampLit", (0, 0, 24.0), 1.4, 10, 7, ao=False)
    for lean, to, r in ((22, 60, 2.6), (26, 240, 2.1)):
        band(m, r, [(BRASS, [(0.14, -0.18), (0.14, 0.18), (-0.14, 0.18), (-0.14, -0.18), (0.14, -0.18)])], circle(18), matrix=tilt((0, 0, 24.0), lean, to), ao=False)
    m.fold()
    for i in range(8):
        a = i * 45
        p = polar(A, a)
        if i % 2:
            solid(m, (p.x, p.y, H / 2), (2.0, side, H), a)
        else:
            solid(m, (p.x, p.y, 13.3), (2.0, side, 3.6), a)
            for s in (-1, 1):
                q = around(a, A) @ Vector((s * (side / 2 - 1.2), 0, 0))
                solid(m, (q.x, q.y, 6), (2.4, 3.6, 12), a)
    solid_drum(m, 5.2, 0, 2.3)
    solid_drum(m, 15.0, H + 1, H + 11, boxes=3)
    solid_drum(m, 9.0, H + 11, H + 19, boxes=1)
    m.save(ao=0.5, reach=9, preview=[((-36, -78, 24), (0, 0, 18), 28), ((-1, -30, 6), (1, 5, 13), 22)])

    def simple(f):
        for i in range(8):
            half, spring = (5.2, 6.4) if i % 2 == 0 else (3.6, 6.6)
            f.arch_wall(IVORY, tuple(polar(A, i * 45)), side, H, half, spring, 1.7, "round", i * 45 + 90, 4)
            f.lathe(IVORY, [(1.6, 0), (1.6, H + 2), (0.8, H + 4), (0, H + 9)], tuple(polar(A + 1.2, i * 45 + 22.5)), 4)
        f.lathe(TRIM, [(20, H), (18.6, H + 1.8)], (0, 0, 0), 16)
        few = [[polar(q, i * 22.5, h) for i in range(16)] for q, h in line[::2]]
        look = lambda i, j: "#e8dcc4" if j % 2 == 0 and False else "#a9d0cd" if (i + j) % 2 else "#8fbfbf"
        skin(f, few, look, closed=True, smooth=80)
        for i in range(8):
            v = [polar(q * 1.02, i * 45 + d, h + 0.3) for q, h in line[::2] for d in (-1.8, 1.8)]
            f.mesh(IVORY, v, [(j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2) for j in range(4)], ao=False)
        f.lathe(BRASS, [(3.8, line[-1][1]), (1.2, line[-1][1] + 1.6), (0, line[-1][1] + 7)], (0, 0, 0), 6)
        f.lathe("Paint", [(4, 2), (4.4, 9), (0, 14)], (0, 0, 0), 6, colour=FOLIAGE)
    far("GlassDome", simple)


# --- the rotunda: 24 across, open all round ---------------------------------------------------------------------------------------------

def rotunda():
    m = Model("Rotunda")
    for i, r in enumerate((12.0, 11.2, 10.4)):
        m.lathe(TRIM, [(r, i * 0.6), (r, i * 0.6 + 0.6), (r - 1.0, i * 0.6 + 0.6)], (0, 0, 0), 28, smooth=20)
    m.lathe("MarblePaving", [(9.5, 1.81), (6.4, 1.81), (0, 1.81)], (0, 0, 0), 28, ao=False)
    for a, b, c in ((6.7, 6.4, GOLD), (6.4, 4.4, "#2a7f8a"), (4.4, 4.1, GOLD)):
        m.lathe("Paint", [(a, 1.84), (b, 1.84)], (0, 0, 0), 28, colour=c, ao=False)
    first = len(m.objects)
    crest(m, (0, 0, 0), 3.4, n=20, t=0.16)
    grouped(m, Matrix.Translation((0, 0, 1.86)) @ Matrix.Rotation(-math.pi / 2, 4, "X"), first)
    top = 14.2
    for i in range(8):
        p = polar(8.7, i * 45 + 22.5)
        column_lite(m, p.x, p.y, 1.8, top, 0.92, 10)
        q = around(i * 45 + 22.5, 9.9)
        cube(m, BRASS, q @ Matrix.Translation((0, 0, 15.6)), (0.8, 0.3, 1.2), skip="b", ao=False)
    m.lathe(TRIM, [(7.4, top), (9.8, top), (9.8, 14.9), (10.0, 15.1), (10.0, 16.2), (10.6, 16.6), (11.3, 17.0), (11.3, 17.6), (9.7, 17.9)], (0, 0, 0), 32, smooth=22)
    m.lathe(BRASS, [(9.82, 14.75), (10.05, 14.8), (10.05, 15.0), (9.9, 15.05)], (0, 0, 0), 32, smooth=30, ao=False)
    m.lathe(TRIM, [(7.4, 16.8), (7.4, top)], (0, 0, 0), 32, smooth=40)
    dome_lite(m, (0, 0, 17.4), 9.6, 8.0, 16, 7, 32, finial=1.0)
    inner = [(7.4 * math.cos(math.pi / 2 * j / 5), 16.8 + 6.6 * math.sin(math.pi / 2 * j / 5)) for j in range(6)]
    o = m.lathe("Paint", inner[::-1], (0, 0, 0), 24, smooth=80, ao=False)
    m.tint(o, lambda p: "#1d4a66" if p.z > 20 else "#e6dcc8" if p.z < 17 else "#2f7f92")
    for i in range(8):
        v = [polar(q * 0.985, i * 45 + d, h) for q, h in inner[:-1] for d in (-2.2, 2.2)]
        m.mesh(BRASS, v, [(j * 2 + 2, j * 2 + 3, j * 2 + 1, j * 2) for j in range(4)], ao=False)
    # the globe under the dome, over the heads
    rod(m, (0, 0, 23.2), (0, 0, 13.2), 0.09, 4)
    m.ball("GlowTeal", (0, 0, 11.7), 1.15, 10, 7, ao=False)
    for lean, to, r in ((20, 60, 2.7), (52, 200, 2.2), (70, 330, 1.8)):
        band(m, r, [(BRASS, [(0.12, -0.17), (0.12, 0.17), (-0.12, 0.17), (-0.12, -0.17), (0.12, -0.17)])], circle(20), matrix=tilt((0, 0, 11.7), lean, to), ao=False)
    for i in (1, 3, 5, 7):  # beds between the columns on the diagonals
        f = around(i * 45, 8.8)
        cube(m, TRIM, f @ Matrix.Translation((0, 0, 2.4)), (4.0, 1.5, 1.2), skip="d")
        o = bloom(m, (0, 0, 2.9), (2.0, 0.9, 1.5), 9, 7, 0.9, 0.75, (HYDRANGEA, BLUES)[i // 2 % 2], seed=i)
        o.data.transform(f)
        p = polar(8.8, i * 45)
        solid(m, (p.x, p.y, 2.4), (1.5, 4.0, 1.2), i * 45)
    for i, r in enumerate((11.9, 11.1, 10.3)):
        solid_drum(m, r, i * 0.6, i * 0.6 + 0.6, boxes=3 if i < 2 else 4)
    for i in range(8):
        p = polar(8.7, i * 45 + 22.5)
        solid(m, (p.x, p.y, 8), (2.0, 2.0, 12.4), i * 45 + 22.5)
    solid_drum(m, 8.7, top, 19.5, boxes=1)
    solid_drum(m, 6.0, 19.5, 24.5, boxes=1)
    m.save(ao=0.5, reach=7, preview=[((-19, -42, 13), (0, 0, 12.5), 30), ((-2, -16, 6), (1, 2, 11), 22)])

    def simple(f):
        f.lathe(TRIM, [(12, 0), (10.4, 1.8), (0, 1.8)], (0, 0, 0), 12)
        for i in range(8):
            f.cylinder(STONE, tuple(polar(8.7, i * 45 + 22.5, 1.8)), tuple(polar(8.7, i * 45 + 22.5, top)), 1.1, 1.0, 4, False)
        f.lathe(TRIM, [(7.4, top), (9.9, top), (11.3, 17), (11.3, 17.6), (9.7, 18)], (0, 0, 0), 14)
        f.lathe("RoofTeal", [(9.6, 18), (8.0, 22), (4.4, 25), (0, 26.2)], (0, 0, 0), 14, smooth=80)
        f.lathe(BRASS, [(0.9, 26), (0, 30)], (0, 0, 0), 4)
    far("Rotunda", simple)


# --- the bell tower: 13 x 13, 95 high ----------------------------------------------------------------------------------------------------

def bell_tower():
    m = Model("BellTower")
    sq = lambda h, z: ring_of(-h, h, -h, h, z)
    m.box(TRIM, (0, 0, 0.9), (13, 13, 1.8), skip="d", bevel=0.15)
    wall(m, STONE, -6, 6, -6, 6, 1.8, 9.2, "td", 6)
    crownline(m, sq(6, 9.2), 1.1)
    slab(m, TRIM, -6, 6, -6, 6, 10.2, 10.3, skip="dlrfb")
    levels = ((10.3, 26.5), (28.0, 43.0), (44.5, 57.4))
    for i, (a, b) in enumerate(levels):
        wall(m, IVORY, -4.8, 4.8, -4.8, 4.8, a, b, "td", 8)
        for sx in (-1, 1):
            for sy in (-1, 1):  # corner strips
                m.box(TRIM, (sx * 4.35, sy * 4.35, (a + b) / 2), (1.7, 1.7, b - a), skip="td", ao=False)
        if i < 2:
            crownline(m, sq(5.2, b), 1.0)
            slab(m, TRIM, -5.2, 5.2, -5.2, 5.2, b + 0.95, b + 1.0, skip="dlrfb")
            strip(m, TRIM, sq(5.2, b + 1.0), [(0.3, 0), (0.3, 0.5), (0, 0.7)], True)
    for yaw in (0, 90, 180, 270):
        f = stand(0, 0, 0, yaw)
        d = lambda z, out=4.82, x=0.0: tuple(f @ Vector((x, -out, z)))
        opening(m, d(12.4), 1.3, 9.2, yaw, n=6, bars=2, cross=4)
        for x in (-1.45, 1.45):
            opening(m, d(31.0, x=x), 0.9, 6.6, yaw, n=4, bars=1, cross=2)
        m.lathe(STONE, [(3.1, 0), (3.1, 0.5), (2.7, 0.7), (2.6, 0.45)], d(50.6), 20, axis=tuple((f @ Vector((0, -1, 0, 0))).xyz), smooth=20)
        o = m.lathe("Paint", [(2.65, 0.3), (0, 0.3)], d(50.6), 20, axis=tuple((f @ Vector((0, -1, 0, 0))).xyz), colour="#17465a", ao=False)
        sign(m, (0, 0, 0), 2.2, matrix=f @ Matrix.Translation((0, -5.2, 50.6)), n=14)
        if yaw == 0:
            opening(m, (0, -6.05, 1.8), 1.7, 4.0, 0, n=8, bars=2, cross=2, trim=0.6, sill=False, lit=True)
        else:
            lamp_box(m, f @ Matrix.Translation((0, -6, 5.2)), 1.3, 2.6)
        # the belfry: an open arch on each side with a rail
        m.arch_wall(IVORY, d(58.8, 4.2), 9.4, 14.6, 3.0, 7.4, 1.5, "round", yaw, 10)
        arch_strip(m, TRIM, d(58.8, 4.2), 3.0, 7.4, [(0, 0.7), (0, 1.05), (0.7, 1.1), (0.9, 0.7)], yaw, n=10)
        for z in (1.0, 2.6):
            cube(m, BRASS, f @ Matrix.Translation((0, -4.3, 58.8 + z)), (6.0, 0.24, 0.22), skip="lr", ao=False)
        for x in (-1.8, -0.6, 0.6, 1.8):
            cube(m, BRASS, f @ Matrix.Translation((x, -4.3, 60.1)), (0.16, 0.16, 2.6), skip="td", ao=False)
        pennant(m, d(43.0, 5.9), 2.7, 9.0, yaw, off=0.35)
    crownline(m, sq(5.0, 57.4), 1.5)
    slab(m, TRIM, -5.2, 5.2, -5.2, 5.2, 58.7, 58.8, skip="dlrfb")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box(TRIM, (sx * 4.7, sy * 4.7, 66.1), (1.6, 1.6, 14.6), skip="td", ao=False)
            for z in (61.4, 72.4):
                m.box(BRASS, (sx * 4.7, sy * 4.7, z), (1.85, 1.85, 0.4), skip="td", ao=False)
            m.lathe(IVORY, [(1.15, 74.9), (1.0, 76.4), (0.35, 79.4)], (sx * 5.0, sy * 5.0, 0), 6, smooth=20, ao=False)
            m.lathe(BRASS, [(0.5, 79.2), (0.45, 79.7), (0, 82.6)], (sx * 5.0, sy * 5.0, 0), 5, smooth=40, ao=False)
    slab(m, "Paint", -4, 4, -4, 4, 72.6, 73.4, skip="tlrfb", colour="#bfb29a", ao=False)
    crownline(m, sq(5.0, 73.4), 1.5)
    slab(m, TRIM, -5.2, 5.2, -5.2, 5.2, 74.8, 74.9, skip="dlrfb")
    # the two seats of the yoke; the bell itself hangs in them and swings (TownBell, IslePlan.cs, client/LiveProps)
    for s in (-1, 1):
        m.box(BRASS, (s * 3.55, 0, BELL_HANGS - 0.35), (0.7, 1.5, 0.9), ao=False)
    # an octagon turns into the spire of teal
    m.lathe(STONE, [(4.7, 74.9), (4.7, 77.4)], (0, 0, 0), 8, smooth=20)
    m.lathe(TRIM, [(4.7, 77.0), (5.3, 77.5), (5.3, 78.0), (4.4, 78.3)], (0, 0, 0), 8, smooth=20)
    line = [(4.9, 78.0), (3.3, 81.0), (2.1, 85.0), (1.1, 89.0), (0.4, 92.0)]
    m.lathe("RoofTeal", line, (0, 0, 0), 8, smooth=20)
    for i in range(8):
        pts = [polar(r + 0.02, i * 45, z) for r, z in line]
        for a, b in zip(pts, pts[1:]):
            rod(m, a, b, 0.16, 3)
    m.lathe(BRASS, [(0.45, 91.8), (0.7, 92.2), (0.25, 92.8), (0.12, 93.6), (0, 95)], (0, 0, 0), 6, smooth=40, ao=False)
    orbit(m, (0, 0, 86.5), 2.9, 0.3, 0.4, 20, 120, 20, stone=IVORY)
    solid(m, (0, 0, 5.1), (12.6, 12.6, 10.3))
    solid(m, (0, 0, 34.5), (10.2, 10.2, 48.6))
    for sx in (-1, 1):
        for sy in (-1, 1):
            solid(m, (sx * 4.2, sy * 4.2, 66), (2.6, 2.6, 14.6))
    solid(m, (0, 0, 74.4), (11, 11, 1.8))
    solid(m, (0, 0, 80), (6, 6, 10))
    solid(m, (0, 0, 67), (3.2, 3.2, 6.8))
    m.fold()
    m.save(ao=0.5, reach=8, preview=[((-52, -112, 40), (0, 0, 47), 28), ((-13, -30, 58), (0, 0, 66), 28)])

    def simple(f):
        f.box(TRIM, (0, 0, 5), (12.4, 12.4, 10), skip="d")
        f.box(IVORY, (0, 0, 34), (10.4, 10.4, 48), skip="d")
        for z in (27.2, 43.8, 58):
            f.box(TRIM, (0, 0, z), (11.8, 11.8, 1.4))
        for yaw in (0, 90, 180, 270):
            q = stand(0, 0, 0, yaw)
            f.arch_wall(IVORY, tuple(q @ Vector((0, -4.3, 58.8))), 10.2, 14.8, 3.0, 7.4, 1.5, "round", yaw, 4)
            for z, w, h, c in ((18, 2.6, 10, "#3f8c95"), (36, 4.2, 8, TEAL), (50.6, 4.6, 4.6, "#17465a"), (50.6, 2.2, 2.2, GOLD)):
                cube(f, "Paint", q @ Matrix.Translation((0, -5.3 - (0.1 if c == GOLD else 0), z)), (w, 0.2, h), skip="btd")
                f.objects[-1]["gt_hex"] = c
        f.box(TRIM, (0, 0, 74.2), (12, 12, 1.6))
        f.lathe(BRASS, [(2.3, 63.6), (1.4, 68), (0, 70)], (0, 0, 0), 6)
        f.lathe("RoofTeal", [(5.2, 75), (5.2, 78), (3.2, 81), (1.1, 89), (0, 95)], (0, 0, 0), 8, smooth=20)
        for sx in (-1, 1):
            for sy in (-1, 1):
                f.lathe(IVORY, [(1.1, 75), (0, 82)], (sx * 5, sy * 5, 0), 4)
    far("BellTower", simple)


# --- the lighthouse: base 20, 80 high ----------------------------------------------------------------------------------------------------

def lighthouse():
    m = Model("Lighthouse")
    m.lathe(TRIM, [(10, 0), (10, 0.7), (9.3, 0.7), (9.3, 1.4), (8.4, 1.4)], (0, 0, 0), 24, smooth=20)
    m.lathe(STONE, [(8.4, 1.4), (8.2, 4.6), (8.0, 7.6)], (0, 0, 0), 24, smooth=40)
    m.lathe(TRIM, [(8.0, 7.2), (8.5, 7.7), (9.0, 8.4), (9.0, 9.0), (6.2, 9.0)], (0, 0, 0), 24, smooth=22)
    ridge(m, 8.05, 6.7, 0.22, sides=24, out=0.14)
    rad = lambda z: 4.1 + 2.1 * (1 - (z - 9) / 47) ** 1.35
    m.lathe(IVORY, [(rad(z), z) for z in (9, 17, 26, 35, 44, 52, 56)], (0, 0, 0), 24, smooth=60)
    m.lathe(TRIM, [(6.3, 9), (6.8, 9.1), (6.8, 10.2), (6.1, 10.7)], (0, 0, 0), 24, smooth=22)
    # an orbit of brass climbs around the shaft, windows follow it
    n, v, f = 64, [], []
    for i in range(n + 1):
        a, z = i / n * 360 * 2.0 + 200, 12.5 + 41.0 * i / n
        w = around(a, rad(z) - 0.03, z)
        v += [w @ Vector(p) for p in ((0, 0, -0.32), (0, -0.3, -0.26), (0, -0.3, 0.26), (0, 0, 0.32))]
        if i:
            f += [((i - 1) * 4 + e, i * 4 + e, i * 4 + e + 1, (i - 1) * 4 + e + 1) for e in range(3)]
    m.mesh(BRASS, v, f, smooth=40, ao=False)
    for i in range(7):
        t = (i + 0.4) / 7
        a, z = t * 720 + 200, 12.5 + 41 * t + 1.7
        p = polar(rad(z + 1.5) - 0.12, a)
        opening(m, (p.x, p.y, z), 0.8, 1.9, a + 90, n=4, bars=1, cross=1, sill=True, lit=i % 2 == 0)
    # door, planters, banners
    opening(m, (0, -8.25, 1.4), 1.6, 3.2, 0, n=8, bars=2, cross=2, trim=0.6, sill=False, lit=True)
    for i in range(8):
        if i != 6:
            lamp_box(m, around(i * 45, 8.18) @ Matrix.Translation((0, 0, 4.4)), 0.9, 1.9)
    for s in (-1, 1):
        q = around(270 + s * 27, 8.8)
        cube(m, TRIM, q @ Matrix.Translation((0, 0, 2.0)), (3.4, 1.3, 1.3), skip="d")
        o = bloom(m, (0, 0, 2.5), (1.8, 0.8, 1.5), 9, 7, 0.9, 0.75, HYDRANGEA if s > 0 else BLUES, seed=4 + s)
        o.data.transform(q)
    rail(m, ngon(8.4, 10, 9.0, 18), True, every=9)
    # the gallery on brackets, the lantern of brass and glass, a dome of teal
    m.lathe(TRIM, [(4.1, 54.6), (4.5, 55.4), (6.2, 57.0), (6.9, 57.4), (6.9, 58.2), (0, 58.2)], (0, 0, 0), 24, smooth=22)
    ridge(m, 4.2, 54.4, 0.25, sides=24, out=0.16)
    for i in range(12):
        cube(m, BRASS, around(i * 30, 5.1) @ Matrix.Translation((0, 0, 56.0)), (0.5, 1.5, 1.8), skip="b", ao=False)
    rail(m, ngon(6.3, 8, 58.2, 22.5), True, every=9, lamps=False, w=0.7)
    m.lathe(STONE, [(3.7, 58.2), (3.7, 60.2)], (0, 0, 0), 16, smooth=40)
    m.lathe(TRIM, [(3.7, 60.0), (4.0, 60.2), (4.0, 60.7), (3.4, 60.7)], (0, 0, 0), 16, smooth=22)
    m.lathe("GlassBelow", [(3.4, 60.7), (3.4, 67.4)], (0, 0, 0), 16, smooth=40, ao=False)
    for i in range(8):
        p = polar(3.45, i * 45)
        rod(m, (p.x, p.y, 60.7), (p.x, p.y, 67.4), 0.2, 4)
    for z in (62.9, 65.2):
        m.lathe(BRASS, [(3.35, z - 0.12), (3.62, z), (3.35, z + 0.12)], (0, 0, 0), 16, smooth=30, ao=False)
    m.lathe("LampLit", [(0, 61.4), (1.3, 61.9), (2.0, 63.2), (2.0, 64.8), (1.3, 66.1), (0, 66.6)], (0, 0, 0), 12, smooth=60, ao=False)
    band(m, 2.35, [(BRASS, [(0.14, -0.2), (0.14, 0.2), (-0.14, 0.2), (-0.14, -0.2), (0.14, -0.2)])], circle(16), matrix=tilt((0, 0, 64), 24, 210), ao=False)
    m.lathe(TRIM, [(3.4, 67.2), (4.5, 67.6), (4.5, 68.2), (3.9, 68.4)], (0, 0, 0), 16, smooth=22)
    dome_lite(m, (0, 0, 68.1), 4.0, 4.4, 8, 5, 16, finial=1.1, base=False, rib=1.2)
    orbit(m, (0, 0, 74.6), 2.4, 0.28, 0.4, 22, 40, 20, stone=IVORY)
    m.lathe(BRASS, [(0.16, 73.5), (0.12, 78), (0, 80)], (0, 0, 0), 5, smooth=40, ao=False)
    m.fold()
    solid_drum(m, 9.4, 0, 1.4, boxes=2)
    solid_drum(m, 8.3, 1.4, 9)
    solid_drum(m, 6.0, 9, 26, boxes=2)
    solid_drum(m, 5.0, 26, 56, boxes=2)
    solid_drum(m, 6.8, 57, 58.2, boxes=4)
    solid_drum(m, 3.7, 58.2, 71, boxes=2)
    m.save(ao=0.5, reach=8, preview=[((-44, -94, 32), (0, 0, 39.5), 28), ((-11, -26, 60), (0, 0, 64.5), 28)])

    def simple(f):
        f.lathe(TRIM, [(10, 0), (8.4, 1.4), (8.0, 7.6), (9, 8.6), (9, 9), (6.2, 9)], (0, 0, 0), 12, smooth=20)
        f.lathe(IVORY, [(rad(9), 9), (rad(24), 24), (rad(40), 40), (4.1, 55), (6.9, 57.4), (6.9, 58.2), (3.7, 58.2), (3.7, 60.7)], (0, 0, 0), 12, smooth=30)
        o = f.lathe("Paint", [(3.4, 60.7), (3.4, 67.4)], (0, 0, 0), 10, colour="#ffe6b0", ao=False)
        f.lathe("RoofTeal", [(4.5, 67.4), (3.9, 69), (2.6, 71.6), (0, 73)], (0, 0, 0), 10, smooth=60)
        f.lathe(BRASS, [(0.4, 72.6), (0, 80)], (0, 0, 0), 4)
        orbit(f, (0, 0, 74.6), 2.4, 0.4, 0.6, 22, 40, 8)
        for i in range(24):
            a, b = [around(k / 24 * 720 + 200, rad(12.5 + 41 * k / 24) + 0.1, 12.5 + 41 * k / 24) for k in (i, i + 1)]
            f.mesh(BRASS, [a @ Vector((0, 0, -0.5)), b @ Vector((0, 0, -0.5)), b @ Vector((0, 0, 0.5)), a @ Vector((0, 0, 0.5))], [(0, 1, 2, 3)], ao=False)
    far("Lighthouse", simple)


# --- the small windmill and its sails -----------------------------------------------------------------------------------------------------

def windmill():
    m = Model("WindmillSmall")
    m.lathe(TRIM, [(5.0, 0), (5.0, 0.6), (4.5, 0.8)], (0, 0, 0), 16, smooth=20)
    m.lathe(IVORY, [(4.4, 0.6), (4.0, 4.4), (3.6, 8.6), (3.3, 12.2)], (0, 0, 0), 16, smooth=50)
    ridge(m, 4.05, 4.4, 0.2, sides=16, out=0.12)
    m.lathe(TRIM, [(3.3, 11.8), (3.6, 12.1), (4.0, 12.6), (4.0, 13.0), (3.4, 13.1)], (0, 0, 0), 16, smooth=22)
    dome_lite(m, (0, 0, 12.7), 3.5, 2.9, 8, 4, 16, finial=0, base=False, rib=1.4)
    m.lathe(BRASS, [(0.55, 15.6), (0.6, 16.0), (0.15, 16.3), (0, 17.4)], (0, 0, 0), 6, smooth=40, ao=False)
    # the axle of brass in a collar of stone; its end is the hub of the sails
    m.lathe(TRIM, [(1.35, 0), (1.35, 0.9), (0.9, 1.1)], (0, -2.7, 11.4), 10, axis=(0, -1, 0), smooth=22)
    m.lathe(BRASS, [(0.55, 0.9), (0.55, 1.5), (0, 1.5)], (0, -2.7, 11.4), 8, axis=(0, -1, 0), smooth=30, ao=False)
    opening(m, (0, -4.32, 0.6), 1.15, 2.6, 0, n=6, bars=2, cross=2, trim=0.4, sill=False, lit=True)
    for a, z in ((200, 6.0), (330, 6.4), (90, 6.2), (20, 1.8), (160, 1.8)):
        r = 4.4 - 0.1 * z
        p = polar(r - 0.12, a)
        opening(m, (p.x, p.y, z), 0.75, 1.5, a + 90, n=4, bars=2, cross=1)
    for a, t in ((238, HYDRANGEA), (302, BLUES), (180, WHITES), (0, HYDRANGEA)):
        p = polar(4.9, a)
        bloom(m, (p.x, p.y, 0.0), (1.1, 1.0, 1.5), 7, 6, 0.8, 0.6, t, seed=int(a))
    for a in (232, 308):
        lamp_box(m, around(a, 4.32) @ Matrix.Translation((0, 0, 3.4)), 0.5, 0.9)
    solid_drum(m, 4.4, 0, 8, boxes=4)
    solid_drum(m, 3.5, 8, 15, boxes=4)
    m.save(ao=0.5, reach=5, preview=[((-14, -31, 9), (0, 0, 8.4), 32)])
    far("WindmillSmall", lambda f: (f.lathe(IVORY, [(4.8, 0), (4.0, 4.4), (3.3, 12.2), (4.0, 12.8)], (0, 0, 0), 8, smooth=40), f.lathe("RoofTeal", [(4.0, 12.8), (3.0, 14.6), (0.4, 16), (0, 17.4)], (0, 0, 0), 8, smooth=60), f.box("LampLit", (0, -4.4, 2.4), (2.2, 0.2, 3.6), skip="btd")), reach=5)


BELL_HANGS = 71.0  # over the foot of its tower


def town_bell():
    """The great bell of Archive Hill, hung from its yoke at the origin: it swings in the plane y-z (in the game: about x)."""
    m = Model("TownBell")
    m.box(BRASS, (0, 0, 0), (7.0, 0.8, 0.8), ao=False)
    for s in (-1, 1):
        m.box("Paint", (s * 1.2, 0, 0.1), (0.34, 1.0, 1.06), ao=False, colour="#4a3a2a")
    m.lathe(BRASS, [(2.28, -7.4), (2.42, -7.0), (1.95, -6.0), (1.62, -4.2), (1.5, -2.9), (1.32, -2.2), (0.8, -1.5), (0.5, -0.4)], (0, 0, 0), 20, smooth=60, ao=False)
    for z, r in ((-6.55, 2.2), (-6.2, 2.05), (-2.75, 1.48)):  # the bands of the founder
        m.lathe(BRASS, [(r, z - 0.12), (r + 0.12, z), (r, z + 0.12)], (0, 0, 0), 20, smooth=30, ao=False)
    m.lathe("Paint", [(1.2, -2.6), (1.55, -4.6), (2.24, -7.4)], (0, 0, 0), 16, smooth=60, colour="#5d451d", ao=False)
    m.cylinder("Paint", (0, 0, -2.4), (0, 0, -6.9), 0.14, sides=6, colour="#4a3a2a")
    m.ball(BRASS, (0, 0, -7.15), 0.6, 8, 6, ao=False)
    m.save(ao=0.3, reach=3, ground=None, preview=[((-9, -20, 2), (0, 0, -3.5), 32)])


def mooring_post():
    """A post on an open square to which somebody who works there is made fast: when gravity turns, they stay. The front, along
    -y, is where the person stands with their back to it; the line ends at a belt 2.4 high and 1.5 away."""
    m = Model("MooringPost")
    m.lathe(TRIM, [(0.95, 0), (0.95, 0.14), (0.8, 0.24), (0.5, 0.26)], (0, 0, 0), 12, smooth=30)
    m.lathe(BRASS, [(0.9, 0.13), (0.97, 0.19), (0.88, 0.25)], (0, 0, 0), 12, smooth=30, ao=False)
    m.lathe(IVORY, [(0.42, 0.24), (0.34, 0.5), (0.26, 1.0), (0.24, 2.9), (0.32, 3.1)], (0, 0, 0), 10, smooth=40)
    for z in (0.95, 2.95):
        m.lathe(BRASS, [(0.27, z - 0.08), (0.36, z), (0.27, z + 0.08)], (0, 0, 0), 10, smooth=30, ao=False)
    m.lathe(BRASS, [(0.34, 3.08), (0.38, 3.18), (0.2, 3.3), (0.0, 3.34)], (0, 0, 0), 10, smooth=40, ao=False)
    orbit(m, (0, 0, 3.78), 0.42, 0.07, 0.11, 24, 30, 16, stone=IVORY)
    m.ring(BRASS, (0, -0.42, 2.72), 0.15, [(-0.035, -0.035), (0.035, -0.035), (0.035, 0.035), (-0.035, 0.035)], (1, 0, 0), 12)
    line = [(0, -0.44, 2.58), (0, -0.66, 2.34), (0, -0.95, 2.3), (0, -1.22, 2.37)]
    for a, b in zip(line, line[1:]):
        m.cylinder("Paint", a, b, 0.055, sides=6, colour="#5a3b27")
    m.ball(BRASS, (0, -1.24, 2.38), 0.11, 7, 5, ao=False)
    solid(m, (0, 0, 1.7), (0.8, 0.8, 3.4))
    m.save(ao=0.4, reach=2, preview=[((-4, -8, 4), (0, 0, 2), 32)])


def sails():
    """Turns in the plane x-z around its origin; the front looks along -y."""
    m = Model("MillSails")
    m.lathe(BRASS, [(0, -0.75), (0.6, -0.55), (0.85, -0.1), (0.85, 0.35), (0.5, 0.45)], (0, 0, 0), 10, axis=(0, 1, 0), smooth=50, ao=False)

    def sail(t, far_=False):
        q = Matrix.Rotation(math.radians(t), 4, "Y")
        wood = "Paint"
        v = [q @ Vector(p) for p in ((-0.18, 0, 0.4), (0.18, 0, 0.4), (0.12, 0, 9.0), (-0.12, 0, 9.0))]
        cube(m, wood, q @ Matrix.Translation((0, 0, 4.7)), (0.34, 0.3, 8.6), skip="d", ao=False)
        m.objects[-1]["gt_hex"] = "#94683f"
        rows = [[q @ Vector((x, -0.12 - 0.35 * (x / 2.3) + 0.1, z)) for x in (0.1, 1.25, 2.3)] for z in (1.6, 3.4, 5.2, 7.0, 8.6)]
        look = lambda i, j: TEAL_LIGHT if i == 3 else "#f3ead6" if (i + j) % 2 else "#e9dec6"
        skin(m, rows, look, ao=False), skin(m, rows, look, ao=False, flip=True)
        for r in rows:
            m.sweep("Paint", [r[0], r[-1]], [(-0.07, -0.09), (0.07, -0.09), (0.07, 0.09), (-0.07, 0.09)], caps=False, ao=False)
            m.objects[-1]["gt_hex"] = "#94683f"
        for j in (1, 2):
            rod(m, rows[0][j], rows[-1][j], 0.08, 4)
    for i in range(4):
        sail(i * 90)
    m.save(ao=0.3, reach=3, ground=None, preview=[((-9, -24, 3), (0, 0, 0), 32)])


# --- the pioneer: 12 to the hand that lets a small world float ------------------------------------------------------------------------------

def statue():
    m = Model("Statue")
    m.lathe(TRIM, [(3.4, 0), (3.4, 0.5), (3.0, 0.5), (3.0, 1.0), (2.4, 1.0)], (0, 0, 0), 8, smooth=20)
    m.lathe(STONE, [(2.3, 1.0), (2.1, 3.0)], (0, 0, 0), 8, smooth=20)
    m.lathe(TRIM, [(2.1, 2.9), (2.5, 3.2), (2.5, 3.6), (0, 3.6)], (0, 0, 0), 8, smooth=20)
    ridge(m, 2.35, 1.25, 0.16, sides=8, out=0.12)
    for o in m.objects:
        o.data.transform(Matrix.Rotation(math.radians(22.5), 4, "Z"))
    m.box(BRASS, (0, -2.12, 2.05), (1.9, 0.14, 0.9), skip="b", ao=False)
    crest(m, (0, -2.21, 2.05), 0.36, n=8)
    first = len(m.objects)
    S = TRIM  # figure in white stone, in the proportions of the people of this world, 6.2 high
    B = lambda x, y, z, w, d, h, yaw=0, tilt_=0, roll=0, mat=S, bev=0.12: cube(m, mat, Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt_), 4, "X") @ Matrix.Rotation(math.radians(roll), 4, "Y"), (w, d, h), bevel=bev)
    B(-0.52, 0.1, 1.05, 0.92, 0.95, 2.1), B(0.56, -0.35, 1.05, 0.92, 0.95, 2.1, 0, -9)  # legs, one a step ahead
    B(-0.52, -0.1, 0.25, 1.0, 1.35, 0.5), B(0.56, -0.75, 0.25, 1.0, 1.35, 0.5)
    # the coat flares over the legs
    skirt = [ring_of(-1.02, 1.02, -0.62, 0.62, 2.9), ring_of(-1.15, 1.15, -0.8, 0.95, 2.0), ring_of(-1.3, 1.3, -0.95, 1.35, 1.1)]
    skin(m, skirt, lambda i, j: None if i == 1 and j == 0 else S, closed=True, flip=True, smooth=30)
    B(0, 0, 3.0, 2.12, 1.32, 0.3, mat=BRASS, bev=0)
    B(0, 0, 3.95, 2.0, 1.15, 1.9)
    B(0, 0, 4.72, 1.5, 1.35, 0.55, bev=0.2)  # scarf
    B(0, -0.02, 5.55, 1.2, 1.2, 1.25, 0, 7, bev=0.3)  # head looks up to the hand
    for x, y, z, w, d, h, yw, tl in ((0, 0.18, 6.15, 1.45, 1.2, 0.5, 0, 10), (0, 0.6, 5.6, 1.4, 0.4, 1.0, 0, 0), (-0.45, -0.45, 6.15, 0.6, 0.55, 0.4, 20, -20), (0.35, -0.5, 6.2, 0.7, 0.5, 0.4, -15, -20)):
        B(x, y, z, w, d, h, yw, tl, bev=0.14)
    # left arm holds a book, right arm lifts the world
    B(-1.38, -0.1, 4.05, 0.72, 0.8, 1.5, 0, 12), B(-1.2, -0.62, 3.35, 0.7, 1.35, 0.62, -22)
    B(-0.75, -1.2, 3.55, 1.2, 0.3, 1.45, -20, -20, mat=BRASS, bev=0.05)
    B(1.42, 0.0, 5.05, 0.72, 0.8, 1.5, 0, 0, 28), B(1.95, -0.1, 6.15, 0.66, 0.72, 1.4, 0, 6, 14), B(2.12, -0.15, 6.95, 0.8, 0.85, 0.3, 0, 0, 8, bev=0.08)
    # a cloak in the wind
    cloak = [[Vector((x, 0.6 + 0.35 * t + 0.35 * t * t + 0.18 * math.sin(x * 2.6 + t * 3) * t, 4.95 - 3.5 * t + 0.5 * t * t)) for x in [(-1.05 + 2.1 * i / 6) * (1 + 0.55 * t) - 0.55 * t * t for i in range(7)]] for t in (0, 0.25, 0.5, 0.75, 1.0)]
    skin(m, cloak, lambda i, j: BRASS if i == 3 else S, smooth=70), skin(m, cloak, lambda i, j: BRASS if i == 3 else S, smooth=70, flip=True)
    grouped(m, Matrix.Translation((0, 0.1, 3.6)), first)
    c = (2.2, -0.05, 12.0)
    m.ball("GlowTeal", c, 0.42, 9, 6, ao=False)
    for lean, to, r in ((22, 60, 1.2), (58, 220, 0.95), (78, 340, 0.78)):
        band(m, r, [(BRASS, [(0.06, -0.09), (0.06, 0.09), (-0.06, 0.09), (-0.06, -0.09), (0.06, -0.09)])], circle(18), matrix=tilt(c, lean, to), ao=False)
        m.ball(BRASS, tuple(tilt(c, lean, to) @ polar(r, 250)), 0.15, 5, 3, ao=False)
    for i in range(8):
        a = i * 45
        if i != 6:
            p = polar(2.9, a)
            bloom(m, (p.x, p.y, 0.6), (0.8, 0.7, 1.0), 4, 4, 0.6, 0.48, (HYDRANGEA, WHITES, BLUES)[i % 3], seed=i)
    solid(m, (0, 0, 1.8), (5.2, 5.2, 3.6))
    solid(m, (0, 0.2, 6.8), (3.2, 2.2, 6.4))
    m.save(ao=0.5, reach=4, preview=[((-9, -20, 8), (0, 0, 6.8), 34)])


def town_sheet():
    q = stand
    show("TownSheet", [("GlassDome", q(0, 60)), ("Rotunda", q(-46, 34)), ("BellTower", q(34, 84)), ("Lighthouse", q(-70, 100)), ("Observatory", q(74, 60, 0, -20)), ("WindmillSmall", q(38, 26)), ("MillSails", q(38, 21.8, 11.4)), ("Statue", q(0, 14))],
         [((-10, -88, 34), (0, 40, 24), 26)], [(-8, 6, 0), (10, 10, 0), (24, 18, 0)], floor=True, size=(1200, 750))


if __name__ == "__main__":
    main({"GreatGlasshouse": glasshouse, "Observatory": observatory, "GlassDome": glass_dome, "Rotunda": rotunda, "BellTower": bell_tower, "TownBell": town_bell, "MooringPost": mooring_post, "Lighthouse": lighthouse, "WindmillSmall": windmill, "MillSails": sails, "Statue": statue},
         {"TownSheet": town_sheet})
