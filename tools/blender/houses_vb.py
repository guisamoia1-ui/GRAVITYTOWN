"""The smaller homes of the terraces, VB1..VB4: gardens, stairs outside, loggias."""
from houses_lib import *


def VB1():
    """The stair house: a flight along its flank climbs to a roof terrace, a small room with a hipped roof stands at the back."""
    h = House("VB1", "Ivory", PINK, 11)
    z = 9.6
    # the ground floor, x -6.5..3.6, y 2..12; the stairs take x 3.6..6.5
    h.mass(-6.5, 3.6, 2, 12, 0, z, f=[door(1.2, 1.6, 5.8, colour="#1f6a70"), win(-2.8, 2.5, 1.2, 3.4, bars=3, box=True)], l=[win(-2.4, 2.6, 0.95, 3.2, shut="#4b8d92"), win(2.4, 2.6, 0.95, 3.2, shut="#4b8d92")],
           b=[win(-2.2, 2.8, 0.95, 3.1), win(2.2, 2.8, 0.95, 3.1, lit=True)], r=None, foot=False)
    h.foot(-6.5, 6.5, 2, 12)
    h.belt(-6.5, 3.6, 2, 12, 7.9, "blf", 0.3, 0.18)
    h.crowning(-6.5, 3.6, 2, 12, 9.2, "blf", 0.8)
    t = 10.0
    h.steps(4.83, 0.7, 0, 2.45, t, 9.6, 12, cheek=0, far=True)
    h.stair_wall(6.03, 6.5, 0.7, 10.3, 12, 0, t, 2.2, "Ivory")
    h.wall((3.6, 2), (3.6, 12), 0, t)
    h.wall((6.5, 12), (3.6, 12), 0, t, [win(0, 2.8, 0.7, 3.0)])
    h.climb(5.05, 12, 180, [(-0.9, 0.4), (-1.1, 5), (0.6, 9.6)], 1.0, PINK)
    h.pilaster(6.27, 0.75, 0, 2.9, wide=1.0, out=0.3)
    h.m.ball(BRASS, (6.27, 0.95, 3.2), 0.36, 6, 4, ao=False)
    # the terrace and the room behind it
    h.deck(-6.5, 3.6, 2, 12, t)
    h.deck(3.6, 6.5, 10.3, 12, t, far=True)
    h.parapet([(-6.5, 5.4, t), (-6.5, 2, t), (3.6, 2, t), (3.6, 8.6, t)], 2.3, closed=False)
    h.parapet([(6.5, 10.3, t), (6.5, 12, t), (0.4, 12, t)], 2.4, closed=False)
    h.mass(-6.5, 0.4, 5.4, 12, t, t + 7.0, f=[french(1.4, 0.2, 1.1, 4.4), win(-1.7, 1.6, 0.85, 3.0)], r=[door(0, 1.4, 5.0, step=False, lamp=1, colour="#8a5a34")], l=[win(0, 1.6, 0.95, 3.0, box=True)], b=[win(0, 1.6, 0.95, 3.0)])
    h.crowning(-6.5, 0.4, 5.4, 12, t + 6.6, size=0.8)
    h.hip(-6.5, 0.4, 5.4, 12, t + 7.3, 3.4, 1.0)
    h.pergola(-6.0, 3.0, 2.6, 5.6, t, 6.0, 3, 7)
    h.climb(-6.5, 7, -90, [(4.6, 0.4), (4.2, 6), (4.6, 11)], 1.0)
    h.hang((-6.0, 1.8, t + 2.2), (3.0, 1.8, t + 2.2), 2.2, PINK, far=True)
    # the little garden in front
    h.trough(-3.0, 0.9, 0, 4.6, 1.4, 1.3, VIOLET, far=True)
    h.cypress(-6.0, 0.9, 0, 9.0, 1.15)
    h.tub(2.9, 0.9, r=0.8, flowers=YELLOW)
    h.trough(-1.2, 3.6, t, 3.2, 1.0, 1.2, WHITE)
    h.solid(-6.5, 3.6, 2, 12, BASE, t)
    h.m.solid_frame(place((4.83, 0.7, 0)) @ Matrix.Translation((0, 4.8, t / 2)) @ Matrix.Rotation(math.atan2(t, 9.6), 4, "X") @ Matrix.Translation((0, 0, -0.4)), (2.5, math.hypot(t, 9.6), 0.8))
    h.solid(3.6, 6.5, 10.3, 12, BASE, t)
    h.solid(3.6, 6.5, 0.7, 10.3, BASE, 0)
    h.m.solid_frame(place((6.27, 0.7, 1.2)) @ Matrix.Translation((0, 4.8, t / 2)) @ Matrix.Rotation(math.atan2(t, 9.6), 4, "X"), (0.5, math.hypot(t, 9.6), 2.2))
    h.solid(-6.5, 0.4, 5.4, 12, t, t + 7.3)
    h.solid(-6.5, 3.6, 2, 2.8, t, t + 2.3)
    h.solid(2.8, 3.6, 2.8, 8.6, t, t + 2.3)
    h.solid(-6.5, -5.7, 2.8, 5.4, t, t + 2.3)
    h.save()


def VB2():
    """The loggia house: three arches on round columns, a low blue-green hipped roof and a wall full of bougainvillea."""
    h = House("VB2", "IvorySand", PINK, 12)
    g, d = 9.8, 3.9
    # columns carry three arches; behind them the shaded wall
    spring = 5.7
    ops = [hole(u, 0, 2.15, 0.02, deep=0.9, mould=0.45, brass=False, dark="#7d705c") for u in (-5.1, 0, 5.1)]
    h.wall((-8, 0), (8, 0), spring, g, ops)
    h.wall((8, 0.9), (-8, 0.9), spring, g, [cut(o) for o in ops], grid=5, far=False)
    h.m.mesh(TRIM, [(x, y, spring) for a, b in ((-8, -7.25), (-2.95, -2.15), (2.15, 2.95), (7.25, 8)) for x, y in ((a, 0), (b, 0), (b, 0.9), (a, 0.9))], [(q * 4 + 3, q * 4 + 2, q * 4 + 1, q * 4) for q in range(4)])
    for a in (-8, 7.2):
        h.wall((a, 0), (a + 0.8, 0), 0, spring, (), far=False)
    for x in (-7.35, -2.55, 2.55, 7.35):
        h.pillar(x, 0.5, 0, spring, 0.52)
    h.far([(-7.9, 0.6, 0), (7.9, 0.6, 0), (7.9, 0.6, spring), (-7.9, 0.6, spring)], [(0, 1, 2, 3)], "#8d7f69", ao=False)
    h.wall((-8, d), (8, d), 0, g, [win(-5.1, 2.4, 1.2, 3.4, bars=3), door(0, 1.8, 5.9, colour="#1f6a70", lamp=2), win(5.1, 2.4, 1.2, 3.4, bars=3, lit=True)], far=False)
    for x, s in ((-8, -1), (8, 1)):
        a, b = ((x, d), (x, 0)) if s < 0 else ((x, 0), (x, d))
        e = [hole(0, 0, 1.25, 5.9, deep=0.8, mould=0.4)]
        h.wall(a, b, 0, g, e)
        h.wall((x - s * 0.8, b[1]), (x - s * 0.8, a[1]), 0, g, [cut(o) for o in e], grid=5, far=False)
    h.deck(-8, 8, 0, d, 0.05, far=False, inlay=False)
    h.ceiling(-8, 8, 0, d, g - 0.05)
    h.mass(-8, 8, d, 12, 0, g, f=None, l=[win(0, 2.6, 0.95, 3.4, box=True)], r=[win(0, 2.6, 0.95, 3.4)], b=[win(-5, 2.8, 0.95, 3.1), door(0, 1.6, 5.6, colour="#8a5a34"), win(5, 2.8, 0.95, 3.1)])
    h.foot(-8, 8, 0, 12)
    h.belt(-8, 8, 0, 12, g - 0.3, size=0.5, far=True)
    s = "#b0603f"
    fl = dict(kind="segment", shut="#3f7f86", hood=None)
    h.mass(-8, 8, 0, 12, g, g + 6.8, f=[win(-5.2, 1.5, 0.95, 3.3, **fl), french(0, 0.3, 1.35, 4.5, "segment", bars=3, shut="#3f7f86", hood=None), win(5.2, 1.5, 0.95, 3.3, **fl)], l=[win(-2.8, 1.5, 0.9, 3.3, **fl), win(2.8, 1.5, 0.9, 3.3, **fl)], r=[win(-2.8, 1.5, 0.9, 3.3, lit=True, **fl), win(2.8, 1.5, 0.9, 3.3, **fl)],
           b=[win(-5, 1.5, 0.9, 3.3, **fl), win(0, 1.5, 0.9, 3.3, **fl), win(5, 1.5, 0.9, 3.3, **fl)])
    h.crowning(-8, 8, 0, 12, g + 6.4, size=0.8)
    h.hip(-8, 8, 0, 12, g + 7.2, 4.2, 1.5)
    h.balcony(0, 0, g + 0.3, 5.4, 2.0, style="brass", flowers=PINK)
    h.climb(-8, 0, 0, [(0.6, 0.4), (0.5, 5), (0.8, 9.4), (3.0, 11.0), (5.0, 10.6)], 1.2, PINK, 3.2)
    h.climb(-8, 6, -90, [(5.4, 0.4), (4.9, 6), (5.2, 11), (1.0, 15.0)], 1.4, PINK, 3.0)
    h.tub(-3.4, -1.0, flowers=VIOLET)
    h.tub(3.4, -1.0, flowers=WHITE)
    h.solid(-8, 8, d, 12, BASE, g)
    h.solid(-8, 8, 0, d, BASE, 0.05)
    h.solid(-8, 8, 0, 12, g - 1.6, g + 7.2)
    for x in (-7.5, -2.55, 2.55, 7.5):
        h.solid(x - 0.5, x + 0.5, 0, 1.0, 0, g - 1.6)
    h.solid(-2.7, 2.7, -2.0, 0, g - 0.4, g + 0.3)
    h.save()


def VB3():
    """The courtyard house: two wings around a walled garden with a moon gate, a turret with a pointed cap in the corner."""
    h = House("VB3", "Ivory", VIOLET, 13)
    # back wing, one tall storey and a half, ridge along x
    h.mass(-8.5, 8.5, 7.5, 14, 0, 11.4, f=[door(-3.6, 1.6, 5.8, colour="#8a5a34"), win(-6.9, 2.6, 0.85, 3.2, box=True), win(-0.6, 2.6, 0.85, 3.2)], l=[win(0, 2.6, 1.2, 3.4, bars=3)], b=[win(u, 2.6, 0.95, 3.2, lit=u == 0) for u in (-5.6, 0, 5.6)], r=[win(0, 2.6, 0.95, 3.2)])
    h.crowning(-8.5, 8.5, 7.5, 14, 10.65, "blf", 0.42)
    h.gable(-8.5, 8.5, 7.5, 14, 11.6, 4.4, "x", 0.6, front=(), back=[win(0, 0.7, 0.85, 0, "oculus", sill=False)])
    # front wing, two storeys, its gable to the street
    h.p = "IvorySand"
    h.mass(1.8, 8.5, 0, 8, 0, 9.6, f=[win(0, 2.2, 1.7, 3.6, bars=4, box=True)], r=[win(-1.8, 2.6, 0.95, 3.2), win(1.8, 2.6, 0.95, 3.2)], l=[win(1.2, 2.6, 0.95, 3.2)], b=None)
    h.mass(1.8, 8.5, 0, 8, 9.6, 16.0, f=pair(0, 1.4, 0.85, 3.2, n=2), r=[win(-1.8, 1.4, 0.95, 3.0), win(1.8, 1.4, 0.95, 3.0, lit=True)], l=[win(1.6, 1.4, 0.95, 3.0)], b=[win(0, 3.2, 0.8, 1.6)])
    h.belt(1.8, 8.5, 0, 8, 9.4, "lfr", far=True)
    h.crowning(1.8, 8.5, 0, 8, 15.05, "l", 0.42, far=False)
    h.crowning(1.8, 8.5, 0, 8, 15.05, "r", 0.42, far=False)
    h.gable(1.8, 8.5, 0, 8, 16.0, 4.8, "y", 0.8, front=[win(0, 0.7, 0.95, 0, "oculus", sill=False)], back=())
    # the turret in the inner corner
    cx, cy, r = 1.4, 7.0, 2.5
    h.p = "Ivory"
    h.tower(cx, cy, r, 0, 18.6, {7: [win(0, 3.2, 0.55, 2.4, bars=1, cross=1), win(0, 12.8, 0.6, 2.8, bars=1)], 0: [win(0, 12.8, 0.6, 2.8, bars=1, lit=True)], 6: [win(0, 12.8, 0.6, 2.8, bars=1)], 4: [win(0, 14.4, 0.5, 1.8, bars=1)]}, skip=(2,), solid=False)
    h.cornice(ngon(cx, cy, r, z=18.2), 0.7)
    h.spire(cx, cy, 18.9, r + 0.7, 7.6, mat=BLUE)
    # the garden: wall, moon gate, cypress, a blossoming tree
    gate = win(-2.1, 0.15, 2.3, 0, "oculus", sill=False)
    moon = dict(gate, style="open", deep=0.8, mould=0.5, brass=True, dark="#6f8a5a", far=True)
    top = [(5.15, 3.6), (1.2, 3.6), (0.7, 4.6), (-0.5, 5.6), (-2.1, 6.0), (-3.7, 5.6), (-5.15, 4.6)]
    h.wall((-8.5, 0.2), (1.8, 0.2), 0, 6.0, [moon], top=top)
    h.wall((1.8, 1.0), (-8.5, 1.0), 0, 6.0, [cut(moon)], top=[(-x, z) for x, z in top[::-1]])
    line = [(-3.35 + x, 0.2, z) for x, z in top[::-1]]
    v, f = [], []
    for i, (x, y, z) in enumerate(line):
        v += [(x, -0.05, z), (x, -0.05, z + 0.35), (x, 1.25, z + 0.35), (x, 1.25, z)]
        if i:
            f += [((i - 1) * 4 + q, i * 4 + q, i * 4 + q + 1, (i - 1) * 4 + q + 1) for q in range(3)]
    h.m.mesh(TRIM, v, f)
    h.wall((-8.5, 1.0), (-8.5, 0.2), 3.6, 4.8, (), far=False)
    h.wall((-8.5, 7.5), (-8.5, 0.2), 0, 3.6, ())
    h.wall((-7.7, 1.0), (-7.7, 7.5), 0, 3.6, ())
    h.box(TRIM, -8.7, -7.5, 0.2, 7.5, 3.6, 3.95, skip="b")
    h.deck(-8.5, 1.8, 0.2, 7.5, 0.06, "WhiteAshlar", far=False, inlay=False)
    top_, ends = trunk(h.m, (-6.0, 5.2, 0), 6.6, 0.32, 1.7, 4, 3)
    for o in h.m.objects:
        if o["gt_mat"] == "WoodDark":
            o["gt_mat"], o["gt_hex"] = "Paint", WOOD_DARK
    for i, e in enumerate(ends + [top_ + Vector((0, 0, 1.4))]):
        h.green(e + Vector((0, 0, 0.4)), (1.7, 1.7, 1.2), 15, 1.1, PINK, ROSE, blossom=0.55)
    h.lump((-6.0, 5.2, 7.9), (3.2, 3.2, 2.4), ("#f3a3c0",) * 2)
    h.f.cylinder("Paint", (-6, 5.2, 0), (-6, 5.2, 6), 0.3, sides=3, caps=False, colour=WOOD_DARK)
    h.cypress(-1.7, 5.6, 0, 9.4, 1.15, far=False)
    h.climb(-8.5, 0.2, 0, [(8.9, 3.4), (7.2, 3.9), (6.6, 2.0)], 0.9, VIOLET, 3.4)
    h.hang((-8.5, 3.6, 3.8), (-8.5, 6.8, 3.8), 2.4, VIOLET, yaw=-90, far=True)
    h.climb(8.5, 6, 90, [(6.6, 0.4), (6.3, 5), (6.6, 10)], 1.0, WHITE)
    h.foot(-8.5, 8.5, 0.2, 14)
    h.tub(-1.6, -0.9, flowers=WHITE)
    h.solid(-8.5, 8.5, 7.5, 14, BASE, 11.6)
    h.solid(1.8, 8.5, 0, 8, BASE, 16)
    h.solid(-8.5, 1.8, 0.2, 7.5, BASE, 0.06)
    h.solid(cx - 1.9, cx + 1.9, cy - 1.9, cy + 1.9, 0, 19)
    h.solid(cx - 1.8, cx + 1.8, cy - 1.8, cy + 1.8, 19, 21.6)
    h.solid(-8.5, -8.0, 0.2, 1.0, 0, 4.6)
    h.solid(-3.7, 1.8, 0.2, 1.0, 0, 4.0)
    h.solid(-8.5, -7.7, 1.0, 7.5, 0, 3.9)
    h.solid(-8.2, -3.6, 0.2, 1.0, 4.9, 6.3)
    h.save()


def VB4():
    """The dome house: a small rosy cube with a blue dome, an apse at its side and a pointed door."""
    h = House("VB4", "IvoryBlush", WHITE, 14)
    po = dict(kind="pointed")
    h.mass(-5.5, 3.7, 0, 11, 0, 10.0, f=[door(1.3, 1.7, 4.9, "pointed", colour="#1f6a70", lamp=1), *pair(-2.4, 2.6, 0.75, 2.9, box=None, **po)], l=[win(-2.8, 2.6, 0.95, 3.2, box=True, **po), win(2.8, 2.6, 0.95, 3.2, **po)], b=[win(-2, 2.8, 0.95, 3.0, lit=True, **po), win(2, 2.8, 0.95, 3.0, **po)], r=[win(3.8, 5.6, 0.7, 1.8, **po)], foot=True)
    h.belt(-5.5, 3.7, 0, 11, 0.9, "rbl", 0.3, 0.16)
    h.belt(-5.5, 3.7, 0, 11, 8.0, size=0.3, out=0.16)
    h.crowning(-5.5, 3.7, 0, 11, 9.6, size=0.9)
    z = 10.5
    h.terrace(-5.5, 3.7, 0, 11, z, "frbl", 1.5, line=False, solids="")
    for x, y in ((-5.15, 0.35), (3.35, 0.35), (-5.15, 10.65), (3.35, 10.65)):
        h.box(TRIM, x - 0.55, x + 0.55, y - 0.55, y + 0.55, z, z + 2.2, far=None)
        h.finial((x, y, z + 2.2), 0.3, far=y < 5)
    p = h.tower(-0.9, 5.5, 4.35, z, z + 3.0, {i: [win(0, 0.9, 0.7, 0.9, bars=1, cross=1, hood=None, lit=i in (0, 5), far=i % 2 == 0)] for i in range(8)}, mat="Ivory", solid=False)
    h.dome(-0.9, 5.5, z + 3.0, 4.25, 4.1, mat=BLUE, rings=6)
    # the apse at the right side
    cx, cy, r = 3.7, 4.6, 1.9
    q = [(cx + r * math.sin(math.radians(a)), cy - r * math.cos(math.radians(a))) for a in (0, 36, 72, 108, 144, 180)]
    for i, (a, b) in enumerate(zip(q, q[1:])):
        h.wall(a, b, BASE, 6.6, [win(0, 2.4 - BASE, 0.4, 2.4, bars=1, cross=1, hood=None)] if i in (1, 3) else ())
    h.cornice([(a, b, 6.3) for a, b in q], 0.6, False)
    h.dome(cx, cy, 6.6, r, 1.9, mat=BLUE, half=90, rings=4, finial=False)
    h.flowerbox(place((-3.3, -0.1, 2.4)), 3.6, WHITE)
    h.climb(-0.9, 0, 0, [(-4.4, 0.3), (-4.1, 4), (-4.3, 8), (-2.4, 10.4), (0.4, 10.8)], 0.9, WHITE, 3.4)
    h.trough(-3.3, -1.0, 0, 3.4, 1.3, 1.4, PINK, far=True)
    h.tub(3.1, -1.1, r=0.8, flowers=YELLOW)
    h.cypress(4.7, 9.6, 0, 8.0, 1.05)
    h.solid(-5.5, 3.7, 0, 11, BASE, z)
    h.solid(3.7, 5.2, 3.2, 6.0, BASE, 8.0)
    h.edge_solids(-5.5, 3.7, 0, 11, z, 1.5)
    h.solid(-4.5, 2.7, 1.9, 9.1, z, z + 4.2)
    h.solid(-3.3, 1.5, 3.1, 7.9, z + 4.2, z + 6.4)
    h.save()


ALL = [VB1, VB2, VB3, VB4]
