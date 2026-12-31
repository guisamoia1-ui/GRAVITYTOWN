"""street_kit: what stands in the streets (boards 04-LANDMARKS ARRIVAL and DEPARTURE, 05-LIFE): the gate, the market stalls, tables,
masts, lamps, planters and the pergola. `blend.sh street_kit [MarketStallA ...] [MarketSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

WOOD_, WOOD, CLOTH = "WoodLight", "#94683f", "#e9dcc2"
RED, ORANGE, YELLOW, GREEN, PURPLE, CRUST = "#c8402f", "#ee9331", "#f1c64a", "#86b04a", "#7d4b93", "#c98a45"


def stand(x, y=0.0, z=0.0, yaw=0.0):
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")


# --- goods: heaps and pieces in Paint, some twenty triangles each -------------------------------------------------------------------

def lump(m, p, r, colour, squash=1.0, seed=0):
    """A fruit: a ball of 5 x 3 with a light top."""
    o = m.ball("Paint", tuple(p), r, 5, 3, (1, 1, squash), ao=False)
    c = rgb(colour)
    o.data.transform(Matrix.Translation(p) @ Matrix.Rotation(seed * 1.7, 4, "Z") @ Matrix.Translation(-Vector(p)))
    m.tint(o, lambda q: tuple(min(1, v * (0.62 + 0.5 * (q.z - p[2] + r) / (2 * r))) for v in c))
    return o


def heap(m, at, wide, deep, high, colour, n, r, seed=1, squash=0.9):
    """A pile: a mound with pieces on it."""
    rnd = random.Random(seed)
    tones = (colour,) if isinstance(colour, str) else colour
    c = rgb(tones[0])
    o = m.lathe("Paint", [(1.0, 0), (0.86, high * 0.55), (0.45, high * 0.92), (0, high)], (0, 0, 0), 7, smooth=80, ao=False)
    o.data.transform(Matrix.Translation(at) @ Matrix.Diagonal((wide / 2, deep / 2, 1, 1)))
    m.tint(o, lambda q: tuple(v * 0.62 for v in c))
    for i in range(n):
        g, k = i * 2.39996 + seed, math.sqrt((i + 0.4) / n) * 0.86
        p = Vector((math.cos(g) * k * wide / 2, math.sin(g) * k * deep / 2, high * (1 - k * k * 0.8))) + Vector(at)
        lump(m, p, r * rnd.uniform(0.88, 1.12), tones[i % len(tones)], squash, i)


def crate(m, at, wide, deep, high, colour, n=7, r=0.24, seed=1, lean=14, squash=0.9):
    """An open box of wood that leans to the buyer, with a heap in it."""
    first = len(m.objects)
    m.box(WOOD_, (0, 0, high / 2), (wide, deep, high), skip="td", ao=False)
    m.box("Paint", (0, 0, high * 0.93), (wide * 0.94, deep * 0.94, 0.02), skip="dlrfb", colour=WOOD, ao=False)
    heap(m, (0, 0, high * 0.85), wide * 0.95, deep * 0.95, high * 0.62, colour, n, r, seed, squash)
    grouped(m, Matrix.Translation(at) @ Matrix.Rotation(math.radians(lean), 4, "X"), first)


def loaf(m, at, long_, r, colour=CRUST, yaw=0):
    o = m.lathe("Paint", [(0, 0), (r * 0.8, long_ * 0.16), (r, long_ * 0.5), (r * 0.8, long_ * 0.84), (0, long_)], (-long_ / 2, 0, 0), 4, axis=(1, 0, 0), smooth=80, ao=False)
    o.data.transform(Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))
    c = rgb(colour)
    m.tint(o, lambda q: tuple(min(1, v * (0.7 + 0.42 * (q.z - at[2] + r) / (2 * r))) for v in c))


def fish(m, at, long_, colour, yaw=0):
    """A flat fish on ice."""
    L, w = long_ / 2, long_ * 0.17
    v = [(-L, 0, 0.03), (-L * 0.4, -w, 0.03), (L * 0.35, -w * 0.7, 0.04), (L * 0.7, 0, 0.05), (L * 0.35, w * 0.7, 0.04), (-L * 0.4, w, 0.03), (-L * 0.2, 0, w * 0.9), (L, -w, 0.04), (L, w, 0.04)]
    f = [(0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 5, 6), (5, 0, 6), (3, 7, 8)]
    o = m.mesh("Paint", v, f, smooth=80, ao=False)
    c = rgb(colour)
    m.tint(o, lambda q: tuple(min(1, k * (0.75 + 0.6 * q.z / w)) for k in c))
    o.data.transform(Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))


def bottle(m, at, r, high, colour):
    o = m.lathe("Paint", [(r, 0), (r, high * 0.5), (r * 0.35, high * 0.72), (r * 0.35, high)], at, 6, smooth=60, ao=False)
    c = rgb(colour)
    m.tint(o, lambda q: tuple(min(1, v * (0.7 + 0.5 * (q.z - at[2]) / high)) for v in c))


def hanging(m, p, long_=0.9, r=0.34):
    """A little lantern on its chain."""
    x, y, z = p
    rod(m, (x, y, z), (x, y, z - long_), 0.04, 3)
    m.lathe(BRASS, [(r * 1.25, -long_ - 0.18), (r * 0.5, -long_ + 0.12), (0, -long_ + 0.25)], p, 6, smooth=30, ao=False)
    m.lathe("LampLit", [(0, -long_ - r * 2.6), (r * 0.75, -long_ - r * 2.2), (r, -long_ - r * 1.3), (r * 0.8, -long_ - 0.18)], p, 6, smooth=60, ao=False)


# --- the stall: 7 wide, 5 deep, its canopy 7.9 x 6.6; the buyer stands at y < -2 ------------------------------------------------------

def stall(name, canvas, goods, seed=1):
    m = Model(name)
    post = [(-3.2, -2.0, 7.5), (3.2, -2.0, 7.5), (-3.2, 2.1, 9.3), (3.2, 2.1, 9.3)]
    for x, y, h in post:
        m.box(WOOD_, (x, y, h / 2), (0.42, 0.42, h), skip="td", ao=False)
        m.box(BRASS, (x, y, 0.3), (0.56, 0.56, 0.6), skip="d", ao=False)
    for y, h in ((-2.0, 7.3), (2.1, 9.1)):
        m.box(WOOD_, (0, y, h), (7.6, 0.34, 0.42), skip="d", ao=False)
    for x in (-3.2, 3.2):  # rafters and braces
        m.sweep(WOOD_, [(x, -3.5, 6.75), (x, 2.7, 9.45)], [(-0.16, -0.18), (0.16, -0.18), (0.16, 0.18), (-0.16, 0.18)], caps=True, ao=False)
        for a, b in (((x, -2.0, 5.7), (x * 0.68, -2.0, 7.2)),):
            m.sweep(WOOD_, [a, b], [(-0.13, -0.13), (0.13, -0.13), (0.13, 0.13), (-0.13, 0.13)], caps=False, ao=False)
    awning(m, (0, 2.95, 9.95), 7.9, 6.6, 2.9, 0, canvas)
    for o in m.objects[-2:]:  # the two iron arms of the awning are the posts here
        m.objects.remove(o)
        bpy.data.objects.remove(o)
    m.box(BRASS, (0, 2.95, 9.95), (8.0, 0.2, 0.2), skip="b", ao=False)
    # counter: planks in front, a cloth with a golden hem, a board to lay goods on
    for x0, x1 in ((-3.3, -1.12), (-1.08, 1.08), (1.12, 3.3)):
        slab(m, WOOD_, x0, x1, -2.0, -1.9, 0.25, 2.6, skip="td")
    slab(m, "Paint", -3.35, 3.35, -1.9, 0.2, 0.0, 2.6, skip="tf", colour=WOOD, ao=False)
    slab(m, WOOD_, -3.6, 3.6, -2.45, 0.35, 2.6, 2.85, skip="", ao=False)
    v = [(-1.5, -2.5, 2.88), (1.5, -2.5, 2.88), (1.5, -2.52, 1.4), (0, -2.52, 0.75), (-1.5, -2.52, 1.4)]
    m.mesh("Paint", v, [(4, 3, 2, 1, 0)], colour=TEAL if canvas.endswith("Teal") else "#a5552c", ao=False)
    crest(m, (0, -2.56, 1.95), 0.55, n=9)
    slab(m, WOOD_, -3.0, 3.0, 1.5, 2.3, 3.9, 4.1, ao=False)  # shelf at the back
    slab(m, WOOD_, -3.0, 3.0, 1.5, 2.3, 5.9, 6.1, ao=False)
    for x in (-1.9, 1.9):
        hanging(m, (x, -1.95, 7.1), 0.55)
    goods(m)
    solid(m, (0, -1.0, 1.42), (7.0, 2.8, 2.84))
    solid(m, (0, 1.95, 4.0), (6.6, 0.9, 8.0))
    solid(m, (0, 0.0, 8.5), (7.9, 6.0, 0.5))
    m.fold({"CopperMetal": BRASS})
    m.save(ao=0.45, reach=5, preview=[((-9, -16, 7.5), (0, -0.4, 4.2), 32)])
    HAS_FAR = canvas.endswith("Teal")

    def simple(f):
        for x, y, h in post:
            f.box("Paint", (x, y, h / 2), (0.5, 0.5, h), skip="td", colour=WOOD)
        slab(f, "Paint", -3.5, 3.5, -2.4, 0.3, 0, 2.8, skip="d", colour=WOOD)
        for i in range(8):
            a, b = -3.95 + 7.9 * i / 8, -3.95 + 7.9 * (i + 1) / 8
            c = ("#2f8f96" if HAS_FAR else "#bd6a35") if i % 2 == 0 else "#f3ead8"
            v = [(a, 2.95, 9.95), (b, 2.95, 9.95), (b, -3.65, 7.05), (a, -3.65, 7.05), (a, -3.65, 6.4), (b, -3.65, 6.4)]
            f.mesh("Paint", v, [(3, 2, 1, 0), (4, 5, 2, 3), (0, 1, 2, 3)], colour=c, ao=False)
    far(name, simple, reach=5)


def goods_a(m):
    """Fruit and bread."""
    for i, (x, c, r) in enumerate(((-2.7, (RED, "#d8563c"), 0.25), (-1.15, (ORANGE, "#f2a94a"), 0.27), (0.4, (GREEN, "#a6c65a"), 0.25), (1.75, (PURPLE, "#935fa8"), 0.2))):
        crate(m, (x, -1.35, 2.98), 1.35, 1.5, 0.6, c, 4, r * 1.2, i + 1)
    m.lathe(WOOD_, [(0.55, 0), (0.72, 0.45), (0.6, 0.45)], (2.95, -1.4, 2.85), 7, smooth=30, ao=False)
    for i in range(4):
        loaf(m, (2.95 + (i - 1.5) * 0.24, -1.4 + 0.1 * (i % 2), 3.4 + 0.12 * (i % 2)), 1.3, 0.2, yaw=70 + i * 13)
    for i in range(4):
        loaf(m, (-2.3 + i * 0.62, 1.9, 4.3), 0.95, 0.24, yaw=80 + i * 7)
    for x, c in ((1.1, YELLOW), (2.3, RED)):
        heap(m, (x, 1.9, 4.1), 1.1, 0.7, 0.55, c, 1, 0.26, 4)
    for i in range(4):
        bottle(m, (-2.2 + i * 1.4, 1.9, 6.1), 0.24, 1.0, (GREEN, "#c9713a", "#e9d7a8")[i % 3])
    crate(m, (-2.1, -3.0, 0.0), 1.7, 1.2, 1.1, (YELLOW, GREEN), 4, 0.36, 7, lean=0)


def goods_b(m):
    """Flowers, and lanterns of coloured glass."""
    for i, x in enumerate((-2.8, -1.55, -0.3)):
        m.lathe(BRASS if i % 2 else "WhiteStone", [(0.42, 0), (0.55, 0.8), (0.45, 0.8)], (x, -1.4, 2.85), 7, smooth=30, ao=False)
        bloom(m, (x, -1.4, 3.6), (0.62, 0.62, 0.95), 6, 7, 0.55, 0.42, (HYDRANGEA, WHITES, BLUES)[i], seed=i + 2)
    for i, (x, c) in enumerate(((0.95, "#3aa6ab"), (1.95, "#e5a43b"), (2.95, "#7f9fe0"))):
        m.lathe("Paint", [(0.3, 0), (0.46, 0.3), (0.46, 0.7), (0.22, 1.05)], (x, -1.35, 2.98), 7, smooth=60, ao=False, colour=c)
        m.lathe(BRASS, [(0.36, 0), (0.3, 0.14)], (x, -1.35, 2.85), 7, ao=False)
        m.lathe(BRASS, [(0.28, 1.03), (0.12, 1.25), (0, 1.5)], (x, -1.35, 2.98), 7, ao=False)
    for i in range(5):
        x = -2.4 + i * 1.2
        bottle(m, (x, 1.9, 6.1), 0.28, 1.2, ("#3aa6ab", "#e5a43b", "#7f9fe0", "#c96a8b")[i % 4])
        bottle(m, (x + 0.4, 1.8, 4.1), 0.32, 0.9, ("#7f9fe0", "#58b37f", "#e5a43b")[i % 3])
    hanging(m, (0, -1.95, 7.1), 0.8, 0.42)
    for s, t in ((-1, HYDRANGEA), (1, WHITES)):
        m.lathe(WOOD_, [(0.75, 0), (0.9, 1.1), (0.75, 1.1)], (s * 2.6, -3.2, 0), 8, smooth=30, ao=False)
        bloom(m, (s * 2.6, -3.2, 1.0), (1.0, 0.95, 1.4), 8, 8, 0.75, 0.6, t, seed=8 + s)
    wisteria(m, (-3.9, -3.6, 6.9), (-1.4, -3.6, 6.9), 2.0, 0.9, 0.8, seed=3)


def goods_c(m):
    """Fish on ice, bread, spices."""
    slab(m, "Paint", -3.3, 0.35, -2.2, -0.3, 2.85, 3.25, skip="d", colour="#dfeef2", ao=False)
    for i in range(6):
        fish(m, (-2.75 + (i % 3) * 1.15, -1.75 + (i // 3) * 0.85, 3.27), 1.25, ("#8fb4c4", "#d98a7c", "#a9b8c9")[i % 3], 78 + i * 5)
    for i, c in enumerate((YELLOW, "#c9542f", "#8a9a3c")):  # spices in bowls
        m.lathe("Paint", [(0.3, 0), (0.52, 0.35)], (0.95 + i * 0.95, -1.75, 2.85), 7, smooth=40, ao=False, colour=CLOTH)
        m.lathe("Paint", [(0.5, 0.33), (0, 0.85)], (0.95 + i * 0.95, -1.75, 2.85), 7, smooth=40, ao=False, colour=c)
    crate(m, (1.9, -0.7, 2.95), 2.4, 1.0, 0.45, CRUST, 1, 0.3, 2, lean=8, squash=0.6)
    for i in range(4):
        loaf(m, (1.1 + i * 0.55, -0.72, 3.65), 0.95, 0.24, yaw=84 + i * 6)
    for i in range(5):
        bottle(m, (-2.4 + i * 1.2, 1.9, 4.1), 0.34, 0.8, ("#c9713a", CLOTH, "#6f8f45")[i % 3])
        loaf(m, (-2.3 + i * 1.15, 1.9, 6.32), 0.9, 0.24, "#b8763a", 70 + i * 9)
    for i in range(3):  # fish that hang from the beam
        fish(m, (0, 0, 0), 1.3, "#9db7c2", 0)
        m.objects[-1].data.transform(Matrix.Translation((-0.9 + i * 0.9, -2.2, 6.3)) @ Matrix.Rotation(math.radians(90), 4, "Y") @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.lathe(WOOD_, [(0.8, 0), (0.95, 1.0), (0.8, 2.0)], (2.5, -3.25, 0), 8, smooth=40, ao=False)
    ridge(m, 0.9, 0.5, 0.12, (2.5, -3.25, 0), 8, 0.05), ridge(m, 0.9, 1.5, 0.12, (2.5, -3.25, 0), 8, 0.05)
    heap(m, (2.5, -3.25, 1.95), 1.5, 1.5, 0.5, "#9fb7c1", 4, 0.3, 5, 0.6)


# --- table, mast, lamp, planters ------------------------------------------------------------------------------------------------------

def table():
    m = Model("StreetTable")
    m.lathe(TRIM, [(1.35, 2.55), (1.45, 2.65), (1.45, 2.8), (0, 2.8)], (0, 0, 0), 14, smooth=20)
    m.lathe(BRASS, [(0.85, 0), (0.7, 0.18), (0.16, 0.4), (0.13, 2.55)], (0, 0, 0), 8, smooth=40, ao=False)
    ridge(m, 1.43, 2.6, 0.07, sides=14, out=0.03)
    rod(m, (0, 0, 2.8), (0, 0, 8.7), 0.09, 5)
    k, n = 3.6, 8  # the parasol: eight fields in teal and white over a hem
    for i in range(n):
        a, b = polar(k, i * 45, 7.0), polar(k, i * 45 + 45, 7.0)
        a2, b2, top = Vector((a.x, a.y, 6.6)), Vector((b.x, b.y, 6.6)), Vector((0, 0, 8.5))
        mid = [a.lerp(top, 0.5) + Vector((0, 0, 0.22)), b.lerp(top, 0.5) + Vector((0, 0, 0.22))]
        v = [a, b, mid[1], mid[0], top, a2, b2]
        c = TEAL_LIGHT if i % 2 else "#f5edda"
        m.mesh("Paint", v, [(0, 1, 2, 3), (3, 2, 4), (5, 6, 1, 0)], colour=c, ao=False, smooth=50)
        m.mesh("Paint", v, [(3, 2, 1, 0), (4, 2, 3), (0, 1, 6, 5)], colour="#2c7f86" if i % 2 else "#d5cbb6", ao=False, smooth=50)
    m.lathe(BRASS, [(0.22, 8.45), (0.3, 8.7), (0.1, 8.9), (0, 9.5)], (0, 0, 0), 6, smooth=40, ao=False)
    for a in (20, 140, 260):  # three chairs of brass with a seat of wood
        q = around(a, 2.75) @ Matrix.Rotation(math.radians(180), 4, "Z")
        cube(m, WOOD_, q @ Matrix.Translation((0, 0, 1.6)), (1.35, 1.35, 0.18), ao=False)
        for x, y, z in ((-0.55, -0.55, 1.5), (0.55, -0.55, 1.5), (-0.55, 0.55, 3.5), (0.55, 0.55, 3.5)):
            rod(m, q @ Vector((x * 1.1, y * 1.1, 0)), q @ Vector((x, y, z)), 0.07, 4)
        cube(m, WOOD_, q @ Matrix.Translation((0, 0.58, 3.1)), (1.3, 0.12, 0.8), ao=False)
    m.lathe("Paint", [(0.2, 0), (0.28, 0.4), (0.2, 0.4)], (0.1, -0.5, 2.8), 6, colour="#f5edda", ao=False)
    bloom(m, (0.1, -0.5, 3.1), (0.3, 0.3, 0.45), 3, 4, 0.3, 0.28, HYDRANGEA, seed=4)
    bottle(m, (-0.5, 0.4, 2.8), 0.12, 0.6, "#c9713a")
    solid(m, (0, 0, 1.4), (2.7, 2.7, 2.8))
    m.save(ao=0.45, reach=4, preview=[((-6, -13, 7.5), (0, 0, 4.2), 32)])


def mast():
    m = Model("BannerMast")
    m.box(TRIM, (0, 0, 0.35), (2.3, 2.3, 0.7), bevel=0.12, skip="d")
    m.box(STONE, (0, 0, 1.35), (1.5, 1.5, 1.3), skip="td")
    m.box(TRIM, (0, 0, 2.1), (1.9, 1.9, 0.3))
    m.lathe(BRASS, [(0.5, 2.25), (0.3, 2.9), (0.2, 3.2), (0.15, 15.0), (0.34, 15.3), (0.16, 15.7)], (0, 0, 0), 6, smooth=50, ao=False)
    m.ball(BRASS, (0, 0, 16.6), 0.5, 6, 4, ao=False)
    for lean, to, r in ((28, 40, 1.35), (-34, 70, 1.05)):
        band(m, r, [(BRASS, [(0.09, -0.12), (0.09, 0.12), (-0.09, 0.12), (-0.09, -0.12), (0.09, -0.12)])], circle(12), matrix=tilt((0, 0, 16.6), lean, to), ao=False)
    m.lathe(BRASS, [(0.14, 17.0), (0, 18.2)], (0, 0, 0), 5, ao=False)
    m.cylinder(BRASS, (0, 0, 14.2), (3.6, 0, 14.2), 0.11, sides=4, caps=False, ao=False)
    m.ball(BRASS, (3.7, 0, 14.2), 0.24, 5, 3, ao=False)
    rod(m, (0.1, 0, 15.2), (2.6, 0, 14.25), 0.05, 3)
    first = len(m.objects)
    pennant(m, (0, 0, 0), 2.9, 7.6, 0, off=0.0, bar=False, both=True, wave=0.3)
    grouped(m, Matrix.Translation((1.95, 0, 14.05)), first)
    solid(m, (0, 0, 1.1), (2.0, 2.0, 2.2))
    solid(m, (0, 0, 9), (0.6, 0.6, 14))
    m.save(ao=0.4, reach=4, preview=[((-12, -27, 9), (0.5, 0, 9), 32)])


def lamp():
    m = Model("OrbitLamp")
    m.box(TRIM, (0, 0, 0.35), (1.5, 1.5, 0.7), bevel=0.12, skip="d")
    m.lathe(BRASS, [(0.52, 0.7), (0.5, 1.1), (0.26, 1.5), (0.2, 2.3), (0.27, 2.45), (0.16, 2.7), (0.12, 7.2), (0.34, 7.5), (0.5, 7.9), (0.2, 7.95)], (0, 0, 0), 6, smooth=45, ao=False)
    m.lathe("LampLit", [(0.24, 7.95), (0.6, 8.25), (0.72, 8.65), (0.6, 9.05), (0.2, 9.35)], (0, 0, 0), 9, smooth=80, ao=False)
    m.lathe(BRASS, [(0.36, 9.25), (0.22, 9.5), (0.08, 9.65), (0, 10.3)], (0, 0, 0), 5, smooth=40, ao=False)
    for lean, to, r in ((22, 50, 1.25), (24, 235, 1.05)):
        band(m, r, [(BRASS, [(0.07, -0.1), (0.07, 0.1), (-0.07, 0.1), (-0.07, -0.1), (0.07, -0.1)])], circle(12), matrix=tilt((0, 0, 8.65), lean, to), ao=False)
        m.ball(BRASS, tuple(tilt((0, 0, 8.65), lean, to) @ polar(r, 200)), 0.19, 5, 3, ao=False)
    solid(m, (0, 0, 5), (0.9, 0.9, 10))
    m.save(ao=0.4, reach=4, preview=[((-7, -16, 6.5), (0, 0, 5.4), 34)])


def planter():
    """The small pot of the streets, in the place of the old wooden tub: 1.6 in radius, 2.3 high, a shrub on it."""
    m = Model("Planter")
    m.lathe(TRIM, [(1.15, 0), (1.15, 0.3), (0.85, 0.5), (1.15, 0.9), (1.42, 1.5), (1.45, 1.9)], (0, 0, 0), 12, smooth=40)
    m.lathe(TRIM, [(1.45, 1.9), (1.62, 1.95), (1.62, 2.3), (1.35, 2.3), (1.3, 2.1), (0, 2.1)], (0, 0, 0), 12, smooth=25)
    ridge(m, 1.42, 1.55, 0.1, sides=12, out=0.08)
    m.lathe("Paint", [(1.3, 2.1), (1.15, 2.9), (0.6, 3.5), (0, 3.65)], (0, 0, 0), 7, smooth=80, ao=False, colour="#33591f")
    bloom(m, (0, 0, 2.1), (1.45, 1.45, 1.85), 13, 9, 0.85, 0.62, HYDRANGEA[:2] + WHITES[:1], seed=6)
    solid(m, (0, 0, 1.15), (2.9, 2.9, 2.3))
    m.save(ao=0.45, reach=4, preview=[((-5, -9.5, 5.5), (0, 0, 1.9), 34)])


def planter_long():
    m = Model("PlanterLong")
    slab(m, TRIM, -4.5, 4.5, -1.5, 1.5, 0, 0.45, skip="d")
    slab(m, STONE, -4.2, 4.2, -1.2, 1.2, 0.45, 1.85, skip="td", ao=False)
    slab(m, BRASS, -4.27, 4.27, -1.27, 1.27, 1.45, 1.62, skip="td", ao=False)
    slab(m, TRIM, -4.5, 4.5, -1.5, 1.5, 1.85, 2.3, skip="t")
    slab(m, TRIM, -4.5, 4.5, -1.5, 1.5, 2.29, 2.3, skip="dlrfb", ao=False)
    for x in (-3.0, 0, 3.0):
        lamp_box(m, stand(x, -1.2, 1.0), 0.7, 0.5)
    for i, x in enumerate((-3.0, -1.0, 1.0, 3.0)):
        bloom(m, (x, 0, 2.2), (1.35, 1.25, 1.6 if i % 2 else 1.9), 11, 8, 0.95, 0.75, (HYDRANGEA, WHITES, BLUES, HYDRANGEA)[i], seed=i * 3 + 1)
    wisteria(m, (-4.0, -1.5, 2.4), (4.0, -1.5, 2.4), 1.8, 1.9, 1.1, seed=4, green=0.9)
    solid(m, (0, 0, 1.15), (9, 3, 2.3))
    m.save(ao=0.45, reach=4, preview=[((-8, -14, 7), (0, 0, 1.8), 34)])


def planter_round():
    m = Model("PlanterRound")
    m.lathe(TRIM, [(1.5, 0), (1.5, 0.35), (1.15, 0.6), (1.5, 0.95), (2.15, 1.5), (2.4, 2.1)], (0, 0, 0), 14, smooth=40)
    m.lathe(TRIM, [(2.4, 2.1), (2.6, 2.15), (2.6, 2.5), (2.2, 2.5), (2.1, 2.3), (0, 2.3)], (0, 0, 0), 14, smooth=25)
    ridge(m, 1.95, 1.35, 0.1, sides=14, out=0.1), ridge(m, 1.2, 0.62, 0.1, sides=14, out=0.08)
    m.lathe("Paint", [(2.1, 2.3), (1.7, 3.2), (0.9, 3.9), (0, 4.1)], (0, 0, 0), 7, smooth=80, ao=False, colour="#33591f")
    bloom(m, (0, 0, 2.3), (2.1, 2.1, 2.2), 18, 15, 1.1, 0.85, HYDRANGEA + WHITES[:1], seed=3)
    for i in range(3):
        o = wisteria(m, (-0.9, 0, 0), (0.9, 0, 0), 1.7, 1.0, 1.0, seed=i + 2, green=0.9)
        o.data.transform(around(i * 120 + 250, 2.5, 2.4))
    solid_drum(m, 2.4, 0, 2.5, boxes=2)
    m.save(ao=0.45, reach=4, preview=[((-6, -11, 6.5), (0, 0, 2.2), 34)])


def planter_cypress():
    m = Model("PlanterCypress")
    m.box(TRIM, (0, 0, 0.25), (3.3, 3.3, 0.5), skip="d")
    m.box(STONE, (0, 0, 1.2), (2.9, 2.9, 1.5), skip="td", ao=False)
    m.box(BRASS, (0, 0, 1.65), (3.0, 3.0, 0.16), skip="td", ao=False)
    m.box(TRIM, (0, 0, 2.15), (3.3, 3.3, 0.45), bevel=0.08)
    lamp_box(m, stand(0, -1.45, 1.05), 0.6, 0.55)
    bloom(m, (0, 0, 2.2), (1.5, 1.5, 0.9), 9, 8, 0.8, 0.6, WHITES + HYDRANGEA[:1], seed=5)
    cypress(m, (0, 0, 2.2), 12.5, 1.55, seed=2, count=44)
    m.fold()
    solid(m, (0, 0, 1.2), (3.3, 3.3, 2.4))
    m.save(ao=0.45, reach=4, preview=[((-9, -21, 9), (0, 0, 7), 32)])


def garden_arch():
    """A pergola 8 wide (posts at x +-3.55), 5 deep, 8 clear; blossom hangs at its sides and stays above the heads."""
    m = Model("GardenArch")
    for s in (-1, 1):
        for y in (-1.9, 1.9):
            m.box(TRIM, (s * 3.55, y, 0.5), (1.25, 1.25, 1.0), skip="d")
            m.box(STONE, (s * 3.55, y, 4.0), (0.85, 0.85, 6.0), skip="td", ao=False)
            m.box(BRASS, (s * 3.55, y, 1.15), (0.98, 0.98, 0.26), skip="td", ao=False)
            m.box(TRIM, (s * 3.55, y, 7.2), (1.2, 1.2, 0.5))
        m.box(STONE, (s * 3.55, 0, 7.75), (0.8, 5.0, 0.6))
        for z in (2.6, 5.4):
            m.box(BRASS, (s * 3.55, 0, z), (0.12, 3.0, 0.14), skip="fb", ao=False)
        for y in (-0.75, 0, 0.75):
            m.box(BRASS, (s * 3.55, y, 4.3), (0.1, 0.1, 5.8), skip="td", ao=False)
    for y in (-1.9, 1.9):
        arch_strip(m, STONE, (0, y, 0), 3.1, 7.9, [(0, -0.35), (0, 0.35), (0.6, 0.35), (0.6, -0.35)], 0, n=8, rise=2.4, feet=False)
        arch_strip(m, STONE, (0, y, 0), 3.1, 7.9, [(0.6, 0.35), (0.6, -0.35), (0, -0.35)], 0, n=8, rise=2.4, feet=False)
    pts = m.arch_points(3.4, 7.95, "round", 8, 2.75)[2:-2]
    for x, z in pts[::1]:
        m.box(WOOD_, (x, 0, z + 0.1), (0.26, 5.2, 0.3), ao=False)
    crowns = [(x, z) for x, z in pts]
    for i, (x, z) in enumerate(crowns[::2]):
        bloom(m, (x, 0, z + 0.1), (1.2, 2.3, 1.1), 9, 4, 1.0, 0.6, LILAC, seed=i + 5)
    for s in (-1, 1):
        for y in (-2.45, 2.45):
            wisteria(m, (s * 4.2, y, 8.3), (s * 2.4, y, 9.6), 3.6, 0.75, 0.9, 0 if y < 0 else 180, seed=7 + s)
        o = wisteria(m, (-2.2, 0, 0), (2.2, 0, 0), 4.8, 1.2, 1.1, seed=9)
        o.data.transform(stand(s * 4.05, 0, 8.3, 90 * s))
        solid(m, (s * 3.55, 0, 4.0), (0.9, 5.0, 8.0))
    wisteria(m, (-2.0, -2.35, 10.2), (2.0, -2.35, 10.2), 1.9, 0.9, 0.9, seed=15)
    wisteria(m, (-2.0, 2.35, 10.2), (2.0, 2.35, 10.2), 1.9, 0.9, 0.9, 180, seed=16)
    m.save(ao=0.45, reach=5, preview=[((-9, -20, 6.5), (0, 0, 5.4), 32)])


# --- the triumphal arch at the entrance of a street: 30 wide, 26 high, opening 16 x 18 ------------------------------------------------

def gate():
    m = Model("ArchGate")
    D = 3.0  # half its depth
    half, spring = 8.0, 10.0
    for s in (-1, 1):  # two pylons, the outer one a step lower and set back
        x0, x1 = sorted((s * 8.0, s * 13.4))
        wall(m, STONE, x0, x1, -D, D, 1.6, 21.5, "td" + ("r" if s < 0 else "l"), 5)
        x0, x1 = sorted((s * 13.4, s * 15.0))
        wall(m, IVORY, x0, x1, -D + 0.6, D - 0.6, 1.6, 16.8, "d" + ("r" if s < 0 else "l"), 5)
        slab(m, TRIM, x0 - (0 if s > 0 else 0.0), x1, -D + 0.3, D - 0.3, 16.6, 17.3, skip="d")
        m.box(TRIM, (s * 11.6, 0, 0.8), (6.8, D * 2 + 0.9, 1.6), skip="d", bevel=0.12)
        for z, h in ((2.0, 0.4), (15.4, 0.4), (20.6, 0.35)):
            m.box(BRASS, (s * 10.7, 0, z), (5.65, D * 2 + 0.28, h), skip="td", ao=False)
        for x in (8.75, 12.65):  # corner strips of the pylon
            for y in (-D - 0.12, D + 0.12):
                m.box(TRIM, (s * x, y, 11.3), (1.3, 0.4, 18.0), skip="td", ao=False)
        m.box(TRIM, (s * 10.7, 0, 22.0), (6.4, D * 2 + 1.0, 1.0))
        m.box(STONE, (s * 10.7, 0, 22.9), (4.6, D * 2 - 0.6, 0.9), skip="d")
        m.box(TRIM, (s * 10.7, 0, 23.5), (5.0, D * 2 - 0.2, 0.4))
        m.lathe(BRASS, [(0.9, 0), (1.1, 0.5), (0.45, 1.0), (0.2, 1.4), (0, 2.6)], (s * 10.7, 0, 23.6), 8, smooth=40, ao=False)
        for y, yaw in ((-D - 0.3, 0), (D + 0.3, 180)):
            pennant(m, (s * 10.7, y, 14.4), 2.7, 9.0, yaw, off=0.35)
            lamp_box(m, stand(s * 10.7, y * 1.0 + (0.25 if y < 0 else -0.25), 3.9, yaw), 1.0, 1.5)
            m.box(TRIM, (s * 12.6, y * 1.55, 0.95), (4.2, 1.9, 1.9), skip="d")
            bloom(m, (s * 12.6, y * 1.55, 1.8), (2.1, 1.0, 1.6), 11, 9, 1.0, 0.8, HYDRANGEA if s > 0 else BLUES, seed=int(yaw) + 3 + s)
        for i in range(2):
            wisteria(m, (s * 14.6 - 1.2 * s, (-D + 0.2) * (1 - 2 * i), 17.4), (s * 15.0, (-D + 0.2) * (1 - 2 * i), 17.4), 5.0, 0.9, 1.1, 180 * i, seed=8 + i, green=0.5)
        solid(m, (s * 11.5, 0, 10.7), (7.0, D * 2, 21.4))
    # the arch between them, a soffit with ribs, the beam above
    m.arch_wall(IVORY, (0, 0, 0), 16.0, 20.4, half - 0.02, spring, D * 2 - 0.8, "round", 0, 14)
    for yaw in (0, 180):
        arch_strip(m, TRIM, (0, 0, 0), half - 0.45, spring, [(0, D - 1.0), (0, D + 0.15), (1.1, D + 0.25), (1.5, D - 0.4)], yaw, n=14)
        arch_strip(m, BRASS, (0, 0, 0), half + 0.72, spring, [(0, D - 0.3), (0.05, D + 0.42), (0.35, D + 0.42), (0.4, D - 0.3)], yaw, n=14, ao=False)
        f = place((0, 0, 0), yaw)
        cube(m, TRIM, f @ Matrix.Translation((0, -D - 0.1, 18.6)), (2.0, 1.2, 2.6), bevel=0.2)
        cube(m, BRASS, f @ Matrix.Translation((0, -D - 0.75, 18.6)), (0.9, 0.2, 1.5), skip="b", ao=False)
    crownline(m, [(-8.1, -D + 0.3, 19.9), (8.1, -D + 0.3, 19.9)], 1.0, False), crownline(m, [(8.1, D - 0.3, 19.9), (-8.1, D - 0.3, 19.9)], 1.0, False)
    slab(m, TRIM, -8.1, 8.1, -D + 0.1, D - 0.1, 20.7, 20.9, skip="dlrfb")
    solid(m, (0, 0, 19.7), (16, D * 2, 2.6))
    for s in (-1, 1):
        solid(m, (s * 6.9, 0, 16.9), (2.6, D * 2, 3.2))
    # over it the sign of the city as a thing: rings of ivory and brass around a globe of light
    c = (0, 0, 23.3)
    m.lathe(TRIM, [(2.2, 20.8), (1.9, 21.3), (0.9, 21.6), (0.7, 22.2)], (0, 0, 0), 10, smooth=40)
    m.ball("GlowTeal", c, 1.0, 10, 7, ao=False)
    band(m, 2.45, [(IVORY, [(0.3, -0.35), (0.3, 0.35)]), (BRASS, [(0.3, 0.35), (-0.15, 0.4)]), (IVORY, [(-0.15, 0.4), (-0.15, -0.4)]), (BRASS, [(-0.15, -0.4), (0.3, -0.35)])], circle(24), matrix=Matrix.Translation(c) @ Matrix.Rotation(math.pi / 2, 4, "X"), ao=False)
    band(m, 3.3, [(BRASS, [(0.13, -0.16), (0.13, 0.16), (-0.13, 0.16), (-0.13, -0.16), (0.13, -0.16)])], circle(24), matrix=tilt(c, 20, 250), ao=False)
    m.lathe(BRASS, [(0.3, 25.7), (0.35, 26.0), (0.12, 26.3), (0, 27.4)], (0, 0, 0), 6, smooth=40, ao=False)
    m.fold()
    m.save(ao=0.5, reach=8, preview=[((-22, -46, 9), (0, 0, 12.5), 30), ((-3, -16, 5), (3, 2, 13), 24)])

    def simple(f):
        for s in (-1, 1):
            f.box(STONE, (s * 10.7, 0, 11.3), (5.4, 6, 22.6), skip="d")
            f.box(TRIM, (s * 14.2, 0, 8.6), (1.8, 5, 17.2), skip="d")
            for yaw in (0, 180):
                p = stand(0, 0, 0, yaw) @ Matrix.Translation((s * 10.7, -3.3, 9.8))
                cube(f, "Paint", p, (2.7, 0.2, 8.6), skip="btd")
                f.objects[-1]["gt_hex"] = TEAL
        f.arch_wall(IVORY, (0, 0, 0), 16, 20.8, 7.6, 10, 5.4, "round", 0, 6)
        band(f, 2.45, [(BRASS, [(0.4, -0.4), (0.4, 0.4), (-0.3, 0), (0.4, -0.4)])], circle(8), matrix=Matrix.Translation(c) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    far("ArchGate", simple)


def market_sheet():
    q = stand
    show("MarketSheet", [("ArchGate", q(6, 30)), ("MarketStallA", q(-20, 8, 0, 55)), ("MarketStallC", q(-14, 20, 0, 40)), ("MarketStallB", q(30, 16, 0, -40)), ("StreetTable", q(14, 6)), ("StreetTable", q(21, 1, 0, 70)),
         ("OrbitLamp", q(-6, 6)), ("OrbitLamp", q(22, 22)), ("BannerMast", q(-26, -2, 0, 0)), ("PlanterLong", q(4, -4)), ("PlanterRound", q(-12, 1)), ("PlanterCypress", q(-10, 28)), ("PlanterCypress", q(23, 28)), ("GardenArch", q(34, 2, 0, -35))],
         [((-4, -34, 9), (3, 14, 6), 26)], [(-8, 9, 0), (5, 14, 0), (16, 14, 0), (-14, 13, 0)], floor=True, size=(1200, 750))


if __name__ == "__main__":
    main({"MarketStallA": lambda: stall("MarketStallA", "CanvasStripeTeal", goods_a), "MarketStallB": lambda: stall("MarketStallB", "CanvasStripeTeal", goods_b), "MarketStallC": lambda: stall("MarketStallC", "CanvasStripeCopper", goods_c),
          "StreetTable": table, "BannerMast": mast, "OrbitLamp": lamp, "Planter": planter, "PlanterLong": planter_long, "PlanterRound": planter_round, "PlanterCypress": planter_cypress, "GardenArch": garden_arch, "ArchGate": gate}, {"MarketSheet": market_sheet})
