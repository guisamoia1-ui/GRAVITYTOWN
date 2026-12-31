"""The town houses and shops of the market streets, VA1..VA8."""
from houses_lib import *


def VA1():
    """The corner tower: a fruit shop under a roof garden, held by a square tower with a domed roof."""
    h = House("VA1", "Ivory", PINK, 1)
    # the low house: two storeys, x -7.5..1.7; the tower: three storeys, x 1.7..7.5
    h.mass(-7.5, 1.7, 0, 14, 0, 9.6, f=[h.shop(-3.0, 3.5, "fruit", -2.9, sign="fruit", side=-1)],
           l=[win(-3.4, 2.6, 1.0, 3.2, box=True), win(3.2, 2.6, 1.0, 3.2)], b=[door(-1.6, 1.7, 5.6, colour="#8a5a34"), win(2.4, 2.8, 0.9, 3.0)], r=None)
    h.mass(-7.5, 1.7, 0, 14, 9.6, 16.6, f=[*pair(-2.6, 1.7), *pair(1.9, 1.7)],
           l=[win(-4.3, 1.6, 0.95, 3.2, shut="#4b8d92"), win(0, 1.6, 0.95, 3.2, shut="#4b8d92", lit=True), win(4.3, 1.6, 0.95, 3.2, shut="#4b8d92")],
           b=[win(-2, 1.6, 0.95, 3.2), win(2, 1.6, 0.95, 3.2, lit=True)], r=None)
    h.belt(-7.5, 1.7, 0, 14, 9.4, "blf", far=True)
    h.crowning(-7.5, 1.7, 0, 14, 16.2, "blf")
    h.foot(-7.5, 7.5, 0, 14)
    # the roof garden
    z = 17.1
    h.deck(-7.5, 7.5, 0, 14, z)
    h.parapet([(7.5, 6.6, z), (7.5, 14, z), (-7.5, 14, z), (-7.5, 0, z), (1.7, 0, z)], 2.3, closed=False)
    h.pergola(-6.6, 0.4, 7.4, 13.0, z, 6.6, 2, 6)
    h.trough(-3.2, 1.35, z, 6.4, 1.1, 1.5, PINK)
    h.cypress(5.9, 12.4, z, 7.6, 1.1)
    # the tower
    x0, x1, y0, y1 = 1.7, 7.5, 0, 6.6
    h.mass(x0, x1, y0, y1, 0, 9.6, f=[door(0, 1.6, 5.8, colour="#1f6a70", lamp=0)], r=[win(0.4, 2.6, 0.95, 3.3, box=True)], l=None, b=None)
    h.mass(x0, x1, 6.6, 14, 0, 16.6, f=None, l=None, r=[win(-1.8, 2.8, 0.9, 3.0), win(1.8, 2.8, 0.9, 3.0), win(-1.8, 11.3, 0.95, 3.2, box=True), win(1.8, 11.3, 0.95, 3.2)], b=[win(0, 2.8, 0.9, 3.0), win(0, 11.3, 0.95, 3.2)])
    h.mass(x0, x1, y0, y1, 9.6, 17.1, f=[french(0, 0.5, 1.15, 4.4)], r=[win(0, 1.6, 0.95, 3.4)], l=None, b=None)
    h.mass(x0, x1, y0, y1, 17.1, 25.4, f=pair(0, 2.6, 0.8, 3.4, lit=True), r=pair(0, 2.6, 0.8, 3.4), l=pair(0, 2.6, 0.8, 3.4), b=[door(0, 1.3, 4.9, step=False, lamp=0, colour="#8a5a34")])
    h.belt(x0, x1, 0, 14, 9.4, "frb")
    h.belt(x0, x1, y0, y1, 17.2, size=0.6, out=0.35, far=True)
    h.crowning(x0, x1, 6.6, 14, 16.2, "rb")
    h.crowning(x0, x1, y0, y1, 25.2, size=1.1)
    h.hip(x0, x1, y0, y1, 26.3, 5.4, 0.9, "convex")
    h.balcony(4.6, 0, 10.0, 4.8, 2.0, style="stone", flowers=PINK)
    h.lamp(place((1.7, 0, 6.4)))
    h.climb(-7.5, 7, -90, [(-6.4, 0.6), (-6.0, 5.6), (-6.3, 9.6), (-4.8, 13.6)], 1.3)
    h.climb(-2.9, 0, 0, [(-4.4, 9.8), (-4.0, 12.6), (-4.4, 16.4), (-2.2, 17.4)], 0.9, density=3.4, far=False)
    h.hang((-6.8, -0.1, z + 2.3), (1.0, -0.1, z + 2.3), 2.2, PINK, far=True)
    h.tub(7.0, -1.1)
    h.solid(-7.5, 7.5, 4.6, 14, BASE, z)
    h.solid(-7.5, 7.5, 0, 4.6, 9.6, z)
    h.solid(-7.5, 7.5, 0, 4.6, BASE, 0)
    h.solid(-7.5, -6.9, 0, 4.6, 0, 9.6)
    h.solid(0.9, 7.5, 0, 4.6, 0, 9.6)
    h.solid(x0, x1, y0, y1, z, 26.5)
    h.edge_solids(-7.5, 7.5, 0, 14, z, 2.3, "bl")
    h.solid(-7.5, 1.7, 0, 0.8, z, z + 2.3)
    h.solid(6.7, 7.5, 6.6, 14, z, z + 2.3)
    h.save()


def VA2():
    """The florist: a narrow three storey house with a two storey glazed bay over the shop and a blue hipped roof."""
    h = House("VA2", "IvorySand", VIOLET, 2)
    s = "#7d9a86"
    h.mass(-6.5, 6.5, 0, 13, 0, 9.8, f=[h.shop(-1.6, 3.3, "flower", 0, sign="flower", side=1), door(4.4, 1.25, 5.9, colour="#8a5a34", lamp=0)],
           l=[win(-3, 2.6, 1.0, 3.6, "flat", hood="bar"), win(2.5, 2.6, 1.0, 3.6, "flat", hood="bar", box=True)], r=[win(-2.8, 2.6, 1.0, 3.6, "flat", hood="bar"), win(2.8, 2.6, 1.0, 3.6, "flat", hood="bar")],
           b=[door(2.6, 1.6, 6.6, "flat", colour=TEAL), win(-2.8, 2.6, 1.0, 3.6, "flat", hood="bar")], foot=True)
    f2, f3 = dict(kind="flat", hood="bar", shut=s), dict(kind="flat", hood=None, shut=s)
    h.mass(-6.5, 6.5, 0, 13, 9.8, 23.4, f=[win(-5.0, 1.9, 0.62, 3.6, "flat", hood="bar", bars=1), win(5.0, 1.9, 0.62, 3.6, "flat", hood="bar", bars=1), win(-5.0, 8.4, 0.62, 3.3, "flat", hood=None, bars=1), win(5.0, 8.4, 0.62, 3.3, "flat", hood=None, bars=1)],
           l=[win(u, 1.8, 0.95, 3.6, **f2) for u in (-3.4, 3.4)] + [win(u, 8.4, 0.95, 3.3, lit=u > 0, **f3) for u in (-3.4, 3.4)],
           r=[win(u, 1.8, 0.95, 3.6, lit=u < 0, **f2) for u in (-3.4, 3.4)] + [win(u, 8.4, 0.95, 3.3, **f3) for u in (-3.4, 3.4)],
           b=[win(-3, 1.8, 0.95, 3.6, **f2), win(3, 1.8, 0.95, 3.6, **f2), french(0, 7.0, 1.2, 4.6, "flat", hood=None)])
    h.belt(-6.5, 6.5, 0, 13, 9.6, far=True)
    h.belt(-6.5, 6.5, 0, 13, 16.6, size=0.35, out=0.2)
    h.crowning(-6.5, 6.5, 0, 13, 23.0, size=1.0)
    h.hip(-6.5, 6.5, 0, 13, 24.0, 7.4, 1.1, "bell", BLUE)
    # the glazed bay
    p = [(-3.5, 0), (-2.0, -2.5), (2.0, -2.5), (3.5, 0)]
    big = [win(0, 1.3, 1.45, 3.4, bars=3), win(0, 8.1, 1.45, 3.2, bars=3, lit=True, hood=None)]
    side = [win(0, 1.3, 0.85, 3.6, bars=1), win(0, 8.1, 0.85, 3.4, bars=1, hood=None)]
    h.bay(p, 10.9, 24.4, {0: side, 1: big, 2: side}, 1.5, "Ivory")
    h.course([(q[0], q[1], 17.2) for q in p], 0.7, 0.35, False)
    h.cap([(q[0], q[1], 24.5) for q in p], (0, 0.6, 28.0), "RoofBlue")
    h.finial((0, 0.5, 27.8), 0.3)
    h.flowerbox(place((0, -2.6, 18.8)), 4.0, VIOLET)
    h.balcony(0, 13, 16.9, 4.4, 1.6, 180, "brass", VIOLET, far=False)
    h.climb(5.9, 0, 0, [(0.1, 7.6), (-0.3, 11.0), (0.2, 15.2), (-0.6, 19.6)], 0.9, VIOLET, 3.6)
    h.climb(6.5, 6.5, 90, [(-6.0, 0.5), (-5.6, 8.0), (-5.9, 15.2)], 1.0, VIOLET, 2.6)
    for x, r, f in ((-5.9, 0.85, YELLOW), (-5.4, 0.6, WHITE), (2.35, 0.8, PINK)):
        h.tub(x + (0.3 if r < 0.7 else 0), -2.1 if r < 0.7 else -1.0, 0, r, f)
    h.solid(-6.5, 6.5, 4.6, 13, BASE, 24)
    h.solid(-6.5, 6.5, 0, 4.6, 9.8, 24)
    h.solid(-6.5, 6.5, 0, 4.6, BASE, 0)
    h.solid(-6.5, -5.2, 0, 4.6, 0, 9.8)
    h.solid(2.1, 6.5, 0, 4.6, 0, 9.8)
    h.solid(-2.8, 2.8, -2.3, 0, 10, 25.4)
    h.save()


def VA3():
    """The bakery cafe: a corner house of three storeys beside an arcade that carries a sunny terrace with tables."""
    h = House("VA3", "Ivory", WHITE, 3)
    # the arcade, x -2..10, one storey, with the terrace on it
    arches = [hole(u, 0, 1.62, 5.4, brass=True, deep=0.9, dark="#7d705c") for u in (-4, 0, 4)]
    h.loggia(-2, 10, 0, 4.6, 0, 9.4, arches, [h.shop(5.6, 2.9, "bread", 4, awn=False, y=4.6, deep=3.6), door(-3.6, 1.5, 5.8, colour="#1f6a70", step=False)], 0.9, ends=(None, [hole(0.2, 0, 1.4, 5.4, deep=0.9)]))
    h.wall((-2, 0), (-2, 4.6), 0, 9.4, (), far=False)
    h.mass(-2, 10, 4.6, 15, 0, 9.4, f=None, l=None, r=[win(-2.2, 2.6, 1.0, 3.2), win(2.2, 2.6, 1.0, 3.2, box=True)], b=[win(0, 2.8, 1.2, 3.0, bars=3)])
    for u in (-6, -2, 2, 6):
        h.pilaster(4 + u * 0.985, 0, 0, 5.6, wide=0.85, out=0.4)
    h.belt(-2, 10, 0, 15, 8.9, "frb", 0.5)
    z = 9.9
    h.crowning(-2, 10, 0, 15, 9.0, "frb", 0.9)
    h.terrace(-2, 10, 0, 8.6, z, "fr", 2.7, "stone", every=6.5)
    # the upper room at the back of the terrace
    h.mass(-2, 10, 8.6, 15, z, z + 7.0, f=[french(-3.4, 0.2, 1.15, 4.4), french(0.2, 0.2, 1.15, 4.4, lit=True), win(3.8, 1.6, 0.95, 3.2)], r=[win(0, 1.6, 0.95, 3.2, box=True)], b=[win(-1, 1.6, 1.2, 3.2, bars=3, lit=True)], l=None)
    h.crowning(-2, 10, 8.6, 15, z + 6.35, "frb", 0.4)
    h.gable(-2, 10, 8.6, 15, z + 7.3, 3.6, "x", 0.7, front=[win(0, 0.7, 0.75, 0, "oculus", sill=False)], back=())
    h.canopy(2.6, 8.5, z + 6.3, 7.6, 2.6, 1.2)
    h.table(1.2, 3.6, z, 1.0)
    h.trough(8.8, 6.9, z, 1.2, 2.4, 1.5, PINK)
    # the corner house, x -10..-2
    h.mass(-10, -2, 0, 15, 0, 9.6, f=[win(-1.6, 2.4, 1.25, 3.6, bars=3, box=True), door(2.1, 1.35, 5.8, colour="#8a5a34")], l=[win(-3.4, 2.6, 1.2, 3.4), win(3.4, 2.6, 1.2, 3.4, box=True)], b=[win(0, 2.8, 1.0, 3.0)], r=None)
    h.mass(-10, -2, 0, 15, 9.6, 23.4, f=[french(0, 0.3, 1.3, 4.6, bars=3), *pair(0, 8.4, 0.8, 3.0, n=3)], l=[win(-3.4, 1.6, 0.95, 3.2), win(3.4, 1.6, 0.95, 3.2, lit=True), win(-3.4, 8.6, 0.95, 3.0), win(3.4, 8.6, 0.95, 3.0)],
           r=[win(-4.6, 1.8, 0.95, 3.2), win(-2.6, 8.6, 1.2, 3.0, bars=3, lit=True)], b=[win(0, 1.6, 1.0, 3.2), win(0, 8.6, 1.2, 3.0, bars=3)])
    h.belt(-10, -2, 0, 15, 9.4, "blf", far=True)
    h.belt(-10, -2, 0, 15, 16.8, size=0.35, out=0.2)
    h.crowning(-10, -2, 0, 15, 23.0, size=1.0)
    h.hip(-10, -2, 0, 15, 24.0, 4.4, 1.0)
    h.balcony(-6, 0, 9.9, 5.6, 1.5, style="brass", flowers=WHITE)
    h.foot(-10, 10, 0, 15)
    h.climb(-2, 4.3, 90, [(-3.6, 10.6), (-3.2, 15), (-3.7, 19)], 0.9, WHITE, 3.0, far=False)
    h.hang((-1.4, -0.2, z + 2.4), (4.6, -0.2, z + 2.4), 2.2, WHITE, far=True)
    h.tub(-2.4, -1.2)
    h.cypress(9.0, 1.5, z, 6.4, 1.0, count=16, far=False)
    h.solid(-10, -2, 0, 15, BASE, 24)
    h.solid(-2, 10, 4.6, 15, BASE, z)
    h.solid(-2, 10, 0, 4.6, BASE, 0)
    h.solid(-2, 10, 0, 4.6, 8.2, z)
    h.solid(-2, 10, 8.6, 15, z, z + 7.3)
    h.save(("right", "back"))


def VA4():
    """The potter: two gables side by side, one tall and one low, each with its own colour, roofs of teal slates."""
    h = House("VA4", "IvorySand", YELLOW, 4)
    # the tall gable, x -8.5..0.5
    h.mass(-8.5, 0.5, 0, 14, 0, 9.6, f=[h.shop(-4.0, 3.6, "pot", -4.0, sign="pot", side=-1, colours=("#d9a441", "#f6ecd4"))], l=[win(-3.6, 2.6, 0.95, 3.4, "pointed"), win(3.4, 2.6, 0.95, 3.4, "pointed", box=True)], b=[win(-2, 2.8, 0.9, 3.0, "pointed"), door(2, 1.6, 5.4, "pointed", colour=TEAL)], r=None)
    po = dict(kind="pointed")
    h.mass(-8.5, 0.5, 0, 14, 9.6, 23.2, f=[french(-1.9, 0.4, 1.0, 4.6, bars=2, **po), french(1.9, 0.4, 1.0, 4.6, bars=2, **po), win(-2.6, 8.4, 0.85, 3.2, **po), win(0, 8.4, 0.85, 3.2, lit=True, **po), win(2.6, 8.4, 0.85, 3.2, **po)],
           l=[win(-3.0, 1.8, 0.95, 3.1, **po), win(3.0, 1.8, 0.95, 3.1, **po)] + [win(u, 8.6, 0.9, 3.0, lit=u == 0, **po) for u in (-4.2, 0, 4.2)], r=[win(-4.2, 8.8, 0.9, 3.0, **po), win(0, 8.8, 0.9, 3.0, **po), win(4.2, 8.8, 0.9, 3.0, **po)],
           b=[win(0, 1.8, 0.95, 3.1, **po), win(-2, 8.6, 0.9, 3.0, **po), win(2, 8.6, 0.9, 3.0, **po)])
    h.belt(-8.5, 0.5, 0, 14, 9.4, "blf", far=True)
    h.belt(-8.5, 0.5, 0, 14, 16.9, size=0.35, out=0.2)
    h.crowning(-8.5, 0.5, 0, 14, 22.25, "l", 0.42, far=False)
    h.crowning(-8.5, 0.5, 0, 14, 22.25, "r", 0.42, far=False)
    h.gable(-8.5, 0.5, 0, 14, 23.2, 6.2, "y", 0.8, front=[win(0, 0.9, 1.15, 0, "oculus", sill=False, lit=True)], back=[win(0, 0.9, 0.9, 0, "oculus", sill=False)])
    h.balcony(-4.0, 0, 9.9, 6.8, 2.0, style="cross", flowers=YELLOW)
    for x, s in ((-8.5, 1), (0.5, -1)):
        h.quoins(x, 0, 9.9, 22.4, s, 1, step=1.55)
    # the low gable, x 0.5..8.5
    h.p = "Ivory"
    h.wall((0.5, 0), (0.5, 1.5), 0, 9.6, (), "IvorySand", far=False)
    h.mass(0.5, 8.5, 1.2, 14, 0, 9.2, f=[door(-1.7, 1.7, 5.6, colour="#8a5a34"), win(2.1, 2.5, 1.2, 3.4, bars=3, box=True)], r=[win(-3.6, 2.6, 0.95, 3.2), win(0.4, 2.6, 0.95, 3.2, lit=True), win(4.0, 2.6, 0.95, 3.2)], b=[win(-1.8, 2.8, 0.9, 3.0), win(1.8, 2.8, 0.9, 3.0)], l=None)
    h.mass(0.5, 8.5, 1.2, 14, 9.2, 15.6, f=pair(0, 1.3, 0.85, 3.0, n=3), r=[win(-3.6, 1.4, 0.95, 3.0, shut="#3f8389"), win(0.4, 1.4, 0.95, 3.0, shut="#3f8389"), win(4.2, 1.4, 0.95, 3.0, shut="#3f8389")], b=[win(-1.8, 1.4, 0.9, 3.0), win(1.8, 1.4, 0.9, 3.0)], l=None)
    h.belt(0.5, 8.5, 1.2, 14, 9.0, "frb")
    h.crowning(0.5, 8.5, 1.2, 14, 14.68, "r", 0.42, far=False)
    h.gable(0.5, 8.5, 1.2, 14, 15.6, 5.2, "y", 0.8, front=[win(0, 0.8, 1.0, 0, "oculus", sill=False)], back=())
    h.flowerbox(place((4.5, 1.1, 10.3)), 6.0, YELLOW)
    h.foot(-8.5, 0.5, 0, 14)
    h.foot(0.5, 8.5, 1.2, 14)
    h.climb(8.5, 7.6, 90, [(-6.2, 0.4), (-5.8, 6), (-6.0, 11), (-4.4, 14.5)], 1.1, YELLOW)
    h.climb(4.5, 1.2, 0, [(3.7, 1), (3.5, 6), (3.7, 9.6)], 0.7, YELLOW, 3.4, far=False)
    h.trough(5.2, -0.1, 0, 3.6, 1.3, 1.5, PINK)
    h.tub(0.9, -0.7, r=0.85)
    h.solid(-8.5, 0.5, 4.6, 14, BASE, 23.2)
    h.solid(-8.5, 0.5, 0, 4.6, 9.6, 23.2)
    h.solid(-8.5, 0.5, 0, 4.6, BASE, 0)
    h.solid(-8.5, -7.7, 0, 4.6, 0, 9.6)
    h.solid(-0.3, 0.5, 0, 4.6, 0, 9.6)
    h.solid(0.5, 8.5, 1.2, 14, BASE, 15.6)
    h.save()


def VA5():
    """The gate house: a lane runs through its vaulted arch, a loggia with wisteria and a small cupola stand on top."""
    h = House("VA5", "Ivory", VIOLET, 5)
    way = hole(0, 0, 2.75, 5.3, brass=True, deep=1.2, mould=0.7, dark="#5f584c")
    h.mass(-8, 8, 0, 15, 0, 9.8, f=[way, win(-5.6, 2.5, 1.1, 3.4, bars=3, box=True), door(5.6, 1.4, 5.7, colour="#1f6a70", lamp=1)], b=[way, win(5.6, 2.8, 0.9, 3.2)],
           l=[win(-3.4, 2.6, 1.05, 3.3), win(3.4, 2.6, 1.05, 3.3, lit=True)], r=[win(-1.4, 2.6, 1.05, 3.3), win(3.8, 2.6, 1.05, 3.3, box=True)])
    # inside the lane: walls, vault and three ribs
    line = outline(way)
    n = len(line)
    v = [(x, 1.1 + 12.8 * j / 4, z) for j in range(5) for x, z in line]
    h.m.mesh("Ivory", v, [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(4) for i in range(n - 1)], smooth=40)
    for y in (5.2, 9.8):
        h.rim(TRIM, line, [(0, -0.35), (-0.3, -0.35), (-0.3, 0.35), (0, 0.35)], place((0, y, 0)))
    h.deck(-2.75, 2.75, 0, 15, 0.05, far=False, inlay=False)
    h.m.cylinder(BRASS, (0, 5.9, 6.8), (0, 5.9, 8.2), 0.05, sides=3, caps=False, ao=False)
    h.lamp(place((0, 6.7, 6.2)), 1.3)
    h.lamp(place((-3.95, 0, 5.8)))
    # first floor
    h.mass(-8, 8, 0, 15, 9.8, 17.0, f=[win(-5.4, 1.6, 1.0, 3.2), *pair(0, 1.6, 0.85, 3.3, n=3), win(5.4, 1.6, 1.0, 3.2, lit=True)], b=[win(u, 1.6, 0.95, 3.2, lit=u == 0) for u in (-5, 0, 5)],
           l=[win(u, 1.6, 0.95, 3.2, shut="#4b8d92") for u in (-4.6, 0, 4.6)], r=[win(u, 1.6, 0.95, 3.2, shut="#4b8d92") for u in (-1.8, 3.8)])
    h.belt(-8, 8, 0, 15, 9.6, far=True)
    h.crowning(-8, 8, 0, 15, 16.6, size=0.8)
    # the loggia on the second floor and the flat roof
    z = 17.4
    arches = [hole(u, 1.9, 1.25, 2.5, deep=0.7, mould=0.4, hood="key", dark="#8a8069") for u in (-6, -3, 0, 3, 6)]
    h.loggia(-7.8, 7.8, 0.2, 4.6, z, z + 6.6, arches, [french(-4.5, 0.2, 1.1, 4.3), french(0, 0.2, 1.1, 4.3, lit=True), french(4.5, 0.2, 1.1, 4.3)], 0.7, ends=([hole(0, 1.9, 1.2, 2.5, deep=0.7, mould=0.4)], [hole(0, 1.9, 1.2, 2.5, deep=0.7, mould=0.4)]))
    h.mass(-7.8, 7.8, 4.8, 14.8, z, z + 6.6, f=None, l=[win(0, 1.6, 0.95, 3.0)], r=[win(0, 1.6, 0.95, 3.0, lit=True)], b=[win(-3, 1.6, 0.95, 3.0), win(3, 1.6, 0.95, 3.0)])
    for u in (-7.5, -4.5, -1.5, 1.5, 4.5, 7.5):
        h.pilaster(u * 0.985, 0.2, z, z + 5.3, wide=0.6, out=0.25)
    h.crowning(-7.8, 7.8, 0.2, 14.8, z + 6.2, size=0.9)
    t = z + 7.1
    h.terrace(-7.8, 7.8, 0.2, 14.8, t, "frbl", 1.7, line=False)
    p = h.tower(0, 8.2, 3.1, t, t + 3.0, {i: [win(0, 0.9, 0.6, 1.0, bars=1, cross=1, hood=None, sill=False, n=4, far=i == 0)] if i % 2 == 0 else [] for i in range(8)}, solid=False)
    h.dome(0, 8.2, t + 3.0, 3.1, 2.7)
    for x, y in ((-6.4, 1.6), (6.4, 1.6), (-6.4, 13.4), (6.4, 13.4)):
        h.trough(x, y, t, 1.7, 1.7, 1.3, WHITE if x * y > 0 else VIOLET, far=True)
    h.hang((-7.6, -0.6, t + 0.15), (7.6, -0.6, t + 0.15), 3.0, VIOLET, bloom=1, far=True)
    h.climb(8, 7.5, 90, [(-6.6, 0.4), (-6.2, 7), (-6.6, 12), (-6.0, 17)], 1.0, VIOLET)
    h.foot(-8, 8, 0, 15)
    h.tub(3.5, -1.1)
    h.tub(-7.4, -1.1, flowers=WHITE)
    h.solid(-8, 8, 0, 15, BASE, 0.05)
    h.solid(-8, -2.75, 0, 15, 0, 9.8)
    h.solid(2.75, 8, 0, 15, 0, 9.8)
    h.solid(-8, 8, 0, 15, 8.0, z)
    h.solid(-7.8, 7.8, 4.8, 14.8, z, t)
    h.solid(-7.8, 7.8, 0.2, 4.8, z + 5.9, t)
    h.solid(-7.8, 7.8, 0.2, 0.9, z, z + 1.9)
    h.save()


def VA6():
    """The emporium: three wide shop arches, a palace front with a stone balustrade and a ribbed dome over its middle."""
    h = House("VA6", "Ivory", PINK, 6)
    g = 10.2
    h.mass(-10.5, 10.5, 0, 16, 0, g, f=[h.shop(-6.8, 2.7, "cloth", 0, sign="cloth", side=-1), door(0, 2.2, 5.9, lamp=2), h.shop(6.8, 2.7, "bread", 0, colours=("#d9a441", "#f6ecd4"))],
           l=[win(u, 2.4, 1.5, 3.4, bars=3, lit=u > 0) for u in (-4, 4)], r=[win(u, 2.4, 1.5, 3.4) for u in (-4, 4)], b=[win(-6, 2.6, 1.2, 3.2, bars=3), door(0, 1.8, 5.8, colour="#8a5a34"), win(6, 2.6, 1.2, 3.2, bars=3)], foot=True)
    for u in (-10.0, -3.4, 3.4, 10.0):
        h.pilaster(u, 0, 0, g - 0.3, wide=1.0, out=0.4, mat="IvoryStone")
    h.belt(-10.5, 10.5, 0, 16, g - 0.5, size=0.7, out=0.45, far=True)
    h.mass(-10.5, 10.5, 0, 16, g, 17.6, f=[*pair(-7, 1.6, 0.85, 3.4), french(0, 0.4, 1.7, 4.4, bars=4, lit=True), *pair(7, 1.6, 0.85, 3.4)], l=[win(u, 1.7, 1.0, 3.4) for u in (-5, 0, 5)], r=[win(u, 1.7, 1.0, 3.4, lit=u == 0) for u in (-5, 0, 5)], b=[win(0, 1.7, 1.4, 3.4, bars=3)])
    for u in (-10.0, -3.4, 3.4, 10.0):
        h.pilaster(u, 0, g + 0.2, 17.2, wide=0.9, out=0.35, mat="IvoryStone")
    h.crowning(-10.5, 10.5, 0, 16, 17.1, size=1.2)
    h.balcony(0, 0, g + 0.3, 6.0, 2.4, style="stone", flowers=PINK)
    z = 18.3
    h.terrace(-10.5, 10.5, 0, 16, z, "rbl", 2.4)
    h.rail([(-10.1, 0.4, z), (10.1, 0.4, z)], 2.4, every=6.8, style="stone")
    h.solid(-10.5, 10.5, 0, 0.8, z, z + 2.4)
    # the drum and the dome
    p = h.tower(0, 8.2, 6.0, z, z + 5.2, {i: [win(0, 1.0, 1.15, 2.1, bars=2, cross=1, hood=None, lit=i in (0, 3), sill=False, n=6)] if i % 2 == 0 else [] for i in range(8)}, solid=False)
    h.cornice([(q[0], q[1], z + 4.8) for q in p], 0.8)
    h.dome(0, 8.2, z + 5.4, 5.6, 5.2, rings=6)
    h.trough(-8.6, 2.4, z, 2.0, 2.0, 1.5, PINK)
    h.climb(-10.5, 8, -90, [(-7.2, 0.4), (-6.9, 7), (-7.2, 14), (-5.4, 17.5)], 1.2, PINK)
    h.hang((4.6, -0.6, z + 2.3), (9.6, -0.6, z + 2.3), 2.2, PINK, far=True)
    h.tub(-3.6, -1.3)
    h.tub(3.6, -1.3)
    h.solid(-10.5, 10.5, 4.6, 16, BASE, z)
    h.solid(-10.5, 10.5, 0, 4.6, g, z)
    h.solid(-10.5, 10.5, 0, 4.6, BASE, 0)
    h.solid(-4.1, 4.1, 0, 4.6, 0, g)
    h.solid(-10.5, -9.5, 0, 4.6, 0, g)
    h.solid(9.5, 10.5, 0, 4.6, 0, g)
    h.solid(-5.0, 5.0, 3.2, 13.2, z, z + 5.4)
    h.save()


def VA7():
    """The lamp maker: a round tower house with a gallery all round under a pointed roof."""
    h = House("VA7", "IvoryBlush", WHITE, 7)
    cy, r, ap = 6.5, 6.9, 6.9 * math.cos(math.pi / 8)
    f = cy - ap
    p = h.tower(0, cy, r, 0, 9.8, {0: [h.shop(0, 2.05, "lamp", 0, y=f, deep=3.8, out=2.6, sign="star", side=1)], 1: [win(0, 2.6, 1.0, 3.4, box=True)], 2: [door(0, 1.5, 5.8, colour="#1f6a70")], 3: [win(0, 2.6, 1.0, 3.4)], 4: [win(0, 2.6, 1.0, 3.4, lit=True)], 5: [win(0, 2.6, 1.0, 3.4)], 6: [win(0, 2.6, 1.0, 3.4, box=True)], 7: [door(0, 1.5, 5.8, colour="#8a5a34")]}, solid=False)
    h.run("WhiteAshlar", ngon(0, cy, r + 0.3, z=0), [(0, BASE), (0, -0.05)])
    h.far([(q[0], q[1], z) for z in (BASE, 0) for q in ngon(0, cy, r + 0.3)], [(i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i) for i in range(8)], "WhiteAshlar")
    h.course(ngon(0, cy, r, z=9.5), 0.6, 0.4)
    h.tower(0, cy, r, 9.8, 16.8, {i: [win(0, 1.5, 1.05, 3.4, shut=None, lit=i in (1, 5), box=i in (0, 6) or None)] for i in range(8)}, solid=False)
    # the gallery
    z = 17.0
    h.run(TRIM, ngon(0, cy, r, z=z), [(0, -1.3), (0.4, -1.1), (0.7, -0.5), (1.15, -0.3), (1.15, 0), (-1.6, 0)])
    h.run("Paint", ngon(0, cy, r, z=z), [(0, -1.2), (1.15, -0.2), (-1.6, 0)], model=h.f, colour=HEX[TRIM])
    for q in ngon(0, cy, r):
        h.bracket(q[0], q[1], z - 0.4, 1.0, 1.6, 0.5, math.degrees(math.atan2(q[1] - cy, q[0])) + 90)
    h.rail(ngon(0, cy, r + 0.75, z=z), 2.5, True, 9, True, "brass", step=1.9)
    h.tower(0, cy, r - 1.5, z, z + 6.6, {i: [french(0, 0.1, 1.0, 4.0, bars=2, lit=i in (0, 3))] if i % 2 == 0 or i == 3 else [win(0, 1.6, 0.8, 2.6, bars=1)] for i in range(8)}, mat="Ivory", solid=False)
    h.cornice(ngon(0, cy, r - 1.5, z=z + 6.2), 0.9)
    h.spire(0, cy, z + 7.0, r - 0.1, 10.5, finial=False)
    h.finial((0, cy, z + 17.3), 0.5)
    for i in (1, 7, 4):
        a = math.radians(-90 + i * 45)
        x, y = math.cos(a) * (ap + 0.95), cy + math.sin(a) * (ap + 0.95)
        h.hang(*(Vector((x, y, z + 2.4)) + Vector((math.cos(a + math.pi / 2), math.sin(a + math.pi / 2), 0)) * s for s in (-2.4, 2.4)), 2.4, WHITE, yaw=i * 45, far=True)
    h.climb(-ap, cy, -90, [(-2.4, 0.5), (-2.2, 6), (-2.5, 11), (-2.2, 15.4)], 1.0, PINK)
    h.trough(4.7, 1.0, 0, 2.4, 1.3, 1.5, PINK, yaw=45)
    h.cypress(-5.4, 1.2, 0, 9.5, 1.2)
    # the octagon: a bar across, one to the back, and four on the slanting sides (the two in front thin, beside the shop)
    b = 2.65
    h.solid(-ap, ap, cy - 2.2, cy + b, BASE, z)
    h.solid(-b, b, cy + b, cy + ap, BASE, z)
    for yaw, thick in ((45, 0.8), (-45, 0.8), (135, 3.4), (-135, 3.4)):
        h.m.solid_frame(place((0, cy, 0), yaw) @ Matrix.Translation((0, -ap + thick / 2, (BASE + z) / 2)), (b * 2, thick, z - BASE))
    h.solid(-b, b, f, cy - 2.2, 9.8, z)
    h.solid(-b, b, f, cy - 2.2, BASE, 0)
    h.solid(-6.3, 6.3, cy - 6.3, cy + 6.3, z - 0.6, z)
    h.solid(-4.1, 4.1, cy - 4.1, cy + 4.1, z, z + 7.4)
    h.solid(-3.6, 3.6, cy - 3.6, cy + 3.6, z + 7.4, z + 11)
    h.solid(-1.8, 1.8, cy - 1.8, cy + 1.8, z + 11, z + 14.4)
    h.save()


def VA8():
    """The bookshop: a hall with a round vaulted roof and a great fan window, beside it a lower house with a garden on its roof."""
    h = House("VA8", "IvorySand", WHITE, 8)
    # the hall, x -1.5..8.5
    h.mass(-1.5, 8.5, 0, 14, 0, 9.8, f=[h.shop(3.5, 3.7, "book", 3.5, sign="book", side=-1)], r=[win(u, 2.6, 0.95, 3.4, lit=u == 0) for u in (-4.4, 0, 4.4)], b=[win(-2.4, 2.8, 0.9, 3.0), win(2.4, 2.8, 0.9, 3.0)], l=None)
    h.mass(-1.5, 8.5, 0, 14, 9.8, 17.2, f=[*pair(-2.6, 1.6, 0.9, 3.4), *pair(2.6, 1.6, 0.9, 3.4)], r=[win(u, 1.6, 0.95, 3.4, shut="#5f7fa0") for u in (-4.4, 0, 4.4)], b=[win(-2.4, 1.6, 0.95, 3.4), win(2.4, 1.6, 0.95, 3.4, lit=True)], l=None)
    h.wall((-1.5, 1.9), (-1.5, 0), 0, 14.4)
    h.wall((-1.5, 14), (-1.5, 0), 14.4, 17.2)
    h.belt(-1.5, 8.5, 0, 14, 9.6, "frb", far=True)
    h.crowning(-1.5, 8.5, 0, 14, 16.8, size=0.9)
    z = 17.7
    rise = 5.6
    top = [(5.0 * math.cos(math.pi * i / 10), rise * math.sin(math.pi * i / 10)) for i in range(11)]
    fan = win(0, 0.5, 3.3, 0.5, bars=5, cross=1, hood="key", lit=True, rise=3.4, deep=0.8, sill=False)
    h.wall((-1.5, 0.3), (8.5, 0.3), z, z + rise, [fan], top=top)
    h.wall((8.5, 13.7), (-1.5, 13.7), z, z + rise, [win(0, 0.8, 2.0, 0.6, bars=3, cross=1, hood=None)], top=top)
    h.barrel(-1.5, 8.5, 0.3, 13.7, z, rise, "y", 0.4)
    h.finial((3.5, 0, z + rise + 0.2), 0.36)
    # the low house, x -8.5..-1.5
    h.p = "Ivory"
    h.mass(-8.5, -1.5, 1.4, 14, 0, 9.2, f=[door(0.7, 1.6, 5.8, colour="#1f6a70", lamp=2), win(-2.2, 2.6, 0.7, 3.4, bars=1)], l=[win(-3.6, 2.6, 0.95, 3.2, box=True), win(0.4, 2.6, 0.95, 3.2), win(4, 2.6, 0.95, 3.2)], b=[win(0, 2.8, 0.9, 3.0)], r=None)
    h.mass(-8.5, -1.5, 1.4, 14, 9.2, 14.4, f=[win(-1.8, 1.4, 0.8, 1.9, "round"), win(1.2, 1.4, 0.8, 1.9, "round")], l=[win(u, 1.4, 0.8, 1.9) for u in (-3.6, 0.4, 4)], b=[win(0, 1.4, 0.8, 1.9)], r=None)
    h.belt(-8.5, -1.5, 1.4, 14, 9.0, "blf")
    h.crowning(-8.5, -1.5, 1.4, 14, 14.0, "blf", 0.8)
    t = 14.7
    h.terrace(-8.5, -1.5, 1.4, 14, t, "blf", 2.4, line=True)
    h.pergola(-7.6, -2.0, 7.6, 13.2, t, 6.4, 2, 6, flowers=WHITE)
    h.trough(-5.2, 2.75, t, 4.6, 1.1, 1.5, PINK)
    h.cypress(-7.2, 4.6, t, 6.6, 1.0)
    h.hang((-8.0, 1.2, t + 2.3), (-2.0, 1.2, t + 2.3), 2.2, WHITE, far=True)
    h.climb(-8.5, 7.7, -90, [(5.6, 0.4), (5.3, 7), (5.6, 13), (3.6, 15.6)], 1.1, WHITE)
    h.foot(-1.5, 8.5, 0, 14)
    h.foot(-8.5, -1.5, 1.4, 14)
    h.tub(-7.4, 0.2, flowers=PINK)
    h.tub(8.0, -1.1, r=0.8, flowers=YELLOW)
    h.solid(-1.5, 8.5, 4.6, 14, BASE, z)
    h.solid(-1.5, 8.5, 0, 4.6, 9.8, z)
    h.solid(-1.5, 8.5, 0, 4.6, BASE, 0)
    h.solid(-1.5, -0.6, 0, 4.6, 0, 9.8)
    h.solid(7.6, 8.5, 0, 4.6, 0, 9.8)
    h.solid(-8.5, -1.5, 1.4, 14, BASE, t)
    h.save()


ALL = [VA1, VA2, VA3, VA4, VA5, VA6, VA7, VA8]
