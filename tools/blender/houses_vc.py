"""The civic facades, VC1..VC4: arcades, domes and turrets, banners with the orbit of the city (board 03-KIT, C)."""
from houses_lib import *


def VC1():
    """The guild palace of board 03-C: a tall middle with a great window and a dome, two wings with swelling roofs, a slim turret."""
    h = House("VC1", "IvoryStone", PINK, 41)
    h.p = "Ivory"
    g, u2 = 10.0, 17.2
    # the middle, x -5.2..5.2
    top = [(5.2 * math.cos(math.pi * i / 8), 20.6 + 2.6 * math.sin(math.pi * i / 8)) for i in range(9)]
    h.wall((-5.2, 0), (5.2, 0), 0, 23.2, [door(0, 1.9, 5.9, z=1.2, lamp=2, step=False, colour="#8a5a34"), win(0, 11.0, 2.7, 4.4, bars=5, cross=3, lit=False, n=10)], top=top)
    h.wall((5.2, 0), (5.2, 18), 0, 20.6)
    h.wall((-5.2, 18), (-5.2, 0), 0, 20.6)
    h.wall((5.2, 18), (-5.2, 18), 0, 20.6, [door(0, 1.7, 5.8, colour="#1f6a70"), *pair(0, 11.2, 0.95, 4.2, n=3)])
    h.wall((5.2, 0.5), (-5.2, 0.5), 20.6, 23.2, top=[(x, q - 20.6) for x, q in top], far=False)
    line = [(5.2 * math.cos(math.pi * (1 - i / 10)), -0.02, 20.6 + 2.6 * math.sin(math.pi * i / 10)) for i in range(11)]
    v, f = [], []
    for i, (x, y, z) in enumerate(line):
        k = (x / 5.2, (z - 20.6) / 2.6)
        for o, d in ((-0.1, 0), (0.0, 0.5), (0.75, 0.75), (0.85, -0.6), (-0.1, -0.6)):
            v.append((x + k[0] * o * 0.6, y - d, z + o))
        if i:
            f += [((i - 1) * 5 + q, (i - 1) * 5 + q + 1, i * 5 + q + 1, i * 5 + q)[::-1] for q in range(4)]
    h.m.mesh(TRIM, v, f, smooth=30)
    h.far([(-5.7, -0.7, 21.2), (5.7, -0.7, 21.2), (3.6, -0.7, 23.4), (-3.6, -0.7, 23.4)], [(0, 1, 2, 3)], TRIM)
    for x in (-4.7, 4.7):
        h.pilaster(x, 0, 0, 19.6, wide=1.1, out=0.45, mat="IvoryStone")
    h.cornice([(-5.2, 2.4, 9.8), (-5.2, 0, 9.8), (5.2, 0, 9.8), (5.2, 2.4, 9.8)], 0.8, False)
    h.cornice([(-5.2, 18, 19.8), (-5.2, 0, 19.8), (-4.3, 0, 19.8)], 0.8, False, far=False)
    h.cornice([(4.3, 0, 19.8), (5.2, 0, 19.8), (5.2, 18, 19.8), (-5.2, 18, 19.8)], 0.8, False, far=False)
    h.deck(-5.2, 5.2, 0, 18, 20.6, inlay=False)
    h.orbit((0, -0.55, 21.3), 1.25)
    h.frame_steps(6.4, 2.6, 1.2)
    # drum and dome over the middle
    h.tower(0, 9.6, 5.3, 20.6, 24.4, {i: [win(0, 0.8, 1.05, 1.5, bars=2, cross=1, hood=None, sill=False, lit=i in (1, 7))] for i in range(8)}, mat="IvoryStone", solid=False)
    h.cornice(ngon(0, 9.6, 5.3, z=24.0), 0.8)
    h.dome(0, 9.6, 24.5, 5.1, 5.0, rings=6)
    # the wings
    for s in (-1, 1):
        x0, x1 = (-14, -5.2) if s < 0 else (5.2, 14)
        mid = (x0 + x1) / 2
        c = mid if s < 0 else mid - 0.9
        shop = h.shop(c, 3.1 if s < 0 else 2.7, "fruit" if s < 0 else "cloth", mid, y=2.4, sign="fruit" if s < 0 else "cloth", side=-1 if s < 0 else 1)
        side = [win(-4.2, 2.6, 1.0, 3.6), win(0.6, 2.6, 1.0, 3.6, lit=s > 0), win(5.2, 2.6, 1.0, 3.6)]
        upper = [win(-4.2, 1.6, 1.0, 3.5), win(0.6, 1.6, 1.0, 3.5), win(5.2, 1.6, 1.0, 3.5, lit=s < 0)]
        h.mass(x0, x1, 2.4, 18, 0, g, f=[shop], l=side if s < 0 else None, r=side if s > 0 else None, b=[win(0, 2.8, 1.2, 3.4, bars=3)])
        h.mass(x0, x1, 2.4, 18, g, u2, f=[win(-2.6, 1.6, 1.0, 3.5), win(0.4, 1.6, 1.0, 3.5, lit=s > 0)] + ([win(3.0, 1.6, 0.8, 3.5, bars=1)] if s < 0 else []), l=upper if s < 0 else None, r=upper if s > 0 else None, b=[win(-2, 1.6, 1.0, 3.5), win(2, 1.6, 1.0, 3.5)])
        sd = "blf" if s < 0 else "frb"
        h.belt(x0, x1, 2.4, 18, g - 0.3, sd, size=0.6, far=s < 0)
        h.crowning(x0, x1, 2.4, 18, u2 - 0.4, sd, size=1.0)
        h.hip(x0 + (0 if s < 0 else 0.4), x1 - (0.4 if s < 0 else 0), 2.6, 17.8, u2 + 0.6, 4.4, 0.5, "convex")
        h.quoins(x0 if s < 0 else x1, 18, 0.2, g - 0.4, 1 if s < 0 else -1, -1, "IvoryStone", 1.6)
    # the turret at the right corner
    cx, cy, r = 12.3, 3.4, 1.95
    h.tower(cx, cy, r, 0, 23.4, {i: [win(0, 3.0, 0.42, 2.6, bars=1, cross=1, hood=None), win(0, 12.0, 0.42, 2.8, bars=1, cross=1, hood=None), win(0, 19.2, 0.45, 2.2, bars=1, cross=1, hood=None, lit=True, far=i in (0, 2, 7))] for i in (0, 2)} | {i: [win(0, 19.2, 0.45, 2.2, bars=1, cross=1, hood=None, far=False)] for i in (4, 6)}, mat="IvoryStone", solid=False)
    h.course(ngon(cx, cy, r, z=g - 0.2), 0.6, 0.35)
    h.course(ngon(cx, cy, r, z=18.0), 0.6, 0.35)
    h.cornice(ngon(cx, cy, r, z=23.0), 0.7)
    h.spire(cx, cy, 23.7, r + 0.7, 7.6, solid=False)
    h.banner(-4.7, -0.45, 18.4, 1.9, 7.4)
    h.banner(4.7, -0.45, 18.4, 1.9, 7.4)
    # green
    h.cypress(-6.4, 0.6, 0, 10.5, 1.2)
    h.cypress(6.4, 0.6, 0, 10.5, 1.2)
    h.trough(-13.0, 1.2, 0, 1.8, 1.6, 1.5, PINK)
    h.trough(10.4, 1.2, 0, 2.2, 1.6, 1.5, VIOLET)
    h.hang((-13.4, 1.5, u2 + 0.6), (-9.8, 1.5, u2 + 0.6), 2.6, PINK, far=True)
    h.climb(-14, 10, -90, [(-6.9, 0.4), (-6.5, 6), (-6.9, 11), (-4.4, 16)], 1.3, PINK)
    h.foot(-14, 14, 2.4, 18)
    h.foot(-5.2, 5.2, 0, 3)
    h.solid(-5.2, 5.2, 0, 18, BASE, 20.6)
    for s in (-1, 1):
        x0, x1 = sorted((s * 5.2, s * 14))
        h.solid(x0, x1, 2.4, 18, g, u2 + 0.6)
    h.solid(cx - 1.7, cx + 1.7, cy - 1.7, cy + 1.7, 0, 24)
    h.solid(-14, 14, 6.8, 18, BASE, g)
    h.solid(-14, 14, 2.4, 6.8, BASE, 0)
    h.solid(-4.6, 4.6, 5.0, 14.2, 20.6, 24.5)
    h.solid(-4.6, 4.6, -1.8, 0, 0, 1.0)
    h.save()


def VC2():
    """The rotunda: a round hall under the widest dome of the town, a porch with four columns, two low wings with roof gardens."""
    h = House("VC2", "Ivory", WHITE, 42)
    cy, r = 9.0, 8.0
    z1 = 13.6
    ap = r * math.cos(math.pi / 12)
    tall = lambda **k: win(0, 3.0, 1.15, 6.2, bars=2, cross=3, **k)
    h.tower(0, cy, r, 0, z1, {0: [door(0, 1.55, 6.4, z=1.2, step=False, lamp=0, colour="#1f6a70")], 1: [tall(lit=True)], 11: [tall(lit=True)], 2: [tall()], 10: [tall()], 5: [tall(hood=None)], 6: [door(0, 1.5, 6.0, colour="#8a5a34")], 7: [tall(hood=None)]}, sides=12, solid=False)
    h.run("WhiteAshlar", ngon(0, cy, r + 0.3, 12, 0), [(0, BASE), (0, -0.05)])
    h.course(ngon(0, cy, r, 12, 10.6), 0.6, 0.4)
    h.cornice(ngon(0, cy, r, 12, z1 - 0.4), 1.2, far=True)
    # the attic with round windows, then the dome
    r2 = 7.0
    h.tower(0, cy, r2, z1 + 0.7, z1 + 4.4, {i: [win(0, 0.7, 0.95, 0, "oculus", sill=False, lit=i % 3 == 0, far=i in (0, 1, 11, 3, 9))] for i in range(12)}, sides=12, mat="IvoryStone", solid=False)
    h.run(TRIM, ngon(0, cy, r, 12, z1 + 0.78), [(0.6, 0), (-1.4, 0)])
    h.cornice(ngon(0, cy, r2, 12, z1 + 4.0), 0.9)
    h.dome(0, cy, z1 + 4.6, 6.8, 6.4, ribs=12, rings=7, segments=24)
    # the porch: four columns, a pediment with the orbit
    p, w, hi = 1.2, 5.6, 10.4
    h.frame_steps(11.0, 2.9, p)
    h.deck(-5.8, 5.8, 0, 2.4, p, inlay=False)
    for x in (-4.9, -1.75, 1.75, 4.9):
        h.pillar(x, 0.8, p, hi, 0.68, 10)
    h.box("IvoryStone", -w, w, 0.1, 3.4, hi, hi + 1.0, skip="b", far=True)
    h.course([(-w, 3.4, hi + 0.3), (-w, 0.1, hi + 0.3), (w, 0.1, hi + 0.3), (w, 3.4, hi + 0.3)], 0.3, 0.14, False, BRASS)
    h.gable(-w, w, 0.1, 4.4, hi + 1.0, 2.9, "y", 0.5, front=(), back=())
    h.orbit((0, -0.1, hi + 2.1), 0.95)
    # the wings
    b = 9.6
    for s in (-1, 1):
        x0, x1 = (-12, -6.4) if s < 0 else (6.4, 12)
        side = [win(u, 2.4, 1.15, 3.6, bars=3, lit=u * s > 0, box=u < 0) for u in (-3.6, 3.6)]
        h.mass(x0, x1, 2.6, 16.6, 0, b, f=pair(0 - s * 0.2, 2.4, 0.85, 3.6, n=2), l=side if s < 0 else (), r=side if s > 0 else (), b=[win(0, 2.6, 1.2, 3.4, bars=3)], foot=True)
        h.crowning(x0, x1, 2.6, 16.6, b - 0.4, size=0.95)
        t = b + 0.55
        h.deck(x0, x1, 2.6, 16.6, t)
        q = [(x0 + 0.4, 3.0, t), (x1 - 0.4, 3.0, t)]
        h.rail(q, 2.4, every=5, style="stone")
        ox = x0 if s < 0 else x1
        h.parapet([(ox, 16.6, t), (ox, 2.6, t)] if s < 0 else [(ox, 2.6, t), (ox, 16.6, t)], 2.3, closed=False)
        h.solid(*((ox, ox + 0.8) if s < 0 else (ox - 0.8, ox)), 2.6, 16.6, t, t + 2.3)
        h.solid(x0, x1, 2.6, 16.6, BASE, t)
        h.trough((x0 + x1) / 2, 4.6, t, 3.4, 1.2, 1.4, PINK if s < 0 else VIOLET, far=True)
        h.cypress(ox - s * 1.6, 14.6, t, 7.6, 1.1)
        h.cypress(s * 6.6, 1.2, 0, 10, 1.2)
        h.hang((x0 + 0.6, 2.4, t + 0.1), (x1 - 0.6, 2.4, t + 0.1), 2.4, WHITE if s < 0 else PINK, far=True)
    for i in (1, 11):
        a = math.radians(-90 + (i + (0.5 if i == 1 else -0.5)) * 30)
        h.banner(math.cos(a) * r, cy + math.sin(a) * r, 12.8, 1.8, 6.6, math.degrees(a) + 90, 0.45)
    h.climb(12, 9.6, 90, [(-6.2, 0.4), (-5.8, 5), (-6.1, 10)], 1.1, PINK)
    q = 6.1
    h.solid(-q, q, cy - q, cy + q, BASE, z1 + 4.6)
    h.solid(-3.4, 3.4, cy - 7.7, cy + 7.7, BASE, z1 + 0.8)
    h.solid(-w, w, 0.1, 4.4, hi, hi + 1.2)
    h.solid(-5.8, 5.8, -1.6, 2.0, BASE, p - 0.05)
    for x in (-4.9, 4.9):
        h.solid(x - 0.7, x + 0.7, 0.1, 1.5, p, hi)
    h.save()


def VC3():
    """The town hall: five arches to walk under, tall windows, a long hipped roof and a bell tower with the orbit as its dial."""
    h = House("VC3", "Ivory", VIOLET, 43)
    g, t2 = 10.0, 18.2
    x0, x1 = -13, 5.8
    mid = (x0 + x1) / 2
    ops = [hole(u, 0, 1.5, 5.8, deep=0.9, mould=0.5, brass=True, dark="#7d705c") for u in (-7.4, -3.7, 0, 3.7, 7.4)]
    h.loggia(x0, x1, 0, 4.8, 0, g, ops, [win(-6.6, 2.2, 1.4, 4.0, bars=3), door(-2.2, 1.7, 5.9, colour="#8a5a34", step=False, lamp=0), door(2.2, 1.7, 5.9, colour="#8a5a34", step=False, lamp=0), win(6.6, 2.2, 1.4, 4.0, bars=3, lit=True)], 0.9, ends=([hole(0, 0, 1.4, 5.8, deep=0.9, mould=0.4)], None))
    h.wall((x1, 4.8), (x1, 0), 0, g, (), far=False)
    h.lamp(place((mid, 4.8, 6.6)), 1.3)
    for u in (-9.15, -5.55, -1.85, 1.85, 5.55, 9.0):
        h.pilaster(mid + u, 0, 0, 5.9, wide=1.0, out=0.42, mat="IvoryStone")
        h.pilaster(mid + u, 0, g + 0.4, t2 - 0.6, wide=0.8, out=0.35, mat="IvoryStone")
    h.mass(x0, x1, 4.8, 18, 0, g, f=None, r=None, l=[win(-3.0, 2.6, 1.05, 3.6), win(3.4, 2.6, 1.05, 3.6)], b=[win(-6, 2.6, 1.05, 3.6), door(0, 1.7, 5.8, colour="#1f6a70"), win(6, 2.6, 1.05, 3.6)])
    h.mass(x0, x1, 0, 18, g, t2, f=[win(u, 1.5, 1.15, 4.6, bars=2, cross=3, lit=u == -3.7) for u in (-7.4, -3.7)] + [french(0, 0.4, 1.3, 5.6, bars=3)] + [win(u, 1.5, 1.15, 4.6, bars=2, cross=3) for u in (3.7, 7.4)],
           l=[win(u, 1.5, 1.15, 4.6, cross=3, lit=u == 0) for u in (-5.6, 0, 5.6)], b=[win(u, 1.5, 1.15, 4.6, cross=3) for u in (-6, 0, 6)], r=None)
    h.wall((x1, 7.2), (x1, 18), g, t2, [door(-1.6, 1.4, 5.0, z=0.6, step=False, lamp=1, colour="#1f6a70"), win(3.0, 1.9, 1.0, 4.0)])
    h.belt(x0, x1, 0, 18, g - 0.4, "blf", 0.7, 0.4, far=True)
    h.crowning(x0, x1, 0, 18, t2 - 0.5, size=1.2)
    h.hip(x0, x1, 0, 18, t2 + 0.7, 5.6, 1.2)
    h.balcony(mid, 0, g + 0.35, 5.0, 2.2, style="stone", flowers=VIOLET)
    # the bell tower, x 5.8..13, y 0..7.2
    c0, c1, d = 5.8, 13.0, 7.2
    cm = (c0 + c1) / 2
    h.mass(c0, c1, 0, d, 0, g, f=[door(0, 1.7, 5.9, colour="#1f6a70", lamp=2)], r=[win(0, 2.6, 1.1, 3.6, box=True)], l=None, b=None)
    h.mass(c0, c1, 0, d, g, 26.0, f=[win(0, 1.7, 1.1, 4.4, cross=3, lit=True), win(0, 9.6, 2.0, 0, "oculus", sill=False, tones=("#2c7f88", "#174c56"))], r=[win(0, 1.7, 1.1, 4.4, cross=3), win(0, 10.4, 1.3, 0, "oculus", sill=False)], b=[win(0, 10.4, 1.3, 0, "oculus", sill=False)], l=[win(0, 10.4, 1.3, 0, "oculus", sill=False)])
    h.orbit((cm, 0.3, g + 11.6), 1.5, thick=0.07)
    for x, sx in ((c0, 1), (c1, -1)):
        h.quoins(x, 0, 0.6, 25.0, sx, 1, "IvoryStone", 2.1)
    h.belt(c0, c1, 0, d, g - 0.4, "fr", 0.7, 0.4, far=True)
    h.belt(c0, c1, 0, d, 18.0, size=0.5, out=0.3)
    h.crowning(c0, c1, 0, d, 25.6, size=1.0)
    z = 26.6
    arch_ = lambda: [hole(0, 0.0, 1.75, 3.2, deep=0.9, mould=0.45, brass=True, dark="#7d705c")]
    e = 0.35
    h.mass(c0 + e, c1 - e, e, d - e, z, z + 6.4, f=arch_(), b=arch_(), l=arch_(), r=arch_())
    i = e + 0.9
    for a, b in (((c1 - i, i), (c0 + i, i)), ((c0 + i, d - i), (c1 - i, d - i)), ((c0 + i, i), (c0 + i, d - i)), ((c1 - i, d - i), (c1 - i, i))):
        h.wall(a, b, z, z + 6.4, [cut(o) for o in arch_()], grid=0, far=False)
    h.deck(c0 + e, c1 - e, e, d - e, z + 0.03, far=False, inlay=False)
    h.ceiling(c0 + i, c1 - i, i, d - i, z + 6.3)
    h.m.lathe(BRASS, [(1.25, 0), (1.05, 0.35), (0.85, 1.2), (0.6, 1.7), (0, 1.95)], (cm, d / 2, z + 2.7), 10, smooth=60)
    h.m.cylinder(BRASS, (cm, d / 2, z + 4.5), (cm, d / 2, z + 6.3), 0.1, sides=4, caps=False)
    h.crowning(c0 + e, c1 - e, e, d - e, z + 6.0, size=0.9)
    h.hip(c0 + e, c1 - e, e, d - e, z + 6.9, 7.0, 1.0, "bell", solid=False)
    # the low room behind the tower, with a roof terrace
    h.mass(c0, c1, d, 18, 0, g, f=None, l=None, r=[win(-2.4, 2.6, 1.1, 3.6), win(2.4, 2.6, 1.1, 3.6, lit=True)], b=[win(0, 2.6, 1.1, 3.6)])
    h.crowning(c0, c1, d, 18, g - 0.4, "rb", 0.9)
    t = g + 0.55
    h.terrace(c0, c1, d, 18, t, "rb", 2.4)
    h.pergola(7.0, 12.0, 10.6, 16.6, t, 6.2, 2, 5, flowers=VIOLET)
    h.trough(10.0, 8.6, t, 4.0, 1.2, 1.4, WHITE)
    h.banner(cm - 2.65, -0.15, 17.4, 1.6, 6.6)
    h.banner(cm + 2.65, -0.15, 17.4, 1.6, 6.6)
    h.foot(x0, c1, 0, 18)
    h.climb(-13, 9, -90, [(-7.4, 0.4), (-7.0, 6), (-7.4, 12), (-5.6, 17.4)], 1.2, VIOLET)
    h.climb(13, 9, 90, [(-8.2, 0.4), (-7.9, 6), (-8.1, 11.5)], 0.9, VIOLET)
    h.cypress(-12.2, -1.3, 0, 10, 1.2)
    h.tub(6.6, -1.2, flowers=PINK)
    h.tub(12.2, -1.2, flowers=PINK)
    h.solid(x0, x1, 4.8, 18, BASE, g)
    h.solid(x0, c1, 0, 18, BASE, 0.05)
    h.solid(x0, x1, 0, 18, 8.4, t2 + 0.7)
    h.solid(c0, c1, 0, d, 0, 26.6)
    h.solid(c0, c1, d, 18, 0, t)
    h.solid(c0, c1, 0, d, z + 5.8, z + 7.4)
    h.save()


def VC4():
    """The winter garden: a high nave with a ribbed round roof and a giant window, two turrets with domes, gardens on the aisles."""
    h = House("VC4", "Ivory", YELLOW, 44)
    half, z = 6.0, 12.4
    rise = 6.4
    top = [(half * math.cos(math.pi * i / 12), z + rise * math.sin(math.pi * i / 12)) for i in range(13)]
    great = win(0, 1.0, 4.5, 8.0, bars=7, cross=3, deep=1.0, n=14, sill=False, tones=("#b5e4e4", "#2c7480"))
    h.wall((-half, 0), (half, 0), 0, z + rise, [great], top=top)
    h.wall((half, 16), (-half, 16), 0, z + rise, [win(0, 3.0, 3.2, 7.0, bars=5, cross=3, hood=None, n=10)], top=top)
    h.wall((-half, 16), (-half, 0), 0, z)
    h.wall((half, 0), (half, 16), 0, z)
    h.barrel(-half, half, 0, 16, z, rise, "y", 0.5, n=10, ribs=5)
    ring = outline(dict(great, half=5.0, rise=5.0, n=14))
    h.rim(BRASS, ring, [(0, 0), (0, 0.16), (0.2, 0.16), (0.2, 0)], place((0, 0, 1.0)), ao=False)
    h.rim(TRIM, outline(dict(great, half=5.45, rise=5.5, n=14)), [(0, 0), (0, 0.3), (0.3, 0.36), (0.3, 0)], place((0, 0, 1.0)))
    h.finial((0, -0.3, z + rise + 0.3), 0.5)
    h.orbit((0, 0.35, 10.6), 2.3, thick=0.06)
    # the brass fan of the great window
    for i in range(1, 6):
        a = math.pi * i / 6
        c, s = math.cos(a), math.sin(a)
        v = [(c * 2.4 - s * 0.08, 0.82, 9.0 + s * 2.4 + c * 0.08), (c * 2.4 + s * 0.08, 0.82, 9.0 + s * 2.4 - c * 0.08), (c * 4.5 + s * 0.08, 0.82, 9.0 + s * 4.5 - c * 0.08), (c * 4.5 - s * 0.08, 0.82, 9.0 + s * 4.5 + c * 0.08)]
        h.m.mesh(BRASS, v, [(0, 1, 2, 3)], ao=False)
    for x, y in ((-half, 16), (half, 16)):
        h.quoins(x, y, 0.2, z - 0.4, 1 if x < 0 else -1, -1, "IvoryStone", 1.7)
    # the porch
    h.p = "IvoryStone"
    h.mass(-2.6, 2.6, -1.2, 0.4, 0, 8.0, f=[door(0, 1.75, 5.0, z=0.5, step=False, lamp=0, colour="#1f6a70")], b=None, l=(), r=())
    h.gable(-2.6, 2.6, -1.2, 0.3, 8.0, 1.9, "y", 0.35, front=(), back=(), solid=False)
    h.box("WhiteAshlar", -3.4, 3.4, -2.6, 0, -0.05, 0.28, skip="db")
    h.box("WhiteAshlar", -3.0, 3.0, -1.9, 0, 0.28, 0.56, skip="db", far=True)
    for x in (-3.2, 3.2):
        h.lamp(place((x, 0, 6.6)), 1.15)
    h.p = "Ivory"
    # the aisles with gardens on top, and the turrets
    b = 9.4
    for s in (-1, 1):
        x0, x1 = (-11, -half) if s < 0 else (half, 11)
        side = [win(u, 2.2, 1.35, 3.9, bars=3, lit=u == 0) for u in (-4.0, 0, 4.0)]
        h.mass(x0, x1, 3.0, 16, 0, b, f=(), l=side if s < 0 else None, r=side if s > 0 else None, b=[win(0, 2.4, 1.2, 3.6, bars=3)])
        sd = "blf" if s < 0 else "frb"
        h.crowning(x0, x1, 3.0, 16, b - 0.4, sd, 0.9)
        t = b + 0.5
        h.deck(x0, x1, 3.0, 16, t)
        ox = x0 if s < 0 else x1
        p = [(ox, 16, t), (ox, 4.4, t)] if s < 0 else [(ox, 4.4, t), (ox, 16, t)]
        h.parapet(p, 2.3, closed=False)
        h.solid(*((ox, ox + 0.8) if s < 0 else (ox - 0.8, ox)), 3.0, 16, t, t + 2.3)
        h.solid(x0, x1, 3.0, 16, BASE, t)
        h.cypress(s * 9.0, 6.6, t, 7.0, 1.0)
        h.trough(s * 8.8, 12.6, t, 1.3, 4.6, 1.4, YELLOW if s < 0 else PINK, far=True)
        cx, cy, r = s * 8.8, 2.55, 2.55
        h.tower(cx, cy, r, 0, 16.2, {0: [win(0, 11.0, 0.55, 2.9, bars=1, lit=True)], 1: [win(0, 11.0, 0.55, 2.9, bars=1)], 7: [win(0, 11.0, 0.55, 2.9, bars=1)], 4: [win(0, 11.0, 0.55, 2.9, bars=1, hood=None)]}, mat="Ivory", solid=False)
        h.course(ngon(cx, cy, r, z=b - 0.3), 0.6, 0.35)
        h.banner(cx, 0.19, 8.2, 1.5, 5.6, off=0.4)
        h.cornice(ngon(cx, cy, r, z=15.8), 0.8)
        h.dome(cx, cy, 16.4, 2.55, 2.5, rings=4, solid=False)
        h.solid(cx - 2.1, cx + 2.1, cy - 2.1, cy + 2.1, 0, 17.6)
        h.solid(cx - 1.4, cx + 1.4, cy - 1.4, cy + 1.4, 17.6, 19)
        h.run("WhiteAshlar", ngon(cx, cy, r + 0.2, z=0), [(0, BASE), (0, -0.05)])
        h.hang((x0 + 0.4, 2.8, t + 0.1), (x1 - 0.4, 2.8, t + 0.1), 2.2, YELLOW if s < 0 else PINK, far=False)
        h.trough(s * 4.9, -1.0, 0, 2.6, 1.4, 1.5, YELLOW if s < 0 else PINK, far=True)
        h.climb(s * 11, 9.5, 90 * s, [(-6.2 * s, 0.4), (-5.8 * s, 5), (-6.1 * s, 10)], 1.0, PINK if s < 0 else YELLOW)
    h.foot(-half, half, 0, 16)
    for s in (-1, 1):
        x0, x1 = sorted((s * half, s * 11))
        h.foot(x0, x1, 3.0, 16)
    h.solid(-half, half, 0, 16, BASE, z + 0.4)
    h.solid(-2.6, 2.6, -1.2, 0, 0, 9)
    h.save()


ALL = [VC1, VC2, VC3, VC4]
