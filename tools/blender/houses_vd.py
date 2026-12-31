"""Stepped terrace houses of the western hill, VD1..VD4: every storey stands behind the one below; planted roofs to land on."""
from houses_lib import *


def VD1():
    """Three steps up the hill: an arched garden front, two wide terraces joined by a stair, a little dome on top."""
    h = House("VD1", "Ivory", PINK, 21)
    a, b, c = 9.4, 16.4, 22.4
    h.mass(-9, 9, 0, 15, 0, a, f=[win(-6.3, 2.0, 1.6, 3.8, bars=4), door(-1.6, 1.7, 5.8, colour="#1f6a70"), win(2.9, 2.0, 1.6, 3.8, bars=4, lit=True), win(6.9, 2.6, 0.95, 3.2, box=True)], l=[win(-3.6, 2.6, 0.95, 3.2), win(1.2, 2.6, 0.95, 3.2)], r=[win(-2.6, 2.6, 0.95, 3.2, box=True), win(2.6, 2.6, 0.95, 3.2)], b=[win(-5, 2.6, 0.95, 3.2), win(0, 2.6, 0.95, 3.2), win(5, 2.6, 0.95, 3.2)], foot=True)
    h.crowning(-9, 9, 0, 15, a - 0.5, size=0.9)
    t = a + 0.5
    h.terrace(-9, 9, 0, 15, t, "lfr", 2.4, solids="fr")
    # second storey, x -9..5, y 5.4..15, with the stair at its right side
    h.mass(-9, 5, 5.4, 15, t, b, f=[french(-4.4, 0.2, 1.2, 4.3, bars=3), french(0, 0.2, 1.2, 4.3, bars=3, lit=True), win(3.6, 1.5, 0.8, 2.9)], l=[win(0, 1.6, 0.95, 3.0, box=True)], r=None, b=[win(-4, 1.5, 0.95, 3.0), win(0.5, 1.5, 0.95, 3.0), win(4.6, 1.5, 0.95, 3.0)])
    s = b + 0.5
    h.crowning(-9, 5, 5.4, 15, b - 0.4, "blf", 0.8)
    h.steps(7.0, 6.0, t, 2.6, s - t, 6.6, 9, under=False)
    h.box("Ivory", 5, 9, 12.6, 15, t, s, skip="d", far=True)
    h.stair_wall(8.4, 9.0, 6.0, 12.6, 15, t, s, 2.0, "Ivory")
    h.wall((5, 5.4), (5, 12.6), t, s, [win(-1.6, 1.4, 0.7, 2.2)], far=True)
    h.deck(-9, 5, 5.4, 15, s)
    h.deck(5, 8.4, 12.6, 15, s, far=False, inlay=False)
    h.parapet([(-9, 15, s), (-9, 5.4, s), (5, 5.4, s), (5, 12.4, s)], 2.3, closed=False)
    h.parapet([(9, 15, s), (3.2, 15, s)], 2.3, closed=False)
    # the room on top
    h.mass(-7.0, 1.0, 9.6, 15, s, c + 0.6, f=[french(1.6, 0.2, 1.1, 3.9), win(-1.8, 1.4, 0.95, 2.6)], r=[door(0.2, 1.2, 4.4, step=False, lamp=0, colour="#8a5a34")], l=[win(0, 1.4, 0.9, 2.6)], b=[win(-1.6, 1.4, 0.9, 2.6), win(1.6, 1.4, 0.9, 2.6)])
    h.crowning(-7.0, 1.0, 9.6, 15, c + 0.2, size=0.7)
    h.deck(-7.0, 1.0, 9.6, 15, c + 0.9, inlay=False)
    h.dome(-3.0, 12.3, c + 0.9, 2.5, 2.3, drum=0.7)
    h.pergola(-8.4, -1.6, 0.9, 4.6, t, 5.8, 3, 7)
    h.trough(4.4, 1.5, t, 4.6, 1.3, 1.4, VIOLET, far=True)
    h.cypress(8.0, 1.6, t, 7.4, 1.05)
    h.cypress(3.8, 6.9, s, 6.0, 0.95, far=False)
    h.trough(-6.0, 6.7, s, 4.4, 1.2, 1.3, WHITE, far=True)
    h.hang((-8.6, -0.2, t + 2.3), (0.4, -0.2, t + 2.3), 2.2, PINK, far=True)
    h.hang((-8.6, 5.2, s + 2.2), (-3.0, 5.2, s + 2.2), 2.1, WHITE, far=True)
    h.climb(9, 7.5, 90, [(5.8, 0.4), (5.4, 5), (5.8, 9.6), (3.0, 11)], 1.2, PINK)
    h.tub(1.0, -1.1)
    h.tub(-3.9, -1.1, flowers=YELLOW)
    h.solid(-9, 9, 0, 15, BASE, t)
    h.solid(-9, 5, 5.4, 15, t, s)
    h.solid(5, 9, 12.6, 15, t, s)
    h.ramp_solid(6.65, 6.0, t - 0.02, 3.3, s - t, 6.6)
    h.solid(8.3, 9, 6.0, 12.6, t, s + 0.4)
    h.solid(-7, 1, 9.6, 15, s, c + 0.9)
    h.solid(-4.9, -1.1, 10.4, 14.2, c + 0.9, c + 3.4)
    h.solid(-9, 5, 5.4, 6.2, s, s + 2.3)
    h.solid(4.2, 5, 6.2, 12.4, s, s + 2.3)
    h.save()


def VD2():
    """The shifted house: storeys that slide sideways over each other, a slim tower with a hipped roof and cascades of violet."""
    h = House("VD2", "IvorySand", VIOLET, 22)
    a, t = 9.2, 9.7
    fl = dict(kind="flat", hood="bar")
    h.mass(-7.5, 7.5, 0, 16, 0, a, f=[win(-5.2, 2.4, 1.0, 3.8, box=True, **fl), door(-1.2, 1.7, 6.6, "flat", colour="#8a5a34"), win(4.2, 2.0, 2.0, 4.0, bars=5, lit=True, **fl)], l=[win(-4, 2.4, 1.0, 3.8, **fl), win(3, 2.4, 1.0, 3.8, **fl)], r=[win(-3.6, 2.4, 1.0, 3.8, **fl), win(3.6, 2.4, 1.0, 3.8, **fl)], b=[win(-3.6, 2.4, 1.0, 3.8, **fl), win(3.6, 2.4, 1.0, 3.8, **fl)], foot=True)
    h.crowning(-7.5, 7.5, 0, 16, a - 0.4, size=0.9)
    h.terrace(-7.5, 7.5, 0, 16, t, "lfr", 2.4, solids="fr")
    # second storey, to the right and back
    b, s = 16.0, 16.5
    h.p = "Ivory"
    h.mass(-1.0, 7.5, 4.6, 16, t, b, f=[french(-1.9, 0.2, 1.1, 5.2, "flat", hood="bar"), win(2.0, 1.4, 1.2, 3.4, bars=3, **fl)], r=[win(-2.8, 1.4, 1.0, 3.4, **fl), win(2.8, 1.4, 1.0, 3.4, box=True, **fl)], l=[win(3.8, 1.4, 0.8, 3.4, **fl)], b=[win(0, 1.4, 1.2, 3.4, bars=3, **fl)])
    h.crowning(-1.0, 7.5, 4.6, 16, b - 0.4, size=0.9)
    h.terrace(-1.0, 7.5, 4.6, 16, s, "frb", 2.3)
    # the tower, at the left and in the back
    h.p = "IvorySand"
    c = 24.6
    h.mass(-7.5, -1.0, 8.4, 16, t, c, f=[french(1.0, 0.2, 1.0, 5.2, "flat", hood="bar"), win(0, 8.6, 1.5, 3.6, bars=4, lit=True, **fl)], l=[win(0, 1.6, 0.95, 3.4, **fl), win(0, 8.8, 0.95, 3.4, **fl)], b=[win(0, 1.6, 0.95, 3.4, **fl), win(0, 8.8, 0.95, 3.4, **fl)], r=[door(1.2, 1.2, 5.2, "flat", z=s - t, step=False, lamp=0, colour="#1f6a70")])
    h.belt(-7.5, -1.0, 8.4, 16, 17.2, size=0.4, out=0.25)
    h.crowning(-7.5, -1.0, 8.4, 16, c - 0.4, size=0.8)
    h.hip(-7.5, -1.0, 8.4, 16, c + 0.4, 3.6, 1.2)
    h.pergola(0.4, 6.8, 9.4, 14.6, s, 6.0, 2, 6)
    h.trough(-4.4, 1.5, t, 4.8, 1.3, 1.4, WHITE, far=True)
    h.cypress(-6.4, 5.6, t, 8.2, 1.15)
    h.trough(2.6, 6.0, s, 5.0, 1.2, 1.3, VIOLET, far=True)
    h.table(3.6, 2.4, t, 1.0)
    h.hang((-0.4, 3.9, s + 0.15), (7.2, 3.9, s + 0.15), 3.2, VIOLET, far=True, bloom=1)
    h.hang((0.4, -0.2, t + 2.3), (7.3, -0.2, t + 2.3), 2.2, VIOLET, far=True, bloom=1)
    h.climb(7.5, 8, 90, [(-7.0, 0.3), (-6.4, 5), (-6.8, 10), (-3.0, 11.5)], 1.2, VIOLET, 3.0)
    h.tub(1.2, -1.1, flowers=WHITE)
    h.tub(-3.6, -1.1)
    h.solid(-7.5, 7.5, 0, 16, BASE, t)
    h.solid(-1.0, 7.5, 4.6, 16, t, s)
    h.solid(-7.5, -1.0, 8.4, 16, t, c + 0.4)
    h.save()


def VD3():
    """The long terrace house: five blind arches carry a garden with a pool and a pergola, a low flat house lies behind it."""
    h = House("VD3", "Ivory", WHITE, 23)
    a, t = 9.0, 9.5
    h.mass(-11, 11, 0, 15, 0, a, f=[win(-8.8, 1.6, 1.45, 4.0, bars=3), win(-4.4, 1.6, 1.45, 4.0, bars=3, lit=True), door(0, 1.7, 5.7, colour="#1f6a70", lamp=2), win(4.4, 1.6, 1.45, 4.0, bars=3), win(8.8, 1.6, 1.45, 4.0, bars=3)], l=[win(-3.6, 2.6, 0.95, 3.2), win(3.6, 2.6, 0.95, 3.2)], r=[win(-3.6, 2.6, 0.95, 3.2, box=True), win(3.6, 2.6, 0.95, 3.2)], b=[win(u, 2.6, 0.95, 3.2) for u in (-7.5, 0, 7.5)], foot=True)
    for u in (-10.6, -6.6, -2.4, 2.4, 6.6, 10.6):
        h.pilaster(u, 0, 0, a - 0.5, wide=0.8, out=0.4, mat="IvoryStone")
    h.crowning(-11, 11, 0, 15, a - 0.4, size=0.9)
    h.terrace(-11, 11, 0, 15, t, "rbl", 2.4, solids="rl")
    h.rail([(-10.6, 0.4, t), (10.6, 0.4, t)], 2.5, every=5.3, style="brass", step=1.75)
    h.solid(-11, 11, 0, 0.8, t, t + 2.4)
    # the flat house behind, x -11..2.4, y 6.8..15
    b, s = 16.0, 16.5
    h.mass(-11, 2.4, 6.8, 15, t, b, f=[french(-4.2, 0.2, 1.25, 4.2, bars=3), french(0, 0.2, 1.25, 4.2, bars=3), french(4.2, 0.2, 1.25, 4.2, bars=3, lit=True)], l=[win(0, 1.5, 0.95, 3.0)], r=[win(0, 1.5, 0.95, 3.0, box=True)], b=[win(-3.5, 1.5, 0.95, 3.0), win(3.5, 1.5, 0.95, 3.0)])
    h.crowning(-11, 2.4, 6.8, 15, b - 0.4, size=0.9)
    h.terrace(-11, 2.4, 6.8, 15, s, "frbl", 1.6, line=False, solids="frl")
    # a round pavilion on the roof, open on all sides
    for i in range(6):
        g = math.radians(60 * i + 30)
        h.pillar(-7.4 + 2.5 * math.cos(g), 11 + 2.5 * math.sin(g), s, s + 5.4, 0.34, 6, brass=False, far=i % 2 == 0)
    h.run(TRIM, ngon(-7.4, 11, 3.0, 12, s + 5.4), [(-0.9, 0), (0, 0), (0, 0.6), (0.25, 0.8), (0.25, 1.0), (-0.1, 1.0)])
    h.dome(-7.4, 11, s + 6.0, 2.9, 2.3, solid=False)
    h.m.mesh(TRIM, ngon(-7.4, 11, 2.95, 12, s + 6.0), [tuple(range(12))[::-1]])
    h.solid(-9.8, -5.0, 8.6, 13.4, s + 5.4, s + 7.6)
    # the pool
    x0, x1, y0, y1 = 4.2, 10.0, 2.6, 7.6
    h.run(TRIM, rect(x0, x1, y0, y1, t), [(0.5, 0), (0.5, 0.55), (0, 0.55), (0, 0.2)])
    o = h.m.mesh("Paint", rect(x0, x1, y0, y1, t + 0.36), [(0, 1, 2, 3)], ao=False)
    h.m.tint(o, lambda p: "#6fd0d6" if p.x < 7 else "#2f98a6")
    h.far(rect(x0, x1, y0, y1, t + 0.4), [(0, 1, 2, 3)], "#55b6c0", ao=False)
    h.pergola(4.0, 10.4, 9.4, 14.0, t, 6.2, 2, 6, flowers=PINK)
    h.trough(-6.0, 1.6, t, 6.0, 1.3, 1.4, PINK, far=True)
    h.cypress(-9.8, 5.2, t, 8.0, 1.1)
    h.cypress(1.4, 13.6, s, 5.6, 0.95, far=False)
    h.trough(-1.6, 8.0, s, 5.0, 1.2, 1.2, YELLOW, far=True)
    h.hang((-10.6, -0.3, t + 0.3), (-3.0, -0.3, t + 0.3), 3.0, WHITE, far=True)
    h.hang((3.0, -0.3, t + 0.3), (10.8, -0.3, t + 0.3), 3.6, PINK, far=True)
    h.climb(-11, 7.5, -90, [(7.0, 0.4), (6.6, 5), (6.9, 9)], 1.1, WHITE)
    h.tub(-2.4, -1.3, flowers=PINK)
    h.tub(2.4, -1.3, flowers=PINK)
    h.solid(-11, 11, 0, 15, BASE, t)
    h.solid(-11, 2.4, 6.8, 15, t, s)
    h.save()


def VD4():
    """The smallest one: an outside stair in front, a planted step, and a round bay under a half dome."""
    h = House("VD4", "IvoryBlush", YELLOW, 24)
    a, t = 8.6, 9.1
    # the stair runs along the left flank, x -7..-4.2
    h.mass(-4.2, 7, 0, 12, 0, a, f=[door(-2.9, 1.6, 5.4, colour="#8a5a34"), win(1.0, 2.4, 1.2, 3.2, bars=3, box=True), win(4.2, 2.4, 0.8, 3.2)], r=[win(-2.8, 2.5, 0.95, 3.0), win(2.8, 2.5, 0.95, 3.0, lit=True)], b=[win(-2.5, 2.5, 0.95, 3.0), win(2.5, 2.5, 0.95, 3.0)], l=None)
    h.foot(-7, 7, 0, 12)
    h.crowning(-4.2, 7, 0, 12, a - 0.4, "frb", 0.8)
    h.steps(-5.35, 0.6, 0, 2.4, t, 8.8, 11)
    h.stair_wall(-7.0, -6.5, 0.6, 9.4, 12, 0, t, 2.1, "IvoryBlush")
    h.wall((-4.2, 12), (-7, 12), 0, t)
    h.wall((-4.2, 9.4), (-4.2, 0), 0, t)
    h.deck(-4.2, 7, 0, 12, t)
    h.deck(-6.9, -4.2, 9.4, 12, t, far=False, inlay=False)
    h.parapet([(-4.2, 9.0, t), (-4.2, 0, t), (7, 0, t), (7, 5.6, t)], 2.3, closed=False)
    h.parapet([(-2.6, 12, t), (-7.0, 12, t)], 2.3, closed=False)
    # the upper room with its round bay
    b = 16.6
    h.p = "Ivory"
    h.mass(-2.6, 7, 5.6, 12, t, b, f=[win(-3.6, 1.5, 0.8, 2.9), win(3.7, 1.5, 0.75, 2.9)], r=[win(0, 1.5, 0.95, 2.9, box=True)], l=[door(0.4, 1.3, 4.8, step=False, colour="#1f6a70")], b=[win(-2.4, 1.5, 0.9, 2.9), win(2.4, 1.5, 0.9, 2.9)])
    q = [(2.2 + 2.6 * math.sin(math.radians(g)), 5.6 - 2.6 * math.cos(math.radians(g))) for g in (-90, -54, -18, 18, 54, 90)]
    for i, (u, v) in enumerate(zip(q, q[1:])):
        h.wall(u, v, t, b - 0.4, [french(0, 0.3, 0.62, 3.8, bars=1, lit=i == 2, hood=None)] if 0 < i < 4 else ())
    h.cornice([(u, v, b - 0.8) for u, v in q], 0.6, False)
    h.crowning(-2.6, 7, 5.6, 12, b - 0.4, size=0.8)
    s = b + 0.4
    h.dome(2.2, 5.6, b - 0.4, 2.7, 2.7, half=0, rings=4, finial=False)
    h.box("Ivory", -0.8, 5.2, 5.6, 6.3, s, s + 2.7, skip="d", far=True)
    h.box(TRIM, -1.0, 5.4, 5.45, 6.45, s + 2.7, s + 3.05, skip="")
    h.finial((2.2, 5.9, s + 3.05), 0.34)
    h.deck(-2.6, 7, 5.6, 12, s)
    h.parapet([(7, 6.3, s), (7, 12, s), (-2.6, 12, s), (-2.6, 6.0, s)], 1.9, closed=False, line=False)
    h.trough(5.4, 1.5, t, 2.0, 1.6, 1.4, PINK, far=True)
    h.cypress(-3.0, 1.4, t, 7.0, 1.05)
    h.trough(1.6, 10.6, s, 6.0, 1.3, 1.3, YELLOW, far=True)
    h.hang((-3.8, -0.2, t + 2.2), (3.0, -0.2, t + 2.2), 2.1, YELLOW, far=True)
    h.climb(7, 6, 90, [(4.8, 0.4), (4.5, 5), (4.8, 9), (4.2, 14)], 1.0, YELLOW)
    h.climb(-7.2, 6, -90, [(-3.6, 0.4), (-3.2, 5), (0.5, 7.0)], 1.0, PINK, far=False)
    h.trough(1.0, -1.0, 0, 3.6, 1.2, 1.3, VIOLET)
    h.solid(-4.2, 7, 0, 12, BASE, t)
    h.solid(-7, -4.2, 9.4, 12, BASE, t)
    h.solid(-7, -4.2, 0.6, 9.4, BASE, 0)
    h.ramp_solid(-5.6, 0.6, -0.02, 2.8, t, 8.8)
    h.m.solid_frame(place((-6.95, 0.6, 1.1)) @ Matrix.Translation((0, 4.4, t / 2)) @ Matrix.Rotation(math.atan2(t, 8.8), 4, "X"), (0.5, math.hypot(t, 8.8), 2.0))
    h.solid(-2.6, 7, 5.6, 12, t, s)
    h.solid(0.2, 4.2, 3.3, 5.6, t, s + 1.0)
    h.solid(-0.8, 5.2, 5.6, 6.3, s, s + 3.0)
    h.solid(-4.2, 7, 0, 0.8, t, t + 2.3)
    h.solid(6.2, 7, 0.8, 5.6, t, t + 2.3)
    h.solid(-4.2, -3.4, 0.8, 9.0, t, t + 2.3)
    h.save()


ALL = [VD1, VD2, VD3, VD4]
