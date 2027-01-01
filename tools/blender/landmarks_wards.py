"""landmarks_wards: what each quarter of GT-M03-S06.1 does for a living, in one building that says so before any sign (boards
GT-S061-V03 GARDEN and V04 MARKET & WORKS): the WaterMill of the Millrace with its MillWheel, the WorksShed of the smiths, the
CableWorks of the riggers, the GardenHouse of the herb gardens and the WindMast of the kite green with its WindStreamer.
One walks into every one of them. `blend.sh landmarks_wards`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

ROOF = "RoofMetal"


def beam(m, a, b, w, h=None, wood="WoodDark"):
    """A squared timber from a to b."""
    a, b = Vector(a), Vector(b)
    d = b - a
    flat = math.hypot(d.x, d.y)
    f = Matrix.Translation((a + b) / 2) @ Matrix.Rotation(math.atan2(d.y, d.x), 4, "Z") @ Matrix.Rotation(-math.atan2(d.z, flat), 4, "Y")
    cube(m, wood, f, (d.length, w, h or w), ao=False)


def gable(m, x0, x1, y0, y1, z, rise, over=1.6, material=ROOF, seams=2.2, thick=0.35):
    """A roof of metal sheets with standing seams, its ridge along x; open below, with a ceiling of boards."""
    a, b, c, mid = x0 - over, x1 + over, over, (y0 + y1) / 2
    half = (y1 - y0) / 2
    slope = rise / half
    low = z - over * slope
    for s in (-1, 1):
        e = mid + s * (half + c)
        n = max(2, round((b - a) / (seams * 2)))
        v, f = [], []
        for i in range(n + 1):
            x = a + (b - a) * i / n
            v += [(x, e, low), (x, mid + s * half * 0.5, z + rise * 0.5), (x, mid, z + rise)]
        for i in range(n):
            for k in range(2):
                q = (i * 3 + k, i * 3 + 3 + k, i * 3 + 4 + k, i * 3 + 1 + k)
                f.append(q if s < 0 else q[::-1])
        m.mesh(material, v, f, smooth=10)
        m.mesh("WoodLight", [(x, y, w - thick) for x, y, w in v], [q[::-1] for q in f], smooth=10)
        k = round((b - a) / seams)
        for i in range(k + 1):
            x = a + (b - a) * i / k
            p, q = Vector((x, e, low + 0.08)), Vector((x, mid, z + rise + 0.08))
            m.sweep(material, [p, q], [(-0.09, -0.05), (0.09, -0.05), (0.09, 0.2), (-0.09, 0.2)], caps=False, ao=False)
        m.box(BRASS, ((a + b) / 2, e + s * 0.05, low - 0.14), (b - a, 0.18, 0.5), ao=False)
        for x in (a, b):
            beam(m, (x, e, low - 0.1), (x, mid, z + rise - 0.1), 0.35, 0.7, "WoodDark")
        w = (Vector((0, half + c, rise + over * slope))).length
        m.solid_frame(Matrix.Translation(((a + b) / 2, mid + s * (half + c) / 2, (low + z + rise) / 2 - 0.1)) @ Matrix.Rotation(-s * math.atan2(rise + over * slope, half + c), 4, "X"), (b - a, w, 0.6))
    m.cylinder(BRASS, (a - 0.3, mid, z + rise + 0.1), (b + 0.3, mid, z + rise + 0.1), 0.24, sides=6, ao=False)
    for x in (a - 0.3, b + 0.3):
        m.lathe(BRASS, [(0.3, -0.3), (0.5, 0.2), (0.18, 0.9), (0, 2.2)], (x, mid, z + rise), 6, smooth=50, ao=False)


def post(m, x, y, z0, z1, w=0.85, braces=()):
    m.box(TRIM, (x, y, z0 + 0.5), (w + 0.9, w + 0.9, 1.0), skip="d")
    m.box("WoodDark", (x, y, (z0 + 1.0 + z1) / 2), (w, w, z1 - z0 - 1.0), skip="td", ao=False)
    m.box(BRASS, (x, y, z0 + 1.35), (w + 0.16, w + 0.16, 0.3), skip="td", ao=False)
    for dx, dy in braces:
        beam(m, (x, y, z1 - 2.6), (x + dx * 2.6, y + dy * 2.6, z1 - 0.1), 0.42, 0.5)
    solid(m, (x, y, (z0 + z1) / 2), (w + 0.3, w + 0.3, z1 - z0))


# --- the mill on the canal -------------------------------------------------------------------------------------------------------------

AXLE = (-9.4, 1.5, 3.0)  # of the wheel, from the foot of the mill: over the water on its left side


def water_mill():
    """Stone below, timber above; the door in front (-y), the wheel on its left side. The ground floor is one room."""
    m = Model("WaterMill")
    w, d, h = 6.8, 8.0, 9.4
    t = 0.9
    # the stone floor: four walls with a door in front and behind, windows on the dry side
    m.arch_wall("WhiteAshlar", (0, -d + t / 2, 0), 2 * w, h, 2.2, 4.6, t, "round", 0, 8)
    m.arch_wall("WhiteAshlar", (0, d - t / 2, 0), 2 * w, h, 2.2, 4.6, t, "round", 180, 8)
    for s in (-1, 1):
        slab(m, "WhiteAshlar", *sorted((s * w, s * (w - t))), -d, d, 0, h, skip="td")
        solid(m, (s * (w - t / 2), 0, h / 2), (t, 2 * d, h))
        for y in (-d + t / 2, d - t / 2):
            solid(m, (s * (w + 2.2) / 2, y, h / 2), (w - 2.2, t, h))
            m.box(TRIM, (s * (w - 0.3), y, h / 2), (1.5, 1.4, h), skip="td")
    for y, yaw in ((-d, 0), (d, 180)):
        arch_strip(m, TRIM, (0, y, 0), 2.2, 4.6, [(0, -0.5), (0, 0.3), (0.7, 0.35), (0.9, 0)], yaw)
        solid(m, (0, y * (1 - t / 2 / d), 8.1), (4.4, t, 2.6))
    slab(m, "StonePaving", -w + t, w - t, -d, d, 0, 0.12, skip="dlrfb")
    solid(m, (0, 0, -1.0), (2 * w + 1, 2 * d + 1, 2.2))
    m.box(TRIM, (0, 0, -1.0), (2 * w + 1.0, 2 * d + 1.0, 2.1), skip="d")
    for y in (-3.5, 3.5):
        for yaw, x in ((90, w), (-90, -w + t)):
            opening(m, (x, y, 3.0), 0.9, 1.8, yaw, n=5, bars=2, cross=2, lit=x < 0)
    # the timber floor leans out over it
    z0, z1, o = h, h + 8.0, 1.1
    crownline(m, ring_of(-w, w, -d, d, h - 0.9), 0.9)
    slab(m, "WoodLight", -w - o, w + o, -d - o, d + o, z0, z0 + 0.5)
    solid(m, (0, 0, z0 + 0.25), (2 * (w + o), 2 * (d + o), 0.6))
    wall(m, "Ivory", -w - o + 0.4, w + o - 0.4, -d - o + 0.4, d + o - 0.4, z0 + 0.5, z1, skip="td")
    solid(m, (0, 0, (z0 + z1) / 2 + 0.2), (2 * (w + o) - 0.5, 2 * (d + o) - 0.5, z1 - z0 - 0.4))
    X, Y = w + o - 0.3, d + o - 0.3
    for s in (-1, 1):  # its frame
        for x in (-X, -X / 3, X / 3, X):
            beam(m, (x, s * Y, z0 + 0.5), (x, s * Y, z1), 0.55)
        beam(m, (-X, s * Y, z0 + 0.8), (X, s * Y, z0 + 0.8), 0.6), beam(m, (-X, s * Y, z1 - 0.3), (X, s * Y, z1 - 0.3), 0.6)
        beam(m, (-X, s * Y, z0 + 0.8), (-X / 3, s * Y, z1 - 0.4), 0.42), beam(m, (X, s * Y, z0 + 0.8), (X / 3, s * Y, z1 - 0.4), 0.42)
        for y in (-Y / 3, Y / 3):
            beam(m, (s * X, y, z0 + 0.5), (s * X, y, z1), 0.55)
        beam(m, (s * X, -Y, z0 + 0.8), (s * X, Y, z0 + 0.8), 0.6), beam(m, (s * X, -Y, z1 - 0.3), (s * X, Y, z1 - 0.3), 0.6)
        beam(m, (s * X, -Y, z0 + 0.8), (s * X, -Y / 3, z1 - 0.4), 0.42), beam(m, (s * X, Y, z0 + 0.8), (s * X, Y / 3, z1 - 0.4), 0.42)
        opening(m, (0, s * (Y + 0.02), z0 + 2.6), 1.2, 2.0, 0 if s < 0 else 180, n=5, lit=s < 0)
        opening(m, (s * (X + 0.02), 0, z0 + 2.6), 1.1, 2.0, 90 * s, n=5)
        v = [(s * (X - 0.1), -Y, z1), (s * (X - 0.1), Y, z1), (s * (X - 0.1), 0, z1 + 6.2)]
        m.mesh("Ivory", v, [(0, 1, 2) if s > 0 else (2, 1, 0)])
        beam(m, (s * X, 0, z1), (s * X, 0, z1 + 5.6), 0.5)
    bloom(m, (0, -Y - 0.5, z0 + 2.0), (1.6, 0.5, 0.7), 6, 6, 0.7, 0.55, HYDRANGEA, seed=4)
    for s in (-1, 1):
        bloom(m, (s * 4.4, -d - 0.9, 0), (1.3, 0.8, 1.5), 7, 6, 0.8, 0.6, (BLUES, WHITES)[s > 0], seed=7 + s)
    gable(m, -w - o, w + o, -d - o, d + o, z1, 6.4, 1.3)
    # the axle and the bearing of the wheel, a launder of wood that leads the water to it
    ax, ay, az = AXLE
    m.cylinder("WoodDark", (-w + 1.5, ay, az + 1.0), (ax - 1.6, ay, az + 1.0), 0.5, sides=8)
    m.box(STONE, (ax - 2.2, ay, az / 2 - 2.0), (1.5, 2.6, az + 6.0), skip="d")
    m.box(TRIM, (ax - 2.2, ay, az + 1.2), (1.9, 3.0, 0.8))
    solid(m, (ax - 2.2, ay, az / 2 - 1.6), (1.6, 2.7, az + 6.6))
    solid(m, (ax, ay, az + 0.6), (2.4, 9.0, 9.0))
    solid(m, (ax, ay, az + 0.6), (2.4, 12.4, 5.0))
    # what it drives: two stones under a hopper, a great wheel of brass on the wall
    m.lathe(STONE, [(2.6, 0), (2.6, 1.5), (0, 1.5)], (2.4, 3.2, 0.1), 16, smooth=20)
    m.lathe(TRIM, [(2.3, 1.6), (2.3, 2.5), (0, 2.5)], (2.4, 3.2, 0.1), 16, smooth=20)
    m.lathe("WoodLight", [(0.5, 3.1), (1.7, 5.0), (1.7, 5.3)], (2.4, 3.2, 0.1), 4, smooth=10)
    m.cylinder("WoodDark", (2.4, 3.2, 2.5), (2.4, 3.2, h), 0.28, sides=6, caps=False)
    m.ring(BRASS, (-w + 1.6, ay, az + 1.0), 2.3, [(-0.16, -0.2), (0.16, -0.2), (0.16, 0.2), (-0.16, 0.2)], (1, 0, 0), 20)
    for i in range(3):
        g = math.radians(60 * i)
        beam(m, (-w + 1.6, ay - 2.2 * math.cos(g), az + 1 - 2.2 * math.sin(g)), (-w + 1.6, ay + 2.2 * math.cos(g), az + 1 + 2.2 * math.sin(g)), 0.24)
    solid(m, (2.4, 3.2, 1.4), (4.4, 4.4, 2.8))
    lamp_hang(m, -1.4, -3.0, 6.9), lamp_hang(m, -1.4, 4.6, 6.9)
    for x, y in ((3.9, -4.6), (4.6, -3.0), (4.2, -5.9)):  # sacks of flour
        m.ball("Paint", (x, y, 0.9), 1.0, 8, 6, (1, 0.85, 1.1), colour="#e9dcc0")
    solid(m, (4.3, -4.5, 0.9), (2.6, 4.2, 1.9))
    m.fold({"CopperMetal": BRASS, "EnamelTeal": "#2f7577"})
    m.save(ao=0.5, reach=6, preview=[((-34, -34, 15), (0, 0, 9), 34), ((0, -19, 5), (0, 4, 4), 50)])

    def simple(f):
        f.box("WhiteAshlar", (0, 0, h / 2), (2 * w, 2 * d, h), skip="td")
        f.box("Ivory", (0, 0, (z0 + z1) / 2), (2 * (w + o), 2 * (d + o), z1 - z0), skip="t")
        for s in (-1, 1):
            a, b = w + o + 1.2, d + o + 1.2
            f.mesh(ROOF, [(-a, s * b, z1 - 0.9), (a, s * b, z1 - 0.9), (a, 0, z1 + 6.4), (-a, 0, z1 + 6.4)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)])
            f.mesh("Ivory", [(s * (w + o), -d - o, z1), (s * (w + o), d + o, z1), (s * (w + o), 0, z1 + 6.2)], [(0, 1, 2) if s > 0 else (2, 1, 0)])
            f.box("GlassDark", (0, s * (d + o + 0.05), z0 + 4), (2.4, 0.1, 3.4))
        f.lathe("WoodDark", [(6.4, -1.0), (6.4, 1.0), (4.6, 1.0), (4.6, -1.0), (6.4, -1.0)], (ax, ay, az + 1.0), 12, axis=(1, 0, 0), smooth=10)
    far("WaterMill", simple)


def mill_wheel():
    """Turns in the plane x-z around its origin, like the sails; the game lays it on the axle."""
    m = Model("MillWheel")
    R, W = 6.4, 2.0
    for y in (-W / 2, W / 2):
        for r, t in ((R - 0.3, 0.34), (R - 1.9, 0.24)):
            band(m, r, [("WoodDark", [(t, -0.16), (t, 0.16), (-t, 0.16), (-t, -0.16), (t, -0.16)])], circle(24), matrix=Matrix.Translation((0, y, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X"), ao=False)
        for i in range(8):
            g = math.radians(i * 45 + 11)
            c, s = math.cos(g), math.sin(g)
            beam(m, (c * 0.6, y, s * 0.6), (c * (R - 0.3), y, s * (R - 0.3)), 0.24, 0.4)
    for i in range(16):  # the blades, a little hollow, wet ones darker
        g = math.radians(i * 22.5)
        q = Matrix.Rotation(-g, 4, "Y") @ Matrix.Translation((R - 1.05, 0, 0)) @ Matrix.Rotation(math.radians(18), 4, "Y")
        cube(m, "WoodLight", q, (2.0, W, 0.16), ao=False)
    m.lathe(BRASS, [(0, -1.5), (0.7, -1.3), (0.9, -0.7), (0.9, 0.7), (0.7, 1.3), (0, 1.5)], (0, 0, 0), 10, axis=(0, 1, 0), smooth=40, ao=False)
    m.save(ao=0.3, reach=3, ground=None, preview=[((-12, -18, 5), (0, 0, 0), 34)])


# --- the workshops ------------------------------------------------------------------------------------------------------------------------

def shed(m, w, d, h, rise, back=True):
    """A hall of timber open to the front and the sides: 2w wide, 2d deep, h to the eaves."""
    m.box(TRIM, (0, 0, -0.9), (2 * w + 3, 2 * d + 3, 2.1), skip="d")
    slab(m, "StonePaving", -w - 1.4, w + 1.4, -d - 1.4, d + 1.4, 0.15, 0.17, skip="dlrfb")
    solid(m, (0, 0, -0.9), (2 * w + 3, 2 * d + 3, 2.1))
    for i, x in enumerate((-w, 0, w)):
        post(m, x, -d, 0, h, 0.9, [(s, 0) for s in (-1, 1) if abs(x + s * 2.6) <= w])
        if not back:
            post(m, x, d, 0, h, 0.9, [(s, 0) for s in (-1, 1) if abs(x + s * 2.6) <= w])
    for y in (-d, d):
        beam(m, (-w - 1.2, y, h + 0.3), (w + 1.2, y, h + 0.3), 0.8, 1.0)
    for x in (-w, 0, w):  # trusses
        beam(m, (x, -d + 0.2, h + 1.0), (x, d - 0.2, h + 1.0), 0.6, 0.7)
        beam(m, (x, 0, h + 1.0), (x, 0, h + rise), 0.45)
        for s in (-1, 1):
            beam(m, (x, s * d * 0.5, h + 1.0), (x, 0, h + rise * 0.72), 0.34)
    if back:
        slab(m, "WhiteAshlar", -w, w, d - 0.9, d, 0, h, skip="td")
        solid(m, (0, d - 0.45, h / 2), (2 * w, 0.9, h))
        for s in (-1, 1):
            m.box(TRIM, (s * (w - 0.2), d - 0.45, h / 2), (1.6, 1.5, h), skip="td")
    gable(m, -w, w, -d, d, h + 1.5, rise, 1.8)


def lamp_hang(m, x, y, z, r=0.55):
    m.cylinder(BRASS, (x, y, z), (x, y, z + 2.2), 0.06, sides=4, caps=False, ao=False)
    m.lathe("LampLit", [(r * 0.5, -0.5), (r, 0), (r * 0.6, 0.5)], (x, y, z - 0.3), 8, smooth=60, ao=False)
    m.lathe(BRASS, [(r * 1.5, 0.2), (r * 0.5, 0.7), (0.1, 1.0)], (x, y, z - 0.2), 8, smooth=30, ao=False)


def works_shed():
    """The smiths of Chimney Row: a hearth under a tall chimney, an anvil, and the orb they temper, which hangs in its own pull."""
    m = Model("WorksShed")
    w, d, h = 10.0, 6.5, 9.0
    shed(m, w, d, h, 5.6)
    # the hearth and its chimney stand through the back wall
    x = -5.2
    wall(m, "WhiteAshlar", x - 3.0, x + 3.0, d - 3.4, d + 1.8, 0, 7.6, skip="d")
    solid(m, (x, d - 0.8, 3.8), (6.0, 5.2, 7.6))
    m.mesh("LampLit", [(x - 1.8, d - 3.46, 1.9), (x + 1.8, d - 3.46, 1.9), (x + 1.8, d - 3.46, 3.9), (x, d - 3.46, 5.3), (x - 1.8, d - 3.46, 3.9)], [(0, 1, 2, 3, 4)], ao=False)
    arch_strip(m, TRIM, (x, d - 3.4, 1.6), 1.9, 2.0, [(0, 0.05), (0, 0.5), (0.7, 0.55), (0.9, 0)], 0, rise=1.8)
    m.box(TRIM, (x, d - 4.0, 1.5), (5.0, 1.6, 0.5))
    m.box("WhiteAshlar", (x, d + 0.4, 14.4), (2.9, 2.5, 13.8), skip="td")
    for z in (9.0, 20.2):
        m.box(BRASS, (x, d + 0.4, z), (3.2, 2.8, 0.4), skip="td", ao=False)
    m.box(TRIM, (x, d + 0.4, 21.5), (3.9, 3.5, 0.8))
    for s in (-1, 1):
        m.lathe("CopperMetal", [(0.75, 0), (0.6, 1.6), (0.75, 1.9)], (x + s * 0.8, d + 0.4, 21.8), 8, smooth=40, ao=False)
    solid(m, (x, d + 0.4, 15), (3.2, 2.8, 15))
    # the bench along the wall, an anvil on its block, a trough
    m.box("WoodLight", (4.4, d - 2.0, 2.6), (8.0, 2.2, 0.35))
    for a in (0.9, 7.9):
        m.box("WoodDark", (a, d - 2.0, 1.25), (0.5, 1.9, 2.5), skip="td")
    solid(m, (4.4, d - 2.0, 1.4), (8.0, 2.2, 2.8))
    for i, (a, c) in enumerate(((1.6, "#a9763f"), (3.0, "#2f7577"), (4.6, "#8e9698"), (6.0, "#c0934a"), (7.3, "#5b3720"))):
        m.box("Paint", (a, d - 1.9, 3.1), (0.8, 0.9, 0.5 + 0.2 * (i % 3)), 20 * i, colour=c, ao=False)
    for i in range(7):  # tools on the wall
        m.box("Paint", (1.4 + i * 1.0, d - 1.0, 6.0 - 0.3 * (i % 2)), (0.18, 0.12, 1.8 + 0.4 * (i % 3)), colour=("#5b3720", "#8e9698")[i % 2], ao=False)
    m.cylinder("WoodDark", (-1.0, 0.6, 0.1), (-1.0, 0.6, 1.6), 0.9, sides=10)
    m.box("Paint", (-1.0, 0.6, 2.0), (2.6, 0.9, 0.7), colour="#4b5256"), m.box("Paint", (-1.0, 0.6, 1.65), (1.3, 0.7, 0.4), colour="#4b5256")
    solid(m, (-1.0, 0.6, 1.2), (2.4, 1.6, 2.4))
    # the orb over its cradle: rings of brass around a light that weighs nothing
    c = (5.6, -1.4, 4.9)
    m.lathe(STONE, [(2.0, 0), (2.0, 0.6), (1.5, 0.9), (1.1, 1.8), (1.5, 2.2), (0, 2.2)], (c[0], c[1], 0.1), 12, smooth=30)
    m.ball("GlowTeal", c, 1.15, 14, 9, ao=False)
    orbit(m, c, 1.75, 0.3, 0.45, 24, 60, 22, stone=IVORY), orbit(m, c, 2.3, 0.22, 0.35, 50, 200, 24, stone=IVORY)
    solid(m, (c[0], c[1], 3.0), (3.6, 3.6, 6.0))
    for a in (-6.5, 2.6):
        lamp_hang(m, a, -2.0, 6.9)
    for s in (-1, 1):
        bloom(m, (s * (w + 0.4), -d - 0.9, 0), (1.2, 0.9, 1.4), 7, 5, 0.8, 0.55, (BLUES, HYDRANGEA)[s > 0], seed=3 + s)
    pennant(m, (0, -d - 0.5, h - 0.2), 2.6, 5.4, 0, off=0.3)
    m.fold({"EnamelTeal": "#2f7577", "CopperMetal": BRASS})
    m.save(ao=0.5, reach=6, preview=[((-22, -34, 14), (0, 0, 8), 36), ((3, -15, 5), (0, 3, 4.4), 56)])
    far("WorksShed", lambda f: shed_far(f, w, d, h + 1.5, 5.6, (x, d + 0.4)))


def shed_far(f, w, d, h, rise, chimney=None, glow=True):
    for s in (-1, 1):
        a, b = w + 1.7, d + 1.7
        f.mesh(ROOF, [(-a, s * b, h - 1.4), (a, s * b, h - 1.4), (a, 0, h + rise), (-a, 0, h + rise)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)])
        f.mesh("WoodDark", [(-a, s * b, h - 1.6), (a, s * b, h - 1.6), (a, 0, h + rise - 0.3), (-a, 0, h + rise - 0.3)], [(3, 2, 1, 0) if s < 0 else (0, 1, 2, 3)])
        for x in (-w, 0, w):
            f.box("WoodDark", (x, s * d, h / 2), (1.1, 1.1, h), skip="td")
    f.box("WhiteAshlar", (0, d, h / 2), (2 * w, 0.9, h), skip="td") if chimney else None
    f.box(TRIM, (0, 0, -0.5), (2 * w + 3, 2 * d + 3, 1.3), skip="d")
    if chimney:
        f.box("WhiteAshlar", (*chimney, 11), (3.4, 3.0, 22), skip="d")
        f.box("LampLit", (chimney[0], d - 3.4, 3.2), (3.4, 0.2, 3.0), skip="btdlr")


def cable_works():
    """The riggers of the SkyLines: a great wheel in a frame of timber, drums of rope, a length of cable that is being spliced."""
    m = Model("CableWorks")
    w, d, h = 10.0, 6.5, 10.5
    shed(m, w, d, h, 5.0, back=False)
    # the wheel stands across the hall, half out of the floor
    R, c = 5.2, (-2.5, 1.2, 5.9)
    band(m, R, [(BRASS, [(0.55, -0.5), (0.2, -0.16), (0.2, 0.16), (0.55, 0.5)]), ("WoodDark", [(0.55, 0.5), (-0.35, 0.5), (-0.35, -0.5), (0.55, -0.5)])], circle(32), matrix=Matrix.Translation(c) @ Matrix.Rotation(math.pi / 2, 4, "X"), ao=False)
    for i in range(6):
        g = math.radians(i * 60 + 30)
        beam(m, (c[0] + math.cos(g) * 0.6, c[1], c[2] + math.sin(g) * 0.6), (c[0] + math.cos(g) * (R - 0.3), c[1], c[2] + math.sin(g) * (R - 0.3)), 0.36, 0.6)
    m.lathe(BRASS, [(0, -1.6), (0.7, -1.4), (1.0, -0.6), (1.0, 0.6), (0.7, 1.4), (0, 1.6)], c, 12, axis=(0, 1, 0), smooth=40, ao=False)
    for s in (-1, 1):  # its bearings
        for t in (-1, 1):
            beam(m, (c[0] + t * 3.4, c[1] + s * 1.5, 0.1), (c[0], c[1] + s * 1.5, c[2] + 0.4), 0.7)
        solid(m, (c[0], c[1] + s * 1.5, 3.0), (4.4, 0.9, 6.0))
    solid(m, (c[0], c[1], c[2] - 0.2), (9.8, 1.2, 9.4))
    for x0, x1, z in ((c[0], w + 1.0, c[2] + R + 0.4), (c[0], w + 1.0, c[2] - R - 0.2)):  # the cable that runs over it
        rod(m, (x0, c[1], max(0.5, z)), (x1, c[1], max(0.5, z)), 0.16, 5, "WoodDark")
    # drums of cable
    for x, y, r, lying in ((6.4, 3.0, 1.9, False), (7.4, -2.4, 1.5, False), (-8.0, 3.6, 1.6, True)):
        ax = (0, 0, 1) if lying else (0, 1, 0)
        at = (x, y, 1.3) if lying else (x, y, r + 0.15)
        for s in (-1, 1):
            o = tuple(Vector(at) + Vector(ax) * s * 1.15)
            m.lathe("WoodLight", [(0, -0.15), (r, -0.15), (r, 0.15), (0, 0.15)], o, 14, axis=ax, smooth=20)
        m.lathe("Paint", [(r * 0.8, -1.0), (r * 0.84, 0), (r * 0.8, 1.0)], at, 14, axis=ax, smooth=40, colour="#4a4038")
        m.lathe(BRASS, [(0, -1.5), (0.35, -1.5), (0.35, 1.5), (0, 1.5)], at, 8, axis=ax, smooth=30, ao=False)
        solid(m, (x, y, r), (2.0 * r, 2.6 if not lying else 2 * r, 2.0 * r if not lying else 2.8))
    # the trestles with the splice between them, trolleys that wait on a rail
    for x in (1.4, 6.2):
        for s in (-1, 1):
            beam(m, (x - 0.5 * s, -4.0, 0.1), (x + 0.5 * s, -4.0, 3.3), 0.3)
    rod(m, (0.2, -4.0, 3.4), (7.6, -4.0, 3.4), 0.3, 7, "WoodDark")
    for i in range(5):
        m.lathe(BRASS, [(0.42, -0.14), (0.46, 0), (0.42, 0.14)], (1.9 + i * 0.95, -4.0, 3.4), 8, axis=(1, 0, 0), smooth=30, ao=False)
    solid(m, (3.9, -4.0, 1.7), (6.2, 1.0, 3.4))
    for i in range(3):
        x = -8.4 + i * 2.1
        rod(m, (x, -d + 0.1, h - 0.3), (x, -d + 0.1, h - 1.6), 0.08, 4)
        orbit(m, (x, -d + 0.1, h - 2.3), 0.7, 0.16, 0.26, 90, 90, 14, stone=IVORY)
    for a in (-6.0, 5.0):
        lamp_hang(m, a, -2.4, 7.6)
    for s in (-1, 1):
        bloom(m, (s * (w + 0.4), d + 0.8, 0), (1.2, 0.9, 1.4), 7, 5, 0.8, 0.55, (WHITES, BLUES)[s > 0], seed=13 + s)
        pennant(m, (s * w * 0.5, -d - 0.5, h - 0.1), 2.2, 4.4, 0, off=0.3)
    m.fold({"EnamelTeal": "#2f7577", "CopperMetal": BRASS})
    m.save(ao=0.5, reach=6, preview=[((-22, -34, 14), (0, 0, 8), 36), ((6, -17, 6), (-1, 2, 5), 56)])

    def simple(f):
        shed_far(f, w, d, h + 1.5, 5.0)
        f.lathe("WoodDark", [(5.6, -0.5), (5.6, 0.5), (4.6, 0.5), (4.6, -0.5), (5.6, -0.5)], c, 14, axis=(0, 1, 0), smooth=10)
    far("CableWorks", simple)


# --- the glass house of the herb gardens ---------------------------------------------------------------------------------------------------

def garden_house():
    """A small barrel of glass over beds of herbs (V03 GARDEN), open at both ends, with a basin in its middle."""
    m = Model("GardenHouse")
    w, d, h = 20.0, 28.0, 17.0
    half, rise, ys = hall(m, w, d, h, 7.4, 3, fans=(True, True), n=10, purlins=(2, 4, 5, 6, 8), buttress=False)
    m.box(TRIM, (0, 0, -0.9), (w + 2, d + 2, 2.0), skip="d")
    slab(m, "StonePaving", -w / 2 - 0.8, w / 2 + 0.8, -d / 2 - 0.8, d / 2 + 0.8, 0.1, 0.13, skip="dlrfb")
    solid(m, (0, 0, -0.9), (w + 2, d + 2, 2.0))
    for s in (-1, 1):
        for k, y in enumerate((-7.6, 7.6)):
            x = s * 6.0
            m.box(STONE, (x, y, 0.9), (3.4, 8.6, 1.7), skip="d")
            m.box(TRIM, (x, y, 1.8), (3.8, 9.0, 0.3))
            solid(m, (x, y, 1.0), (3.6, 8.8, 2.0))
            for i in range(4):
                bloom(m, (x + 0.3 * (i % 2), y - 3.1 + i * 2.05, 1.9), (1.3, 1.0, 1.3 + 0.5 * (i % 2)), 8, 3 if i % 2 else 6, 0.8, 0.55, (HYDRANGEA, BLUES, WHITES)[(i + k) % 3], seed=i * 7 + k + s)
        m.lathe(STONE, [(1.5, 0), (1.8, 1.4), (1.9, 1.7), (1.6, 1.7)], (s * 6.2, 0, 0.1), 10, smooth=40)
        bloom(m, (s * 6.2, 0, 1.6), (1.6, 1.6, 2.6), 13, 4, 1.0, 0.6, WHITES, seed=31 + s)
        solid(m, (s * 6.2, 0, 1.4), (3.0, 3.0, 2.8))
        for y in (-9, 0, 9):
            vines(m, (s * 4.6, y - 2.6, 13.4), (s * 4.6, y + 2.6, 13.4), 3.2, 1.8, 2.4, seed=5 + y)
            rod(m, (s * 4.6, y - 3.4, 13.5), (s * 4.6, y + 3.4, 13.5), 0.1)
    # the basin: still water, and a small orbit that turns the light of the day
    m.lathe(TRIM, [(2.9, 0), (2.9, 1.3), (2.5, 1.5), (2.4, 1.0), (0, 1.0)], (0, 0, 0.1), 16, smooth=30)
    m.lathe("Water", [(2.45, 1.25), (0, 1.25)], (0, 0, 0.1), 16)
    m.lathe(IVORY, [(0.5, 1.0), (0.35, 2.6), (0.7, 3.0), (0, 3.1)], (0, 0, 0.1), 8, smooth=40)
    m.ball("GlowTeal", (0, 0, 4.2), 0.55, 10, 7, ao=False)
    orbit(m, (0, 0, 4.2), 1.2, 0.18, 0.28, 24, 40, 18, stone=IVORY)
    solid_drum(m, 2.8, -0.2, 1.6, boxes=2)
    solid(m, (0, 0, 3.0), (1.4, 1.4, 3.4))
    m.fold()
    m.save(ao=0.5, reach=6, preview=[((-24, -38, 15), (0, 0, 7), 34), ((0, -19, 5), (0, 2, 5), 56)])

    def simple(f):
        hall_far(f, w, d, h, 7.4, 3)
        f.box(TRIM, (0, 0, -0.5), (w + 2, d + 2, 1.2), skip="d")
    far("GardenHouse", simple)


# --- the sign of the wind ---------------------------------------------------------------------------------------------------------------------

MAST = 36.0


def wind_mast():
    """A slim mast on a round step with a seat around it; the game hangs the streamers at its head and turns them."""
    m = Model("WindMast")
    m.lathe(TRIM, [(5.2, -3), (5.2, 0.35), (4.8, 0.5), (0, 0.5)], (0, 0, 0), 20, smooth=20)
    m.lathe(STONE, [(3.0, 0.5), (2.8, 1.7), (3.1, 1.9), (3.1, 2.2), (1.8, 2.4)], (0, 0, 0), 16, smooth=25)
    m.lathe(IVORY, [(1.5, 2.3), (1.1, 5), (0.75, 18), (0.5, MAST - 1.2)], (0, 0, 0), 10, smooth=50)
    for z, r in ((5.2, 1.35), (12, 1.15), (19, 0.98), (26, 0.86)):
        m.lathe(BRASS, [(r - 0.3, z - 0.3), (r, z - 0.2), (r, z + 0.2), (r - 0.3, z + 0.3)], (0, 0, 0), 10, smooth=40, ao=False)
    orbit(m, (0, 0, 22.5), 3.0, 0.4, 0.6, 22, 40, 28, stone=IVORY)
    for a in (40, 160, 280):
        p = polar(2.9, a)
        rod(m, (0, 0, 20.5), (p.x, p.y, 22.5 - 1.1 * math.cos(math.radians(a - 40))), 0.09)
    m.lathe(BRASS, [(0.55, MAST - 1.3), (0.8, MAST - 0.9), (0.35, MAST - 0.5), (0.3, MAST + 3.6), (0.75, MAST + 4.2), (0.25, MAST + 5.0), (0, MAST + 7.0)], (0, 0, 0), 8, smooth=50, ao=False)
    for i, a in enumerate((20, 95, 200, 275)):
        p = polar(4.3, a)
        bloom(m, (p.x, p.y, 0.3), (1.0, 0.8, 1.2), 6, 6, 0.75, 0.55, (HYDRANGEA, WHITES, BLUES, HYDRANGEA)[i], seed=i + 2)
    solid_drum(m, 5.0, -2.5, 0.5, boxes=3)
    solid_drum(m, 3.0, 0.4, 2.2, boxes=3)
    solid(m, (0, 0, MAST / 2), (1.8, 1.8, MAST))
    m.save(ao=0.5, reach=5, preview=[((-20, -46, 16), (0, 0, 19), 34)])
    far("WindMast", lambda f: (f.lathe(TRIM, [(5.2, -1), (5.0, 0.5), (3.0, 0.6), (3.0, 2.2), (1.2, 2.4), (0.5, MAST)], (0, 0, 0), 6, smooth=40), f.lathe(BRASS, [(0.8, MAST - 1), (0.7, MAST + 4), (0, MAST + 7)], (0, 0, 0), 5), orbit(f, (0, 0, 22.5), 3.0, 0.5, 0.7, 22, 40, 10)))


def wind_streamer():
    """Three long tails of cloth on one swivel, drawn out along +x; the game turns them around the mast and lets them lift and fall."""
    m = Model("WindStreamer")
    for k, (z, long_, wide, colour) in enumerate(((2.6, 15.0, 1.5, "#1f7f83"), (0.9, 12.5, 1.3, "#f3ead6"), (-0.7, 10.0, 1.1, "#d9a94a"))):
        n = 9
        rows = []
        for i in range(n + 1):
            t = i / n
            bend = 0.9 * math.sin(t * 6.2 + k * 1.7) * t
            sag = z - 2.2 * t * t + 0.7 * math.sin(t * 5.0 + k) * t
            half = wide * (1 - 0.72 * t)
            rows.append([(0.35 + long_ * t, bend, sag + half), (0.35 + long_ * t, bend + 0.14, sag), (0.35 + long_ * t, bend, sag - half)])
        look = lambda i, j, c=colour: c
        skin(m, rows, look, smooth=70, ao=False), skin(m, rows, look, smooth=70, ao=False, flip=True)
    m.lathe(BRASS, [(0.45, -2.2), (0.6, -1.8), (0.45, -1.4), (0.42, 3.8), (0.6, 4.1), (0.4, 4.5)], (0, 0, 0), 8, smooth=40, ao=False)
    m.save(ao=0.2, reach=3, ground=None, preview=[((4, -26, 3), (7, 0, 1), 32)])

# --- the yard of the dyers -----------------------------------------------------------------------------------------------------------------

DYES = ("#2f8f92", "#c8643c", "#d9a42e", "#7d5bb0", "#b8476b", "#3f6fae")


def cloth(m, x0, x1, y, z, drop, colour, seed=0, hem="#f3ead6"):
    """A length of cloth over a line: hangs on both sides, a little in the wind, with a light hem."""
    for side, long_ in ((-1, drop), (1, drop * 0.7)):
        rows = []
        for i in range(5):
            t = i / 4
            rows.append([(x0 + (x1 - x0) * j / 4, y + side * (0.12 + 0.25 * t) + 0.3 * math.sin(j * 1.7 + seed + t * 2.2) * t, z - long_ * t) for j in range(5)])
        look = lambda i, j: hem if i == 3 else colour
        skin(m, rows, look, smooth=70, ao=False), skin(m, rows, look, smooth=70, ao=False, flip=True)


def dye_yard():
    """The tanners and dyers on their terrace: six round vats, each in its colour, and lengths of cloth that dry over them."""
    m = Model("DyeYard")
    w, d = 13.0, 8.0
    m.box(TRIM, (0, 0, -0.9), (2 * w, 2 * d, 2.0), skip="d")
    slab(m, "StonePaving", -w + 0.5, w - 0.5, -d + 0.5, d - 0.5, 0.1, 0.13, skip="dlrfb")
    solid(m, (0, 0, -0.9), (2 * w, 2 * d, 2.0))
    for i, (x, y, r) in enumerate(((-9.0, -3.4, 2.5), (-3.2, -4.2, 2.2), (2.6, -3.4, 2.6), (8.9, -4.0, 2.4), (-6.2, 2.0, 2.2), (6.2, 1.8, 2.3))):
        m.lathe(STONE, [(r + 0.5, 0), (r + 0.5, 1.1), (r + 0.7, 1.3), (r + 0.7, 1.7), (r, 1.7), (r - 0.1, 1.1)], (x, y, 0.1), 16, smooth=25)
        ridge(m, r + 0.52, 0.7, 0.18, (x, y, 0.1), 16, 0.1)
        m.lathe("Paint", [(r - 0.02, 1.28), (0, 1.28)], (x, y, 0.1), 16, smooth=60, ao=False, colour=DYES[i])
        solid_drum(m, r + 0.6, -0.2, 1.8, (x, y), boxes=2)
        if i % 2 == 0:  # the pole one stirs with
            m.cylinder("WoodLight", (x - 0.4, y + 0.3, 1.2), (x + 1.4, y - r * 0.8, 5.4), 0.14, sides=6)
    h = 11.0
    for s in (-1, 1):  # two frames of timber with cloth over their rails
        y = s * 0.6 + (5.2 if s > 0 else -0.9)
        for x in (-11.4, 0.0, 11.4):
            post(m, x, y, 0, h + 1.2, 0.7)
            m.lathe(BRASS, [(0.3, 0), (0.5, 0.5), (0.2, 1.0), (0, 2.0)], (x, y, h + 1.2), 6, smooth=50, ao=False)
        beam(m, (-12.6, y, h), (12.6, y, h), 0.45, 0.6)
        solid(m, (0, y, h + 0.1), (25.2, 0.8, 0.9))
        n = 5
        for i in range(n):
            x0 = -10.8 + i * 4.5
            if s < 0 and i == 2:
                continue
            cloth(m, x0, x0 + 3.5, y, h + 0.25, 5.2 + 1.2 * ((i * 3 + (s > 0)) % 3) * 0.5, DYES[(i * 2 + (s > 0)) % 6], i + s)
    beam(m, (-11.4, -1.5, h + 0.7), (-11.4, 5.8, h + 0.7), 0.4, 0.5), beam(m, (11.4, -1.5, h + 0.7), (11.4, 5.8, h + 0.7), 0.4, 0.5)
    m.box("WoodLight", (0.0, 2.9, 2.5), (4.6, 1.8, 0.3))  # the table with the folded bales
    for x in (-1.9, 1.9):
        m.box("WoodDark", (x, 2.9, 1.2), (0.4, 1.5, 2.4), skip="td")
    for i, c in enumerate((1, 0, 3)):
        m.box("Paint", (-1.4 + i * 1.4, 2.9, 2.95), (1.1, 1.3, 0.6), 6 * i - 5, colour=DYES[c], ao=False), m.box("Paint", (-1.3 + i * 1.4, 2.95, 3.5), (1.0, 1.2, 0.5), 9 - 8 * i, colour=DYES[(c + 2) % 6], ao=False)
    solid(m, (0, 2.9, 1.8), (4.6, 1.8, 3.6))
    for s in (-1, 1):
        bloom(m, (s * (w - 1.2), -d + 1.0, 0.1), (1.1, 0.8, 1.3), 7, 6, 0.8, 0.55, (WHITES, HYDRANGEA)[s > 0], seed=21 + s)
    m.fold()
    m.save(ao=0.5, reach=5, preview=[((-20, -32, 15), (0, 0, 5), 38)])

    def simple(f):
        f.box(TRIM, (0, 0, -0.5), (2 * w, 2 * d, 1.3), skip="d")
        for i, (x, y) in enumerate(((-9.0, -3.4), (-3.2, -4.2), (2.6, -3.4), (8.9, -4.0), (-6.2, 2.0), (6.2, 1.8))):
            f.lathe(STONE, [(3.0, 0), (3.0, 1.7), (2.3, 1.7)], (x, y, 0.1), 8, smooth=20)
            f.lathe("Paint", [(2.4, 1.6), (0, 1.6)], (x, y, 0.1), 8, ao=False, colour=DYES[i])
        for s in (-1, 1):
            y = s * 0.6 + (5.2 if s > 0 else -0.9)
            f.box("WoodDark", (0, y, h), (25, 0.6, 0.7))
            for x in (-11.4, 0, 11.4):
                f.box("WoodDark", (x, y, h / 2), (0.9, 0.9, h + 2), skip="d")
            for i in range(5):
                x0 = -10.8 + i * 4.5
                f.box("Paint", (x0 + 1.75, y, h - 2.6), (3.5, 0.3, 5.4), colour=DYES[(i * 2 + (s > 0)) % 6], ao=False)
    far("DyeYard", simple)


if __name__ == "__main__":
    main({"WaterMill": water_mill, "MillWheel": mill_wheel, "WorksShed": works_shed, "CableWorks": cable_works, "GardenHouse": garden_house, "WindMast": wind_mast, "WindStreamer": wind_streamer, "DyeYard": dye_yard})
