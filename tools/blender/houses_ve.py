"""Houses that break the row (GT-M03-S06.1, boards GT-S061 V03 and V04), VE1..VE8: each has an outline of its own, from a narrow tower
with a timber storey to a barrel hall, a rotunda, two towers with a bridge, a workshop with its hoist and a scholar's dome."""
from houses_lib import *

FLAT = dict(kind="flat", hood="bar")


def beam(h, x0, x1, y0, y1, z0, z1, colour=WOOD, far=False, skip=""):
    h.box("Paint", x0, x1, y0, y1, z0, z1, skip=skip, far=far, colour=colour)


def strut(h, a, b, r=0.16, colour=WOOD_DARK):
    h.m.cylinder("Paint", a, b, r, sides=4, caps=False, colour=colour)


def gallery(h, x0, x1, y, z, out=2.6, post=2.7, step=3.4, flowers=None):
    """A timber walk along a wall on brackets; post: how high its posts go (the next walk or the eaves rest on them)."""
    beam(h, x0, x1, y - out, y, z - 0.38, z, "#a5774a", True)
    beam(h, x0 - 0.05, x1 + 0.05, y - out - 0.12, y - out + 0.16, z - 0.62, z + 0.06, WOOD_DARK)
    n = max(2, round((x1 - x0) / step))
    for i in range(n + 1):
        x = x0 + 0.2 + (x1 - x0 - 0.4) * i / n
        strut(h, (x, y - 0.05, z - 2.5), (x, y - out + 0.25, z - 0.45), 0.2)
        beam(h, x - 0.17, x + 0.17, y - out + 0.02, y - out + 0.36, z, z + post, WOOD_DARK, skip="d")
    beam(h, x0, x1, y - out + 0.02, y - out + 0.32, z + 2.35, z + 2.6, WOOD_DARK)
    beam(h, x0, x1, y - out + 0.1, y - out + 0.24, z + 0.45, z + 0.6, WOOD_DARK, skip="lr")
    for s in (x0, x1 - 0.3):
        beam(h, s, s + 0.3, y - out + 0.3, y, z + 2.35, z + 2.6, WOOD_DARK)
    k = max(4, round((x1 - x0) / 1.05))
    for i in range(k):
        x = x0 + (x1 - x0) * (i + 0.5) / k
        beam(h, x - 0.16, x + 0.16, y - out + 0.12, y - out + 0.22, z + 0.55, z + 2.4, WOOD, skip="tdlr")
    h.far_box(x0, x1, y - out, y - out + 0.3, z, z + 2.5, WOOD, "db")
    if flowers:
        h.trough((x0 + x1) / 2, y - out - 0.35, z + 1.9, (x1 - x0) * 0.62, 0.7, 0.8, flowers, hang=1.6)
        h.lump(((x0 + x1) / 2, y - out - 0.4, z + 2.1), ((x1 - x0) * 0.3, 0.8, 0.9), flowers)


def eaves(h, x0, x1, y0, y1, z, out=1.6, step=2.2):
    """Rafters that carry a wide roof: a dark timber shadow under it."""
    beam(h, x0 - out, x1 + out, y0 - out, y1 + out, z - 0.06, z + 0.1, "#7a5535")
    for s, n in ((0, x1 - x0), (1, y1 - y0)):
        k = max(2, round(n / step))
        for i in range(k + 1):
            t = i / k
            if s == 0:
                beam(h, x0 + n * t - 0.14, x0 + n * t + 0.14, y0 - out + 0.1, y0, z - 0.4, z, WOOD_DARK, skip="tb")
            else:
                for a, b in ((x0 - out + 0.1, x0), (x1, x1 + out - 0.1)):
                    beam(h, a, b, y0 + n * t - 0.14, y0 + n * t + 0.14, z - 0.4, z, WOOD_DARK, skip="t")


def VE1():
    """The narrow tower: three storeys, the last one of timber and wider than the house, under a tall bell roof."""
    h = House("VE1", "Ivory", PINK, 31)
    a, b, c = 9.0, 15.6, 22.0
    h.mass(-5.5, 5.5, 0, 12, 0, b, f=[door(-2.2, 1.6, 5.4, colour="#1f6a70"), win(2.6, 2.4, 1.25, 3.4, bars=3, box=True), win(-2.6, 10.3, 1.1, 2.9), win(2.6, 10.3, 1.1, 2.9, lit=True)], l=[win(0, 2.6, 0.95, 3.2), win(-2.6, 10.3, 0.95, 2.8), win(2.6, 10.3, 0.95, 2.8)], r=[win(-2.4, 2.6, 0.95, 3.2, box=True), win(0, 10.3, 0.95, 2.8)], b=[win(0, 2.6, 0.95, 3.2), win(0, 10.3, 0.95, 2.8)], foot=True)
    h.belt(-5.5, 5.5, 0, 12, a, size=0.5)
    h.quoins(-5.5, 0, 0, b - 1.4, 1, 1)
    h.quoins(5.5, 0, 0, b - 1.4, -1, 1)
    for x in (-5.0, -1.7, 1.7, 5.0):
        strut(h, (x, 0, b - 2.2), (x, -1.45, b - 0.2), 0.24)
    beam(h, -6.9, 6.9, -1.5, 13.0, b - 0.35, b, WOOD_DARK, True)
    h.p = "IvorySand"
    h.mass(-6.7, 6.7, -1.3, 12.8, b, c, f=[win(-4.2, 1.6, 0.95, 3.0, **FLAT), win(0, 1.6, 1.5, 3.0, bars=3, lit=True, **FLAT), win(4.2, 1.6, 0.95, 3.0, **FLAT)], l=[win(-3, 1.6, 0.95, 3.0, **FLAT), win(3, 1.6, 0.95, 3.0, **FLAT)], r=[win(-3, 1.6, 0.95, 3.0, **FLAT), win(3, 1.6, 0.95, 3.0, **FLAT)], b=[win(-2.6, 1.6, 0.95, 3.0, **FLAT), win(2.6, 1.6, 0.95, 3.0, **FLAT)])
    for x in (-6.6, -2.3, 2.3, 6.6):
        beam(h, x - 0.22, x + 0.22, -1.48, -1.28, b, c, WOOD_DARK, skip="tdb")
    for x in (-6.9, 6.72):
        for y in (-1.3, 3.2, 8.2, 12.6):
            beam(h, x, x + 0.18, y, y + 0.42, b, c, WOOD_DARK, skip="td")
    beam(h, -6.9, 6.9, -1.5, -1.28, b + 1.0, b + 1.3, WOOD_DARK, skip="b")
    for s in (-1, 1):
        strut(h, (s * 6.4, -1.4, b + 1.2), (s * 2.5, -1.4, b + 0.1), 0.13)
    eaves(h, -6.7, 6.7, -1.3, 12.8, c)
    h.hip(-6.7, 6.7, -1.3, 12.8, c + 0.1, 9.4, 1.8, "bell")
    h.sign(-5.0, 0, 8.0, "book")
    h.climb(-5.5, 6, -90, [(4.0, 0.4), (3.6, 5), (4.0, 9), (0.5, 13.4)], 1.2, PINK)
    h.tub(-4.9, -1.2, flowers=WHITE)
    h.solid(-5.5, 5.5, 0, 12, BASE, b)
    h.solid(-6.9, 6.9, -1.5, 13, b - 0.3, c)
    h.save()


def VE2():
    """The barrel hall: a long round roof between two low wings with terraces, and one great window over the door."""
    h = House("VE2", "Ivory", WHITE, 32)
    a, t, b = 7.8, 8.3, 11.0
    arch = [(5.0 * math.cos(math.pi * i / 10), b + 5.0 * math.sin(math.pi * i / 10)) for i in range(11)]
    h.wall((-5, 0), (5, 0), 0, b + 5, [door(0, 1.9, 5.0, colour="#8a5a34", lamp=2), win(0, 8.6, 3.2, 2.6, bars=7, cross=3, lit=True)], top=arch)
    h.wall((5, 17), (-5, 17), 0, b + 5, [win(0, 8.0, 2.4, 2.6, bars=5, cross=3)], top=arch)
    h.wall((5, 0), (5, 17), 0, b, [win(u, 8.9, 0.8, 1.0) for u in (-5.5, 0, 5.5)])
    h.wall((-5, 17), (-5, 0), 0, b, [win(u, 8.9, 0.8, 1.0) for u in (-5.5, 0, 5.5)])
    h.foot(-5, 5, 0, 17)
    h.barrel(-5, 5, 0, 17, b, 5.3, n=10, ribs=5, solid=False)
    for s in (-1, 1):
        x0, x1 = sorted((s * 5, s * 10))
        h.pilaster(s * 4.9, 0, 0, b + 0.3, wide=1.3, out=0.5, mat="IvoryStone")
        h.mass(x0, x1, 2.5, 15, 0, a, f=[win(0, 2.2, 1.2, 3.4, bars=3, box=s < 0, lit=s > 0)], l=[win(-3, 2.4, 0.95, 3.0), win(3, 2.4, 0.95, 3.0)] if s < 0 else None, r=[win(-3, 2.4, 0.95, 3.0), win(3, 2.4, 0.95, 3.0)] if s > 0 else None, b=[win(0, 2.4, 0.95, 3.0)], foot=True)
        h.crowning(x0, x1, 2.5, 15, a - 0.4, "blf" if s < 0 else "frb", 0.8)
        h.terrace(x0, x1, 2.5, 15, t, "blf" if s < 0 else "frb", 2.3, solids="")
        h.trough(s * 7.6, 4.0, t, 3.2, 1.2, 1.3, WHITE if s < 0 else PINK, far=True)
        h.cypress(s * 8.8, 13.4, t, 7.0, 1.05)
        h.hang((x0 + 0.4, 2.3, t + 2.2), (x1 - 0.4, 2.3, t + 2.2), 2.2, WHITE if s < 0 else PINK, far=True)
        h.solid(x0, x1, 2.5, 15, BASE, t)
    h.orbit((0, -0.55, 7.0), 0.95)
    h.frame_steps(5.4, 1.8, 0.8)
    h.solid(-5, 5, 0, 17, BASE, b)
    h.solid(-4.3, 4.3, -0.3, 17.3, b, b + 3.2)
    h.solid(-2.4, 2.4, -0.3, 17.3, b + 3.2, b + 5.2)
    h.save()


def VE3():
    """The rotunda: a round house with a walk around its first floor and a low dome, its back in a plain wing with a garden on top."""
    h = House("VE3", "IvorySand", VIOLET, 33)
    a, t, c, n = 8.8, 9.3, 15.6, 12
    h.p = "Ivory"
    h.mass(-9, 9, 8, 17, 0, a, f=[win(-7.6, 2.4, 0.85, 3.2, box=True), win(7.6, 2.4, 0.85, 3.2)], l=[win(0, 2.4, 1.0, 3.2)], r=[win(0, 2.4, 1.0, 3.2, box=True)], b=[win(u, 2.4, 1.0, 3.2) for u in (-5.5, 0, 5.5)], foot=True)
    h.crowning(-9, 9, 8, 17, a - 0.4, size=0.8)
    h.terrace(-9, 9, 8, 17, t, "rbl", 2.3)
    h.p = "IvorySand"
    w = lambda lit=False, **k: [win(0, 2.3, 0.95, 3.3, lit=lit, **k)]
    h.tower(0, 7, 7, BASE, 0, sides=n, skip=(5, 6, 7), solid=False, mat="WhiteAshlar", far=False)
    p = h.tower(0, 7, 7, 0, a, {0: [door(0, 1.35, 5.2, colour="#1f6a70")], 1: w(), 2: w(True), 3: w(), 9: w(), 10: w(box=True), 11: w(True)}, n, skip=(5, 6, 7), solid=False)
    h.cornice([(q[0], q[1], a - 0.4) for q in p], 1.0, far=True)
    h.m.lathe("WhiteAshlar", [(8.4, 0), (8.4, 0.5), (4, 0.5)], (0, 7, a), n, (-90 - 180 / n, 270 - 180 / n), smooth=20)
    h.m.lathe(TRIM, [(6.6, -1.5), (8.4, 0)], (0, 7, a), n, (-90 - 180 / n, 270 - 180 / n), smooth=20)
    h.f.lathe("Paint", [(7, -1.2), (8.4, 0), (8.4, 3.0)], (0, 7, a), n, (-90 - 180 / n, 270 - 180 / n), smooth=20, colour=HEX["IvoryStone"])
    h.rail([(q[0], q[1], t) for q in ngon(0, 7, 8.1, n)][9:] + [(q[0], q[1], t) for q in ngon(0, 7, 8.1, n)][:5], 2.5, False, 4.4, True, "brass", far=False)
    h.tower(0, 7, 6, t, c, {i: [french(0, 0.2, 0.95, 3.6, lit=i % 3 == 0)] if i not in (4, 8) else () for i in range(n)}, n, solid=False)
    h.cornice([(q[0], q[1], c - 0.5) for q in ngon(0, 7, 6, n)], 0.9, far=True)
    h.dome(0, 7, c + 0.3, 6.1, 4.0, ribs=12, rings=5, segments=24, solid=False, finial=False)
    h.tower(0, 7, 1.5, c + 4.2, c + 6.6, sides=6, mat="IvoryStone", solid=False)
    h.spire(0, 7, c + 6.6, 2.0, 2.6, 6, solid=False)
    h.hang((-4.5, 1.1, t + 0.3), (-1.0, -1.1, t + 0.3), 2.6, VIOLET, far=True, bloom=1)
    h.hang((1.0, -1.1, t + 0.3), (4.5, 1.1, t + 0.3), 2.6, VIOLET, far=True, bloom=1)
    h.trough(-7.6, 13, t, 1.4, 5.0, 1.3, WHITE, far=True)
    h.cypress(7.6, 15.4, t, 7.6, 1.1)
    h.cypress(-7.6, 9.4, t, 6.4, 1.0)
    for s in (-1, 1):
        h.tub(s * 2.6, -1.2)
    h.solid(-9, 9, 8, 17, BASE, t)
    h.solid(-6, 6, 1.6, 12.4, BASE, t)
    h.solid(-3.4, 3.4, 0.2, 1.6, BASE, t)
    h.solid(-5.2, 5.2, 1.8, 12.2, t, c + 1.6)
    h.solid(-3.6, 3.6, 3.4, 10.6, c + 1.6, c + 4.2)
    h.solid(-1.4, 1.4, 5.6, 8.4, c + 4.2, c + 7)
    h.save()


def VE4():
    """Two towers and the bridge between them over a small court: one hipped, one with a dome."""
    h = House("VE4", "Ivory", YELLOW, 34)
    b0, b1, c, d = 9.6, 15.6, 21.4, 17.2
    k = [win(0, 2.4, 1.1, 3.4, box=True), win(0, 10.6, 1.0, 2.9)]
    h.mass(-10, -3.4, 0, 10, 0, c, f=k + [win(0, 17.0, 1.3, 2.6, bars=3, lit=True)], l=[win(-2.4, 2.4, 0.95, 3.2), win(2.4, 10.6, 0.95, 2.9), win(0, 17.0, 0.95, 2.6)], r=[win(-3.2, 17.0, 0.95, 2.6), win(2.6, 17.0, 0.95, 2.6), door(0.6, 1.4, 5.2, colour="#1f6a70", step=False)], b=[win(0, 10.6, 0.95, 2.9), win(0, 17.0, 0.95, 2.6)], foot=True)
    h.p = "IvoryBlush"
    h.mass(3.4, 10, 0, 10, 0, d, f=[win(0, 2.4, 1.1, 3.4, lit=True), win(0, 10.8, 1.3, 3.2, bars=3, box=True)], r=[win(-2.4, 2.4, 0.95, 3.2, box=True), win(2.4, 2.4, 0.95, 3.2), win(0, 10.8, 0.95, 3.0)], l=[win(0.6, 2.4, 0.95, 3.2)], b=[win(0, 10.8, 0.95, 3.0)], foot=True)
    h.p = "Ivory"
    for x0, x1, z in ((-10, -3.4, c), (3.4, 10, d)):
        h.belt(x0, x1, 0, 10, 8.9, size=0.45)
        h.crowning(x0, x1, 0, 10, z - 0.4, size=0.85)
    h.hip(-10, -3.4, 0, 10, c + 0.4, 5.4, 1.1, "bell")
    h.deck(3.4, 10, 0, 10, d + 0.45, inlay=False)
    h.dome(6.7, 5, d + 0.45, 3.1, 2.9, drum=1.0)
    # the bridge, y 2..8
    h.wall((-3.4, 2), (3.4, 2), 0, b1, [hole(0, 0, 2.7, 5.2, deep=0.8), *pair(0, 10.6, 0.7, 2.9, n=3)])
    h.wall((3.4, 8), (-3.4, 8), 0, b1, [hole(0, 0, 2.7, 5.2, deep=0.8), *pair(0, 10.6, 0.7, 2.9, n=3)], far=False)
    h.wall((3.4, 2.8), (-3.4, 2.8), 0, b0, [cut(hole(0, 0, 2.7, 5.2))], far=False)
    h.wall((-3.4, 7.2), (3.4, 7.2), 0, b0, [cut(hole(0, 0, 2.7, 5.2))], far=False)
    h.ceiling(-3.4, 3.4, 2, 8, b0 - 1.2)
    h.deck(-3.4, 3.4, 0, 14, 0.05, far=False, inlay=False)
    h.crowning(-3.4, 3.4, 2, 8, b1 - 0.4, "f", 0.7)
    h.crowning(-3.4, 3.4, 2, 8, b1 - 0.4, "b", 0.7, far=False)
    h.deck(-3.4, 3.4, 2, 8, b1 + 0.3, inlay=False)
    h.parapet([(-3.4, 2, b1 + 0.3), (3.4, 2, b1 + 0.3)], 1.9, False, line=False)
    h.parapet([(3.4, 8, b1 + 0.3), (-3.4, 8, b1 + 0.3)], 1.9, False, line=False, far=False)
    h.hang((-3.0, 1.9, b1 + 2.0), (3.0, 1.9, b1 + 2.0), 3.0, YELLOW, far=True)
    h.m.lathe("LampLit", [(0, -0.4), (0.4, -0.1), (0.4, 0.3), (0, 0.6)], (0, 5, 7.0), 6, smooth=60, ao=False)
    h.m.cylinder(BRASS, (0, 5, 7.5), (0, 5, b0 - 1.2), 0.06, sides=3, caps=False, ao=False)
    h.banner(-6.7, 0, 15.6, 2.2, 5.2)
    h.climb(10, 5, 90, [(3.6, 0.4), (3.2, 5), (3.6, 9), (1.0, 14)], 1.2, YELLOW)
    h.cypress(-2.2, 11.4, 0, 8.0, 1.1, pot=False, far=False)
    h.tub(-3.9, -1.2)
    h.tub(3.9, -1.2, flowers=WHITE)
    h.solid(-10, -3.4, 0, 10, BASE, c)
    h.solid(-9.4, -4.0, 0.6, 9.4, c, c + 3.2)
    h.solid(3.4, 10, 0, 10, BASE, d + 0.45)
    h.solid(4.2, 9.2, 2.5, 7.5, d + 0.45, d + 3.6)
    h.solid(-3.4, 3.4, 2, 8, b0 - 1.4, b1 + 0.3)
    h.solid(-3.4, 3.4, 0, 14, BASE, 0.05)
    h.save()


def VE5():
    """The workshop: a wide gable with an open front, a timber hoist under its point and a lean-to full of light."""
    h = House("VE5", "IvorySand", YELLOW, 35)
    a, r = 9.6, 7.0
    gate = hole(0, 0, 3.6, 5.4, "segment", deep=0.8, hood="key", dark="#8a7355")
    h.mass(-7, 7, 0, 17, 0, a, f=[gate], l=[win(-5, 2.6, 1.1, 3.6, **FLAT), win(0, 2.6, 1.1, 3.6, **FLAT), win(5, 2.6, 1.1, 3.6, **FLAT)], r=None, b=[win(-3.4, 2.6, 1.1, 3.6, **FLAT), win(3.4, 2.6, 1.1, 3.6, **FLAT)], foot=True)
    h.wall((7, 0), (7, 17), 0, a, ())
    h.gable(-7, 7, 0, 17, a, r, over=1.3, front=[win(0, 1.0, 1.45, 1.6, kind="oculus", bars=3)], back=[win(0, 1.0, 1.2, 1.2, kind="oculus")])
    lamp = Vector((0, 4, 5.4))
    for o in h.room(-4.2, 4.2, 0.02, 8.0, 0, 7.2):
        o["gt_ao"] = 0
        h.m.tint(o, lambda co: tuple(max(0.2, v * min(1, 1.15 - 0.05 * (co - lamp).length)) for v in (1.0, 0.84, 0.62)))
    h.m.ball("LampLit", (0, 5.2, 3.9), 0.95, 10, 7, ao=False)  # the piece on the bench: an orbit ring around a core
    for t, s in ((20, 1.0), (-35, 0.9), (80, 0.95)):
        o = h.m.lathe(BRASS, [(1.75 * s, -0.09), (1.95 * s, -0.09), (1.95 * s, 0.09), (1.75 * s, 0.09), (1.75 * s, -0.09)], (0, 0, 0), 20, ao=False)
        o.data.transform(Matrix.Translation((0, 5.2, 3.9)) @ Matrix.Rotation(math.radians(t), 4, "X") @ Matrix.Rotation(math.radians(t * 2), 4, "Y"))
    beam(h, -2.6, 2.6, 4.2, 6.4, 0.9, 1.3, WOOD)
    for x in (-2.2, 2.2):
        beam(h, x - 0.2, x + 0.2, 4.4, 6.2, 0, 0.9, WOOD_DARK, skip="td")
    # the hoist
    beam(h, -0.3, 0.3, -5.4, 1.0, a + 4.4, a + 5.0, WOOD_DARK, True)
    for s in (-1, 1):
        strut(h, (s * 0.25, -0.1, a + 2.4), (s * 0.15, -3.9, a + 4.5), 0.2)
    h.m.lathe(BRASS, [(0, -0.2), (0.7, -0.2), (0.55, 0), (0.7, 0.2), (0, 0.2)], (0, -4.8, a + 4.0), 10, axis=(1, 0, 0), ao=False, smooth=30)
    h.m.cylinder("Paint", (0, -5.4, a + 4.0), (0, -5.4, 8.6), 0.08, sides=4, caps=False, colour="#d9c79c", ao=False)
    beam(h, -1.1, 1.1, -6.5, -4.3, 6.4, 8.4, WOOD, True)
    for z in (6.7, 7.9):
        beam(h, -1.16, 1.16, -6.56, -4.24, z, z + 0.22, "#b78d4a", skip="td")
    # timber frame of the front
    for s in (-1, 1):
        beam(h, *sorted((s * 6.95, s * 6.45)), -0.18, 0.02, 0.9, a, WOOD_DARK, skip="tdb")
        beam(h, *sorted((s * 4.5, s * 4.1)), -0.18, 0.02, 0.0, a, WOOD_DARK, skip="tdb")
    beam(h, -7, 7, -0.2, 0.02, a - 0.5, a, WOOD_DARK, True, skip="b")
    # the lean-to with its glass, x 7..11
    h.mass(7, 11.4, 3, 15, 0, 6.4, f=[win(0, 2.2, 1.3, 3.0, bars=3, lit=True, **FLAT)], r=[win(-3.6, 2.2, 1.4, 3.0, bars=4, lit=True, **FLAT), win(0, 2.2, 1.4, 3.0, bars=4, **FLAT), win(3.6, 2.2, 1.4, 3.0, bars=4, lit=True, **FLAT)], l=None, b=[win(0, 2.2, 1.0, 3.0, **FLAT)], foot=True)
    v = [(7, 2.4, a - 0.5), (7, 15.6, a - 0.5), (12.2, 15.6, 6.2), (12.2, 2.4, 6.2)]
    o = h.m.mesh(ROOF, v + [(p[0], p[1], p[2] - 0.35) for p in v], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 4, 7, 3), (3, 7, 6, 2), (2, 6, 5, 1)])
    h.far(v, [(3, 2, 1, 0)], ROOF)
    h.wall((7, 3), (11.4, 3), 6.4, a - 0.5, (), top=[(-2.2, a - 0.5 - 6.4)], far=False)
    h.wall((11.4, 15), (7, 15), 6.4, a - 0.5, (), top=[(2.2, a - 0.5 - 6.4)], far=False)
    h.m.solid_frame(Matrix.Translation((9.6, 9, 7.5)) @ Matrix.Rotation(math.atan2(a - 6.7, 5.2), 4, "Y"), (6.0, 13.2, 0.5))
    for x, z in ((-5.7, 0), (-5.7, 1.7)):
        beam(h, x - 0.95, x + 0.95, -2.4, -0.6, z, z + 1.65, WOOD if z else "#8a6a42", skip="d")
    h.m.lathe("Paint", [(0.75, 0), (0.95, 1.2), (0.75, 2.4), (0, 2.4)], (5.8, -1.5, 0), 9, smooth=40, colour="#8a5c38")
    h.m.lathe(BRASS, [(0.93, 0.8), (1.0, 0.8), (1.0, 1.0), (0.95, 1.0)], (5.8, -1.5, 0), 9, smooth=40, ao=False)
    h.sign(-5.0, 0, 8.4, "star")
    h.solid(-7, 7, 8.2, 17, BASE, a)
    h.solid(-7, -4.2, 0, 8.2, BASE, a)
    h.solid(4.2, 7, 0, 8.2, BASE, a)
    h.solid(-4.2, 4.2, 0, 8.2, 7.2, a)
    h.solid(-4.2, 4.2, 0, 8.2, BASE, 0.02)
    h.solid(7, 11.4, 3, 15, BASE, 6.4)
    h.save()


def VE6():
    """A house around a court: a tall wing, a low wing behind an arcade, and a garden wall with a gate."""
    h = House("VE6", "IvoryBlush", PINK, 36)
    a, b = 14.6, 9.0
    h.mass(-11, -3, 0, 18, 0, a, f=[win(0, 2.4, 1.35, 3.6, bars=3, box=True), french(0, 9.6, 1.1, 3.4, balc=4.4, lit=True)], l=[win(-5.5, 2.4, 0.95, 3.2), win(0, 9.6, 0.95, 2.9), win(5.5, 2.4, 0.95, 3.2)], r=[win(-6.0, 2.4, 0.95, 3.2), win(-6.0, 9.6, 0.95, 2.9), win(-1.5, 9.6, 0.95, 2.9), door(-1.6, 1.5, 5.2, colour="#8a5a34", step=False), win(5.4, 10.8, 0.9, 2.0)], b=[win(0, 2.4, 0.95, 3.2), win(0, 9.6, 0.95, 2.9)], foot=True)
    h.belt(-11, -3, 0, 18, 8.7, size=0.4)
    h.balcony(-7, 0, 9.5, 5.0, 2.2, flowers=PINK)
    h.gable(-11, -3, 0, 18, a, 4.8, over=1.1, front=[win(0, 0.9, 0.8, 1.0, kind="oculus")], back=())
    # the low wing, x -3..11, y 11..18, with an arcade before it
    h.loggia(-3, 11, 10, 3.2, 0, b - 0.6, [hole(u, 0, 1.75, 4.6, deep=0.8) for u in (-4.6, 0, 4.6)], back=[door(0, 1.4, 5.0, step=False, lamp=0), win(-4.6, 2.2, 1.0, 3.0), win(4.6, 2.2, 1.0, 3.0, lit=True)], ends=(None, ()))
    h.wall((11, 13.2), (11, 18), 0, b, [win(0, 2.4, 0.95, 3.0)])
    h.wall((11, 10), (11, 13.2), b - 0.6, b, ())
    h.wall((-3, 10), (11, 10), b - 0.6, b, ())
    h.wall((11, 18), (-3, 18), 0, b, [win(u, 2.4, 0.95, 3.0) for u in (-4.6, 0, 4.6)])
    h.foot(-3, 11, 10, 18)
    h.gable(-3, 11, 10, 18, b, 3.8, axis="x", over=0.9, front=[win(0, 0.6, 0.7, 0.8, kind="oculus")], back=())
    # the court and its wall
    h.deck(-3, 11, 0, 10, 0.05, far=True)
    h.box("IvoryBlush", 10.2, 11, 0, 10, -2, 3.6, far=True)
    h.box(TRIM, 10.0, 11.2, 0, 10, 3.6, 4.0, skip="", far=True)
    for x0, x1 in ((-3, 1.4), (6.0, 11)):
        h.box("IvoryBlush", x0, x1, 0, 0.8, -2, 3.6, far=True)
        h.box(TRIM, x0, x1, -0.2, 1.0, 3.6, 4.0, skip="", far=True)
    h.wall((1.4, 0), (6.0, 0), 0, 8.4, [hole(0, 0, 1.55, 4.8, deep=0.8)], top=[(2.3, 6.9), (0, 8.4), (-2.3, 6.9)])
    h.wall((6.0, 0.8), (1.4, 0.8), 0, 8.4, [cut(hole(0, 0, 1.55, 4.8))], top=[(2.3, 6.9), (0, 8.4), (-2.3, 6.9)], far=False)
    for s in (-1, 1):
        v = [(3.7, -0.3, 8.5), (3.7, 1.1, 8.5), (3.7 + s * 2.8, 1.1, 6.7), (3.7 + s * 2.8, -0.3, 6.7)]
        q = [(3, 2, 1, 0)] if s > 0 else [(0, 1, 2, 3)]
        h.m.mesh(ROOF, v, q)
        h.m.mesh(TRIM, [(p[0], p[1], p[2] - 0.05) for p in v], [q[0][::-1]])
        h.far(v, q, ROOF)
    h.m.cylinder("Paint", (7.6, 5.2, 0), (7.2, 5.4, 4.6), 0.34, sides=6, caps=False, colour=WOOD_DARK)
    for d, z, r in (((-1.2, 0.3), 6.3, 2.0), ((1.1, -0.6), 6.9, 2.1), ((0.1, 1.3), 7.7, 1.7)):
        h.m.cylinder("Paint", (7.2, 5.4, 4.3), (7.2 + d[0], 5.4 + d[1], z - 0.3), 0.16, sides=4, caps=False, colour=WOOD_DARK)
        h.green((7.2 + d[0], 5.4 + d[1], z), (r, r, r * 0.72), 24, 1.15, PINK, blossom=0.5)
    h.lump((7.2, 5.5, 6.8), (2.9, 2.9, 2.0), PINK)
    h.table(1.6, 5.4, 0.05)
    h.trough(6.0, 1.7, 0, 5.0, 1.1, 1.2, WHITE)
    h.climb(-11, 9, -90, [(6.0, 0.4), (5.6, 6), (6.0, 11)], 1.3, PINK)
    h.hang((-2.6, -0.2, 3.9), (1.0, -0.2, 3.9), 2.2, PINK, far=True)
    h.solid(-11, -3, 0, 18, BASE, a)
    h.solid(-3, 11, 13.2, 18, BASE, b)
    h.solid(-3, 11, 10, 13.2, b - 1.4, b)
    h.solid(-3, 11, 0, 13.2, BASE, 0.05)
    h.solid(10.2, 11, 0, 13.2, 0, 4)
    h.solid(-3, 2.1, 0, 0.8, 0, 4)
    h.solid(5.3, 10.2, 0, 0.8, 0, 4)
    h.save()


def VE7():
    """Two timber walks across a cream front under wide eaves, and a roof garden beside them (board V03, the roof streets)."""
    h = House("VE7", "Ivory", PINK, 37)
    a, b, c, t = 7.6, 14.0, 20.0, 13.6
    h.mass(-9.5, 3.5, 0, 14, 0, c, f=[door(-3.6, 1.6, 5.2, "flat", colour="#1f6a70", hood="bar"), win(2.4, 2.0, 1.7, 3.6, bars=4, lit=True, **FLAT), french(-3.6, a + 0.1, 1.2, 4.4, "flat", hood=None), french(0.2, a + 0.1, 1.2, 4.4, "flat", hood=None, lit=True), win(3.9, a + 1.6, 0.9, 2.9, **FLAT), french(-1.8, b + 0.1, 1.2, 4.2, "flat", hood=None, lit=True), win(-4.6, b + 1.5, 0.9, 2.8, **FLAT), win(2.6, b + 1.5, 0.9, 2.8, **FLAT)], l=[win(-4, 2.4, 0.95, 3.2), win(0, 9.2, 0.95, 2.9), win(4, 15.4, 0.95, 2.8)], r=[win(-3.6, 15.4, 0.95, 2.8), door(3.4, 1.2, 4.8, "flat", z=t, step=False, lamp=0, colour="#8a5a34")], b=[win(-3, 2.4, 0.95, 3.2), win(3, 9.2, 0.95, 2.9), win(-3, 15.4, 0.95, 2.8)], foot=True)
    gallery(h, -9.5, 3.5, 0, a, 2.7, b - a - 0.4, flowers=None)
    gallery(h, -9.5, 3.5, 0, b, 2.7, c - b - 0.2, flowers=PINK)
    eaves(h, -9.5, 3.5, 0, 14, c, 3.0)
    h.hip(-9.5, 3.5, 0, 14, c + 0.1, 5.0, 3.1, "straight")
    h.p = "IvorySand"
    h.mass(3.5, 10, 1.5, 14, 0, t - 0.5, f=[h.shop(6.75, 2.2, "fruit", 6.75, 5.6, 3.6, y=1.5, sign="cup"), win(0, 9.4, 1.0, 2.4, box=True, **FLAT)], r=[win(-3, 2.4, 0.95, 3.2, **FLAT), win(2, 8.6, 0.95, 2.6, **FLAT)], l=None, b=[win(0, 8.6, 0.95, 2.6, **FLAT)], foot=True)
    h.crowning(3.5, 10, 1.5, 14, t - 0.9, "frb", 0.8)
    h.terrace(3.5, 10, 1.5, 14, t, "frb", 2.3, solids="fr")
    h.pergola(4.2, 9.4, 7.6, 13.2, t, 6.0, 2, 6, stone=False, flowers=VIOLET)
    h.trough(6.9, 3.0, t, 4.6, 1.2, 1.3, VIOLET, far=True)
    h.hang((4.0, 1.3, t + 2.2), (9.6, 1.3, t + 2.2), 2.0, VIOLET, far=True, bloom=1)
    h.climb(10, 8, 90, [(4.4, 0.4), (4.0, 5), (4.4, 9), (2.0, 12)], 1.2, PINK)
    h.tub(-8.0, -1.2)
    h.solid(-9.5, 3.5, 0, 14, BASE, c)
    h.solid(-11, 5, -1.5, 15.5, c, c + 1.6)
    h.solid(-8.4, 2.4, 2, 12, c + 1.6, c + 3.8)
    h.solid(-9.5, 3.5, -2.7, 0, a - 0.5, a)
    h.solid(-9.5, 3.5, -2.7, 0, b - 0.5, b)
    h.solid(3.5, 10, 1.5, 14, BASE, t)
    h.save()


def VE8():
    """The scholar's house: a garden terrace, a round study and on it a little observatory with its glass open to the sky."""
    h = House("VE8", "Ivory", VIOLET, 38)
    a, t, c, n = 9.0, 9.5, 17.0, 10
    h.mass(-8, 8, 0, 16, 0, a, f=[win(-5.2, 2.0, 1.7, 3.6, "pointed", bars=4, lit=True), door(0, 1.7, 5.0, "pointed", colour="#1f6a70", lamp=2), win(5.2, 2.0, 1.7, 3.6, "pointed", bars=4)], l=[win(-4, 2.4, 0.95, 3.2), win(4, 2.4, 0.95, 3.2, box=True)], r=[win(-4, 2.4, 0.95, 3.2), win(4, 2.4, 0.95, 3.2)], b=[win(u, 2.4, 0.95, 3.2) for u in (-4.5, 0, 4.5)], foot=True)
    h.crowning(-8, 8, 0, 16, a - 0.4, size=0.9)
    h.terrace(-8, 8, 0, 16, t, "frbl", 2.3, solids="frl")
    h.p = "IvorySand"
    h.tower(1.8, 9.6, 5.4, t, c, {i: [win(0, 1.7, 0.95, 3.4, "pointed", lit=i % 4 == 1)] for i in range(1, n)} | {0: [french(0, 0.2, 1.05, 4.0, "pointed")]}, n, solid=False)
    h.cornice([(q[0], q[1], c - 0.5) for q in ngon(1.8, 9.6, 5.4, n)], 1.0, far=True)
    # the dome: open towards the front, a brass telescope in the gap
    o = h.m.lathe("IvoryStone", [(5.2, 0), (5.2, 1.0)], (1.8, 9.6, c + 0.5), 20, smooth=50)
    line = [(5.2 * math.cos(i / 5 * math.pi / 2), 1.0 + 4.9 * math.sin(i / 5 * math.pi / 2)) for i in range(5)] + [(0.9, 5.9)]
    h.m.lathe(ROOF, line, (1.8, 9.6, c + 0.5), 20, (-70, 250), smooth=80)
    h.m.lathe("Paint", [(p[0] * 0.95, p[1] - 0.1) for p in line][::-1], (1.8, 9.6, c + 0.5), 14, (-70, 250), smooth=80, colour="#274c5c")
    h.f.lathe("RoofPaint", [(5.3, 1.0), (4.2, 4.4), (0, 6.0)], (1.8, 9.6, c + 0.5), 9, (-70, 250), smooth=70, colour=HEX[ROOF])
    h.f.lathe("Paint", [(5.2, 0), (5.2, 1.0)], (1.8, 9.6, c + 0.5), 9, smooth=50, colour=HEX["IvoryStone"])
    for s in (-70, 250):
        q = math.radians(s)
        h.m.sweep(BRASS, [(1.8 + math.cos(q) * p[0], 9.6 + math.sin(q) * p[0], c + 0.5 + p[1]) for p in line], [(-0.2, -0.1), (0.2, -0.1), (0.2, 0.2), (-0.2, 0.2)], up=(math.cos(q), math.sin(q), 0.4), ao=False)
    h.m.cylinder(BRASS, (1.8, 10.4, c + 2.0), (1.8, 4.2, c + 6.4), 0.62, sides=10, ao=False)
    h.m.cylinder(BRASS, (1.8, 4.9, c + 5.9), (1.8, 3.4, c + 6.97), 0.86, sides=10, ao=False)
    h.far([(1.3, 10, c + 2), (2.3, 10, c + 2), (2.3, 3.4, c + 7), (1.3, 3.4, c + 7)], [(0, 1, 2, 3), (3, 2, 1, 0)], BRASS, ao=False)
    h.pergola(-7.2, -3.4, 8.0, 15.0, t, 6.2, 2, 6, flowers=VIOLET, axis="y")
    h.trough(-4.6, 1.6, t, 4.8, 1.3, 1.3, WHITE, far=True)
    h.trough(4.8, 1.6, t, 4.4, 1.3, 1.3, VIOLET, far=True)
    h.orbit((-5.2, 4.9, t + 2.6), 1.5)
    h.m.lathe("IvoryStone", [(0.9, 0), (0.6, 0.5), (0.5, 1.2), (0, 1.3)], (-5.2, 4.9, t), 8, smooth=40)
    h.cypress(6.9, 14.6, t, 7.6, 1.1)
    h.hang((-7.6, -0.2, t + 2.2), (-0.6, -0.2, t + 2.2), 2.4, VIOLET, far=True, bloom=1)
    h.climb(8, 8, 90, [(-5.0, 0.4), (-5.4, 5), (-5.0, 10)], 1.2, WHITE)
    h.tub(-2.8, -1.2)
    h.tub(2.8, -1.2, flowers=WHITE)
    h.solid(-8, 8, 0, 16, BASE, t)
    h.solid(-2.4, 6.0, 5.4, 13.8, t, c + 1.5)
    h.solid(-1.4, 5.0, 6.6, 13.2, c + 1.5, c + 5.2)
    h.save()


ALL = [VE1, VE2, VE3, VE4, VE5, VE6, VE7, VE8]
